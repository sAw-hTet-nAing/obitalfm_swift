//
//  RadioRepository.swift
//  obitalfm
//
//  Created by sAw on 30/12/2026.
//

import Foundation

protocol RadioRepositoryProtocol: Sendable {
    func fetchGlobeCities(
        minLat: Double?,
        maxLat: Double?,
        minLon: Double?,
        maxLon: Double?,

    ) async throws -> [CityBeacon]

    func fetchStations(cityExternalId: Int, page: Int, size: Int) async throws
        -> ApiPageResponse<Station>

    func fetchNearbyStations(
        latitude: Double,
        longitude: Double,
        radiusKm: Double,
        page: Int,
        size: Int
    ) async throws -> ApiPageResponse<Station>

    func fetchStationStreams(stationId: Int) async throws -> [StationStream]

    func fetchLeaderboard(countryCode: String?, page: Int, size: Int)
        async throws -> ApiPageResponse<Station>
    func fetchGenres(page: Int, size: Int) async throws -> ApiPageResponse<
        Genre
    >
    func fetchStationsByGenre(genre: String, page: Int, size: Int) async throws
        -> ApiPageResponse<Station>
    func fetchCountries(page: Int, size: Int) async throws -> ApiPageResponse<
        Country
    >

    func searchStations(
        search: String?,
        countryCode: String?,
        cityExternalId: Int?,
        genre: String?,
        orderBy: String,
        orderDir: String,
        page: Int,
        size: Int
    ) async throws -> ApiPageResponse<Station>

    func fetchPopularCities(limit: Int) async throws -> [CityBeacon]
    func fetchPopularCountries(limit: Int) async throws -> [Country]
}

final class RadioRepository: RadioRepositoryProtocol {
    func fetchCountries(page: Int, size: Int) async throws -> ApiPageResponse<
        Country
    > {
        try await client.request(.countries(page: page, size: size))

    }

    func fetchStationStreams(stationId: Int) async throws -> [StationStream] {
        let response: ApiPageResponse<StationStream> = try await client.request(
            .stationStreams(stationId: stationId)
        )

        return response.data
    }

    private let client: any APIClientProtocol

    init(client: any APIClientProtocol = APIClient.shared) {
        self.client = client
    }

    func fetchGlobeCities(
        minLat: Double? = nil,
        maxLat: Double? = nil,
        minLon: Double? = nil,
        maxLon: Double? = nil,

    ) async throws -> [CityBeacon] {
        let page: ApiPageResponse<CityBeacon> = try await client.request(
            .globeCities(
                minLat: minLat,
                maxLat: maxLat,
                minLon: minLon,
                maxLon: maxLon,
                limit: 250
            )
        )
        return page.data
    }

    func fetchStations(
        cityExternalId: Int,
        page: Int = 1,
        size: Int = 20
    ) async throws -> ApiPageResponse<Station> {
        try await client.request(
            .stationsByCity(
                cityExternalId: cityExternalId,
                page: page,
                size: size
            )
        )
    }

    func fetchNearbyStations(
        latitude: Double,
        longitude: Double,
        radiusKm: Double,
        page: Int = 1,
        size: Int = 20
    ) async throws -> ApiPageResponse<Station> {
        try await client.request(
            .nearbyStations(
                latitude: latitude,
                longitude: longitude,
                radiusKm: radiusKm,
                page: page,
                size: size
            )
        )
    }

    func fetchLeaderboard(
        countryCode: String? = nil,
        page: Int = 1,
        size: Int = 20
    ) async throws -> ApiPageResponse<Station> {
        try await client.request(
            .leaderboard(countryCode: countryCode, page: page, size: size)
        )
    }

    func fetchGenres(page: Int = 1, size: Int = 15) async throws
        -> ApiPageResponse<Genre>
    {
        try await client.request(.genres(page: page, size: size))
    }

    func fetchStationsByGenre(
        genre: String,
        page: Int = 1,
        size: Int = 20
    ) async throws -> ApiPageResponse<Station> {
        try await client.request(
            .stationsByGenre(genre: genre, page: page, size: size)
        )
    }

    func searchStations(
        search: String? = nil,
        countryCode: String? = nil,
        cityExternalId: Int? = nil,
        genre: String? = nil,
        orderBy: String = "globalPopularity",
        orderDir: String = "DESC",
        page: Int = 1,
        size: Int = 20
    ) async throws -> ApiPageResponse<Station> {
        try await client.request(
            .searchStations(
                search: search,
                countryCode: countryCode,
                cityExternalId: cityExternalId,
                genre: genre,
                orderBy: orderBy,
                orderDir: orderDir,
                page: page,
                size: size
            )
        )
    }

    func fetchPopularCities(limit: Int = 12) async throws -> [CityBeacon] {
        let response: ApiPageResponse<CityBeacon> = try await client.request(
            .popularCities(limit: limit)
        )
        return response.data
    }

    func fetchPopularCountries(limit: Int = 10) async throws -> [Country] {
        let response: ApiPageResponse<Country> = try await client.request(
            .popularCountries(limit: limit)
        )
        return response.data
    }
}
