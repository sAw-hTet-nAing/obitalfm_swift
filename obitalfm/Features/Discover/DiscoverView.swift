//
//  DiscoverView.swift
//  obitalfm
//
//  Created by sAw on 30/12/2026.
//

import SwiftUI

struct DiscoverView: View {
    @Bindable var router: AppRouterViewModel
    @State private var viewModel = DiscoverViewModel()

    var body: some View {
        ScrollView {
            switch viewModel.loadState {
            case .idle, .loading:
                ProgressView("Tuning worldwide signals…")
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, AppTheme.Spacing.lg * 3)

            case .failed(let message):
                ContentUnavailableView {
                    Label("Couldn't Load Discover", systemImage: "wifi.exclamationmark")
                } description: {
                    Text(message)
                } actions: {
                    Button("Try Again") {
                        Task {
                            await viewModel.refresh(
                                userCoordinate: router.locationManager.lastCoordinate
                            )
                        }
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding(.vertical, AppTheme.Spacing.lg * 2)

            case .loaded:
                LazyVStack(alignment: .leading, spacing: AppTheme.Spacing.lg) {
                    if !viewModel.top5CountryStations.isEmpty {
                        DiscoverHeroCarousel(
                            countryName: viewModel.activeCountryName,
                            stations: viewModel.top5CountryStations
                        )
                    }

                    if !viewModel.popularStations.isEmpty {
                        DiscoverPopularShelf(
                            title: "Popular Right Now",
                            stations: viewModel.popularStations,
                            startRank: 6,
                            onSeeAll: {
                                router.openSearch(with: SearchFilter(sort: .popularity))
                            }
                        )
                    }

                    if !viewModel.genres.isEmpty {
                        DiscoverGenresGrid(genres: viewModel.genres) { genre in
                            router.openSearch(
                                with: SearchFilter(sort: .popularity, genre: genre.name)
                            )
                        }
                    }

                    if !viewModel.nearbyStations.isEmpty {
                        DiscoverNearbyShelf(stations: viewModel.nearbyStations) {
                            router.selectedTab = .globe
                        }
                    }

                    if !viewModel.popularCities.isEmpty {
                        DiscoverPopularCitiesRail(
                            cities: viewModel.popularCities,
                            onSelectCity: { city in
                                router.openSearch(
                                    with: SearchFilter(
                                        sort: .popularity,
                                        cityExternalId: city.cityExternalId,
                                        cityName: city.name
                                    )
                                )
                            },
                            onOpenGlobe: {
                                router.selectedTab = .globe
                            }
                        )
                    }

                    if !viewModel.countryShelves.isEmpty {
                        DiscoverCountryShelvesSection(shelves: viewModel.countryShelves) { country in
                            router.openSearch(
                                with: SearchFilter(
                                    sort: .popularity,
                                    countryCode: country.code,
                                    countryName: country.name
                                )
                            )
                        }
                    }
                }
                .padding(.vertical, AppTheme.Spacing.md)
            }
        }
        .background(AppTheme.Colors.background)
        .navigationTitle("Discover")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    router.selectedTab = .globe
                } label: {
                    Label("Globe", systemImage: "globe")
                }
            }
        }
        .refreshable {
            await viewModel.refresh(userCoordinate: router.locationManager.lastCoordinate)
        }
        .task {
            await viewModel.loadInitial(userCoordinate: router.locationManager.lastCoordinate)
        }
    }
}

#Preview("Discover — Dark") {
    NavigationStack {
        DiscoverView(router: AppRouterViewModel())
    }
    .environment(AudioPlayerService())
    .environment(LibraryStore())
    .preferredColorScheme(.dark)
}
