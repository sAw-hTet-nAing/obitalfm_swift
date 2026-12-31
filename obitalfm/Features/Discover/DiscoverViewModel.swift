//
//  DiscoverViewModel.swift
//  obitalfm
//
//  Created by sAw on 30/12/2026.
//

import CoreLocation
import Foundation
import Observation

struct CountryShelf: Identifiable, Sendable {
    let rank: Int
    let country: Country
    let stations: [Station]

    var id: Int { country.id }
}

@MainActor
@Observable
final class DiscoverViewModel {
    // MARK: - Observable State
    var loadState: LoadState<Bool> = .idle

    var activeCountryName: String = "Worldwide"
    var top5CountryStations: [Station] = []
    var popularStations: [Station] = []
    var genres: [Genre] = []
    var nearbyStations: [Station] = []
    var popularCities: [CityBeacon] = []
    var countryShelves: [CountryShelf] = []

    private let repo: any RadioRepositoryProtocol

    init(repo: (any RadioRepositoryProtocol)? = nil) {
        self.repo = repo ?? RadioRepository()
    }

    func loadInitial(userCoordinate: CLLocationCoordinate2D?) async {
        guard case .idle = loadState else { return }
        await loadAll(userCoordinate: userCoordinate)
    }

    func refresh(userCoordinate: CLLocationCoordinate2D?) async {
        await loadAll(userCoordinate: userCoordinate)
    }

    // MARK: - Private Parallel Loader

    private func loadAll(userCoordinate: CLLocationCoordinate2D?) async {
        if top5CountryStations.isEmpty {
            loadState = .loading
        }

        let userRegionCode = Locale.current.region?.identifier.uppercased()
        let userRegionName = userRegionCode.flatMap {
            Locale.current.localizedString(forRegionCode: $0)
        }

        do {
            async let globalTopTask = repo.searchStations(
                search: nil,
                countryCode: nil,
                cityExternalId: nil,
                genre: nil,
                orderBy: "globalPopularity",
                orderDir: "DESC",
                page: 1,
                size: 15
            )
            async let userCountryTask: ApiPageResponse<Station>? = {
                guard let code = userRegionCode, !code.isEmpty else { return nil }
                return try? await repo.searchStations(
                    search: nil,
                    countryCode: code,
                    cityExternalId: nil,
                    genre: nil,
                    orderBy: "globalPopularity",
                    orderDir: "DESC",
                    page: 1,
                    size: 5
                )
            }()
            async let genresTask = repo.fetchGenres(page: 1, size: 24)
            async let citiesTask = repo.fetchPopularCities(limit: 12)
            async let countriesTask = repo.fetchPopularCountries(limit: 10)

            let (globalTopRes, userCountryRes, genresRes, citiesRes, countriesRes) = try await (
                globalTopTask,
                userCountryTask,
                genresTask,
                citiesTask,
                countriesTask
            )

            // 1. Top 5 in User's Country (graceful fallback to Worldwide if country has no synced stations)
            if let countryData = userCountryRes?.data, !countryData.isEmpty {
                top5CountryStations = Array(countryData.prefix(5))
                activeCountryName = userRegionName ?? userRegionCode ?? "Your Area"
            } else {
                top5CountryStations = Array(globalTopRes.data.prefix(5))
                activeCountryName = "Worldwide"
            }

            // 2. Popular Right Now (#6–#15, excluding any duplicates from Top 5)
            let top5Ids = Set(top5CountryStations.map(\.id))
            let filteredGlobal = globalTopRes.data.filter { !top5Ids.contains($0.id) }
            popularStations = Array(filteredGlobal.prefix(10))

            // 3. Genres & Popular Cities
            genres = genresRes.data
            popularCities = citiesRes

            loadState = .loaded(true)

            // 4. Load Top 10 Popular Countries' stations & Nearby stations concurrently
            async let shelvesTask = loadCountryShelves(countries: countriesRes)
            async let nearbyTask: Void = loadNearbyIfPossible(coordinate: userCoordinate)

            countryShelves = await shelvesTask
            await nearbyTask
        } catch is CancellationError {
            return
        } catch {
            if top5CountryStations.isEmpty {
                loadState = .failed(error.localizedDescription)
            }
        }
    }

    private func loadCountryShelves(countries: [Country]) async -> [CountryShelf] {
        let repo = self.repo
        return await withTaskGroup(of: CountryShelf?.self) { group in
            for (index, country) in countries.enumerated() {
                guard let code = country.code, !code.isEmpty else { continue }
                let rank = index + 1
                group.addTask {
                    guard let res = try? await repo.searchStations(
                        search: nil,
                        countryCode: code,
                        cityExternalId: nil,
                        genre: nil,
                        orderBy: "globalPopularity",
                        orderDir: "DESC",
                        page: 1,
                        size: 12
                    ), !res.data.isEmpty else {
                        return nil
                    }
                    return CountryShelf(rank: rank, country: country, stations: res.data)
                }
            }

            var results: [CountryShelf] = []
            for await shelf in group {
                if let shelf {
                    results.append(shelf)
                }
            }
            return results.sorted { $0.rank < $1.rank }
        }
    }

    private func loadNearbyIfPossible(coordinate: CLLocationCoordinate2D?) async {
        guard let coordinate else { return }
        do {
            let response = try await repo.fetchNearbyStations(
                latitude: coordinate.latitude,
                longitude: coordinate.longitude,
                radiusKm: 250,
                page: 1,
                size: 9
            )
            nearbyStations = response.data
        } catch {
            // Non-blocking: nearby shelf simply remains hidden
        }
    }
}
