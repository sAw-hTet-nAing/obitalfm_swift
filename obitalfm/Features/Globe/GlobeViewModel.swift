//
//  GlobeViewModel.swift
//  obitalfm
//
//  Created by sAw on 30/12/2026.
//

import Foundation
import MapKit
import Observation

@MainActor
@Observable
final class GlobeViewModel {
    var beaconState: LoadState<[CityBeacon]> = .idle
    // Zoom Beacon
    enum ZoomTier: Equatable {
        case globalBeacons
        case regionalStations
    }
    var tier: ZoomTier = .globalBeacons
    var nearByStationState: LoadState<[Station]> = .idle
    private var cameraFetchTask: Task<Void, Never>?

    private let regionalThresholdMeters: CLLocationDistance = 1_200_000  // 1,200km

    // Select City
    var selectedCity: CityBeacon?
    var cityStationState: LoadState<[Station]> = .idle
    private var cityFetchTask: Task<Void, Never>?

    private let repo: any RadioRepositoryProtocol

    init(repo: (any RadioRepositoryProtocol)? = nil) {
        self.repo = repo ?? RadioRepository()
    }

    func loadInitialBeacons() async {
        guard case .idle = beaconState else {
            return
        }

        beaconState = .loading

        do {
            let cities = try await repo.fetchGlobeCities(
                minLat: nil,
                maxLat: nil,
                minLon: nil,
                maxLon: nil,
            )

            beaconState = .loaded(cities)
        } catch {
            beaconState = .failed(error.localizedDescription)
        }

    }

    func selectCity(_ beacon: CityBeacon) {
        selectedCity = beacon
        cityStationState = .loading

        cityFetchTask?.cancel()

        cityFetchTask = Task {
            do {
                let response = try await repo.fetchStations(
                    cityExternalId: beacon.cityExternalId,
                    page: 1,
                    size: 30
                )

                guard !Task.isCancelled else { return }

                cityStationState = .loaded(response.data)
            } catch is CancellationError {
                return
            } catch {
                cityStationState = .failed(error.localizedDescription)
            }
        }
    }

    func handleCameraChange(
        region: MKCoordinateRegion,
        distance: CLLocationDistance
    ) {
        cameraFetchTask?.cancel()

        let newTier: ZoomTier =
            distance < regionalThresholdMeters
            ? .regionalStations : .globalBeacons

        tier = newTier

        cameraFetchTask = Task {
            do {
                try await Task.sleep(for: .milliseconds(250))
            } catch {
                return
            }

            guard !Task.isCancelled else { return }

            switch newTier {
            case .globalBeacons:
                await loadBeacons(in: region, distance: distance)
            case .regionalStations:
                await loadNearByStation(center: region.center, distance: distance)
            }
        }
    }

    private func loadBeacons(
        in region: MKCoordinateRegion,
        distance: CLLocationDistance
    ) async {
        let useBounds = distance < 12_000_000
        let minLat =
            useBounds
            ? max(-90, region.center.latitude - region.span.latitudeDelta / 2)
            : nil
        let maxLat =
            useBounds
            ? min(90, region.center.latitude + region.span.latitudeDelta / 2)
            : nil

        let minLon =
            useBounds
            ? normalizeLongitude(
                region.center.longitude - region.span.longitudeDelta / 2
            ) : nil
        let maxLon =
            useBounds
            ? normalizeLongitude(
                region.center.longitude + region.span.longitudeDelta / 2
            ) : nil

        do {
            let cities = try await repo.fetchGlobeCities(
                minLat: minLat,
                maxLat: maxLat,
                minLon: minLon,
                maxLon: maxLon
            )

            guard !Task.isCancelled else { return }

            beaconState = .loaded(cities)
        } catch is CancellationError {
            return
        } catch {
            beaconState = .failed(error.localizedDescription)
        }

    }

    private func loadNearByStation(
        center: CLLocationCoordinate2D,
        distance: CLLocationDistance
    ) async {
        nearByStationState = .loading

        let radiusKm = min(max((distance / 1000.0) * 0.4, 10), 500)

        do {
            let response = try await repo.fetchNearbyStations(
                latitude: center.latitude,
                longitude: center.longitude,
                radiusKm: radiusKm,
                page: 1,
                size: 100
            )

            guard !Task.isCancelled else { return }

            nearByStationState = .loaded(response.data)
        } catch is CancellationError {
            return
        } catch {
            nearByStationState = .failed(error.localizedDescription)
        }

    }

    private func normalizeLongitude(_ lon: Double) -> Double {
        guard lon.isFinite else { return 0 }
        var value = lon.truncatingRemainder(dividingBy: 360)
        if value > 180 { value -= 360 }
        if value < -180 { value += 360 }
        return value
    }
}
