//
//  SearchView.swift
//  obitalfm
//

import SwiftUI

struct SearchView: View {
    @Bindable var router: AppRouterViewModel
    @Environment(AudioPlayerService.self) private var audioPlayer
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.horizontalSizeClass) private var sizeClass

    @State private var viewModel = SearchViewModel()

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                if viewModel.filter.hasActiveContextFilters {
                    activeFilterChips
                }

                if !viewModel.quickGenres.isEmpty {
                    genreQuickBar
                }

                resultsHeader

                resultsList
            }
            .padding(.vertical, AppTheme.Spacing.sm)
        }
        .background(AppTheme.Colors.background)
        .navigationTitle("Search")
        .searchable(
            text: $viewModel.filter.query,
            prompt: "Stations, cities, countries"
        )
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                sortPicker
            }
        }
        .onChange(of: viewModel.filter.query) { _, _ in
            viewModel.onQueryChanged()
        }
        .onChange(of: router.searchTriggerId) { _, newId in
            viewModel.applyExternalFilter(router.searchFilter, triggerId: newId)
        }
        .task {
            await viewModel.loadInitialIfNeeded(
                routerFilter: router.searchFilter,
                triggerId: router.searchTriggerId
            )
        }
    }

    // MARK: - Subviews

    private var sortPicker: some View {
        HStack(spacing: 2) {
            ForEach(StationSort.allCases) { option in
                let isSelected = viewModel.filter.sort == option
                Button {
                    viewModel.setSort(option)
                } label: {
                    Text(option.label)
                        .font(AppTheme.Typography.caption.weight(.medium))
                        .padding(.horizontal, AppTheme.Spacing.sm)
                        .padding(.vertical, 4)
                        .foregroundStyle(
                            isSelected
                                ? (colorScheme == .dark ? Color.black : Color.white)
                                : AppTheme.Colors.secondaryText
                        )
                        .background(
                            isSelected ? AppTheme.Colors.primaryText : Color.clear,
                            in: RoundedRectangle(cornerRadius: 7)
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(3)
        .background(AppTheme.Colors.elevatedFill, in: RoundedRectangle(cornerRadius: 9))
    }

    private var activeFilterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: AppTheme.Spacing.sm) {
                if let genre = viewModel.filter.genre {
                    removableChip("Genre: \(genre)") {
                        viewModel.setGenre(nil)
                    }
                }
                if let city = viewModel.filter.cityName {
                    removableChip("City: \(city)") {
                        viewModel.clearCity()
                    }
                }
                if let country = viewModel.filter.countryName ?? viewModel.filter.countryCode {
                    removableChip("Country: \(country)") {
                        viewModel.clearCountry()
                    }
                }
            }
            .padding(.horizontal, AppTheme.Layout.horizontalPadding(for: sizeClass))
        }
    }

    private func removableChip(_ title: String, onRemove: @escaping () -> Void) -> some View {
        Button(action: onRemove) {
            HStack(spacing: 6) {
                Text(title)
                Image(systemName: "xmark")
                    .font(.caption2.weight(.bold))
            }
            .font(AppTheme.Typography.caption.weight(.semibold))
            .foregroundStyle(colorScheme == .dark ? Color.black : Color.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(AppTheme.Colors.primaryText, in: Capsule())
        }
        .buttonStyle(.plain)
    }

    private var genreQuickBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(spacing: AppTheme.Spacing.sm) {
                genrePill(title: "All", isSelected: viewModel.filter.genre == nil) {
                    viewModel.setGenre(nil)
                }

                ForEach(viewModel.quickGenres) { genre in
                    let selected = viewModel.filter.genre?.lowercased() == genre.name.lowercased()
                    genrePill(title: genre.name, isSelected: selected) {
                        viewModel.setGenre(genre.name)
                    }
                }
            }
            .padding(.horizontal, AppTheme.Layout.horizontalPadding(for: sizeClass))
        }
    }

    private func genrePill(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(AppTheme.Typography.caption.weight(.medium))
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .foregroundStyle(
                    isSelected
                        ? (colorScheme == .dark ? Color.black : Color.white)
                        : AppTheme.Colors.secondaryText
                )
                .background(
                    isSelected ? AppTheme.Colors.primaryText : AppTheme.Colors.cardBackground,
                    in: Capsule()
                )
        }
        .buttonStyle(.plain)
    }

    private var resultsHeader: some View {
        HStack {
            Text(
                viewModel.stationsState.items.isEmpty && viewModel.stationsState.isLoadingInitial
                    ? "Searching…"
                    : "\(viewModel.stationsState.items.count) stations · Sorted by \(viewModel.filter.sort == .popularity ? "Popularity" : "Name")"
            )
            .font(AppTheme.Typography.caption)
            .foregroundStyle(AppTheme.Colors.secondaryText)

            Spacer()

            if !viewModel.filter.isEmpty {
                Button("Reset") {
                    viewModel.resetAllFilters()
                }
                .font(AppTheme.Typography.caption.weight(.medium))
                .foregroundStyle(AppTheme.Colors.secondaryText)
            }
        }
        .padding(.horizontal, AppTheme.Layout.horizontalPadding(for: sizeClass))
    }

    @ViewBuilder
    private var resultsList: some View {
        let padding = AppTheme.Layout.horizontalPadding(for: sizeClass)

        switch viewModel.stationsState.phase {
        case .idle, .loading:
            ProgressView("Searching frequencies…")
                .frame(maxWidth: .infinity)
                .padding(.vertical, AppTheme.Spacing.lg * 2)

        case .failed(let message):
            ContentUnavailableView(
                "Search Failed",
                systemImage: "wifi.exclamationmark",
                description: Text(message)
            )
            .padding(.horizontal, padding)

        case .loaded, .loadingMore, .loadMoreFailed:
            if viewModel.stationsState.items.isEmpty {
                ContentUnavailableView {
                    Label("No Stations Found", systemImage: "radio")
                } description: {
                    Text("Try clearing filters or searching another station, city, or country.")
                } actions: {
                    if !viewModel.filter.isEmpty {
                        Button("Reset Filters") {
                            viewModel.resetAllFilters()
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
                .padding(.top, AppTheme.Spacing.lg)
            } else {
                LazyVStack(spacing: 0) {
                    ForEach(Array(viewModel.stationsState.items.enumerated()), id: \.element.id) { index, station in
                        Button {
                            audioPlayer.play(
                                station: station,
                                queue: viewModel.stationsState.items
                            )
                        } label: {
                            StationRowView(
                                station: station,
                                rank: viewModel.filter.sort == .popularity ? index + 1 : nil
                            )
                            .padding(.horizontal, AppTheme.Spacing.md)
                            .padding(.vertical, 12)
                        }
                        .buttonStyle(.plain)
                        .onAppear {
                            viewModel.loadMoreIfNeeded(currentItem: station)
                        }

                        if index < viewModel.stationsState.items.count - 1 {
                            Divider()
                                .padding(.leading, viewModel.filter.sort == .popularity ? 92 : 68)
                        }
                    }
                }
                .orbitalCard()
                .padding(.horizontal, padding)

                if viewModel.stationsState.isLoadingMore {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, AppTheme.Spacing.md)
                } else if case .loadMoreFailed(let message) = viewModel.stationsState.phase {
                    Button("Retry (\(message))") {
                        Task { await viewModel.loadNextPage() }
                    }
                    .font(AppTheme.Typography.caption)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, AppTheme.Spacing.sm)
                }
            }
        }
    }
}

#Preview("Search — Dark") {
    NavigationStack {
        SearchView(router: AppRouterViewModel())
    }
    .environment(AudioPlayerService())
    .preferredColorScheme(.dark)
}
