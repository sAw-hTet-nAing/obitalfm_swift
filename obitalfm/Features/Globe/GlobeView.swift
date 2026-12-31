//
//  GlobeView.swift
//  obitalfm
//
//  Created by sAw on 30/12/2026.
//

import MapKit
import SwiftUI

struct GlobeView: View {
    @Bindable var router: AppRouterViewModel
    @Environment(AudioPlayerService.self) private var audioPlayer
    @State private var viewModel = GlobeViewModel()
    @State private var cameraPosition: MapCameraPosition = .camera(
        MapCamera(
            centerCoordinate: CLLocationCoordinate2D(latitude: 20, longitude: 10),
            distance: 18_000_000
        )
    )

    var body: some View {
        ZStack(alignment: .top) {
            Map(position: $cameraPosition) {
                if viewModel.tier == .globalBeacons {
                    ForEach(viewModel.beaconState.value ?? []) { beacon in
                        Annotation(beacon.name, coordinate: beacon.coordinate) {
                            Button {
                                viewModel.selectCity(beacon)
                            } label: {
                                beaconDot(radioCount: beacon.radioCount)
                            }
                            .buttonStyle(.plain)
                        }
                        .annotationTitles(.hidden)
                    }
                } else {
                    let stations = viewModel.nearByStationState.value ?? []
                    ForEach(stations) { station in
                        if let coord = station.coordinate {
                            Annotation(station.name, coordinate: coord) {
                                Button {
                                    audioPlayer.play(station: station, queue: stations)
                                } label: {
                                    stationPin(isCurrent: audioPlayer.currentStation?.id == station.id)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
            .mapStyle(.imagery(elevation: .realistic))
            .onMapCameraChange(frequency: .onEnd) { context in
                viewModel.handleCameraChange(
                    region: context.region,
                    distance: context.camera.distance
                )
            }
            .ignoresSafeArea(edges: .bottom)

            statusPill
                .padding(.top, AppTheme.Spacing.sm)
        }
        .navigationTitle("Globe")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    flyToUserLocation()
                } label: {
                    Image(systemName: "location.fill")
                }
                .accessibilityLabel("Center on my location")
            }
        }
        .task {
            await viewModel.loadInitialBeacons()
            if let request = router.globeFocusRequest {
                fly(to: request.coordinate, distance: 600_000)
                router.globeFocusRequest = nil
            }
        }
        .onChange(of: router.globeFocusRequest) { _, request in
            guard let request else { return }
            fly(to: request.coordinate, distance: 600_000)
            router.globeFocusRequest = nil
        }
        .sheet(item: $viewModel.selectedCity) { city in
            CityStationsSheet(city: city, state: viewModel.cityStationState)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
    }

    private func beaconDot(radioCount: Int) -> some View {
        let size: CGFloat = radioCount >= 20 ? 14 : (radioCount >= 5 ? 10 : 8)
        return ZStack {
            Circle()
                .fill(AppTheme.Colors.liveIndicator.opacity(0.28))
                .frame(width: size + 8, height: size + 8)
            Circle()
                .fill(AppTheme.Colors.liveIndicator)
                .frame(width: size, height: size)
        }
    }

    private func stationPin(isCurrent: Bool) -> some View {
        Image(systemName: isCurrent ? "waveform" : "dot.radiowaves.left.and.right")
            .font(AppTheme.Typography.caption)
            .foregroundStyle(isCurrent ? Color.black : AppTheme.Colors.background)
            .padding(AppTheme.Spacing.sm)
            .background(
                isCurrent ? Color.white : AppTheme.Colors.liveIndicator,
                in: Circle()
            )
    }

    private var statusPill: some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            Circle()
                .fill(AppTheme.Colors.liveIndicator)
                .frame(width: 8, height: 8)

            if viewModel.tier == .globalBeacons {
                switch viewModel.beaconState {
                case .idle, .loading:
                    Text("Scanning frequencies…")
                case .loaded(let cities):
                    Text("\(cities.count) Cities · Live")
                case .failed(let message):
                    Text(message).foregroundStyle(.red)
                }
            } else {
                switch viewModel.nearByStationState {
                case .idle, .loading:
                    Text("Scanning nearby…")
                case .loaded(let stations):
                    Text("\(stations.count) Nearby Stations")
                case .failed(let message):
                    Text(message).foregroundStyle(.red)
                }
            }
        }
        .font(AppTheme.Typography.caption)
        .padding(.horizontal, AppTheme.Spacing.md)
        .padding(.vertical, AppTheme.Spacing.sm)
        .background(.ultraThinMaterial, in: Capsule())
    }

    private func flyToUserLocation() {
        guard let coord = router.locationManager.lastCoordinate else {
            router.locationManager.requestPermission()
            router.locationManager.requestSingleLocation()
            return
        }
        fly(to: coord, distance: 800_000)
    }

    private func fly(to coordinate: CLLocationCoordinate2D, distance: CLLocationDistance) {
        withAnimation(.easeInOut(duration: 1.0)) {
            cameraPosition = .camera(
                MapCamera(centerCoordinate: coordinate, distance: distance)
            )
        }
    }
}

#Preview("Globe — Dark") {
    NavigationStack {
        GlobeView(router: AppRouterViewModel())
    }
    .environment(AudioPlayerService())
    .preferredColorScheme(.dark)
}
