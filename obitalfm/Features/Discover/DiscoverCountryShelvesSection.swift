//
//  DiscoverCountryShelvesSection.swift
//  obitalfm
//

import SwiftUI

struct DiscoverCountryShelvesSection: View {
    @Environment(AudioPlayerService.self) private var audioPlayer
    @Environment(\.horizontalSizeClass) private var sizeClass

    let shelves: [CountryShelf]
    let onSeeAllCountry: (Country) -> Void

    var body: some View {
        LazyVStack(alignment: .leading, spacing: AppTheme.Spacing.lg) {
            ForEach(shelves) { shelf in
                if shelf.rank == 1 {
                    staggeredCountryRow(shelf)
                } else {
                    DiscoverPopularShelf(
                        title: "#\(shelf.rank) \(shelf.country.name)",
                        stations: shelf.stations,
                        startRank: 1,
                        onSeeAll: { onSeeAllCountry(shelf.country) }
                    )
                }
            }
        }
    }

    // MARK: - #1 Country Spotlight: Horizontal Staggered Bento Grid

    private enum StaggeredColumn: Identifiable {
        case tall(rank: Int, station: Station)
        case stacked(firstRank: Int, first: Station, secondRank: Int?, second: Station?)

        var id: Int {
            switch self {
            case .tall(let rank, _): rank
            case .stacked(let firstRank, _, _, _): firstRank
            }
        }
    }

    private func buildColumns(from stations: [Station]) -> [StaggeredColumn] {
        var result: [StaggeredColumn] = []
        var idx = 0
        while idx < stations.count {
            result.append(.tall(rank: idx + 1, station: stations[idx]))
            idx += 1

            if idx < stations.count {
                let firstRank = idx + 1
                let first = stations[idx]
                idx += 1

                var secondRank: Int? = nil
                var second: Station? = nil
                if idx < stations.count {
                    secondRank = idx + 1
                    second = stations[idx]
                    idx += 1
                }
                result.append(.stacked(firstRank: firstRank, first: first, secondRank: secondRank, second: second))
            }
        }
        return result
    }

    private func staggeredCountryRow(_ shelf: CountryShelf) -> some View {
        let columns = buildColumns(from: shelf.stations)

        return VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
            HStack {
                HStack(spacing: 6) {
                    Text("#1")
                        .font(AppTheme.Typography.mono)
                        .foregroundStyle(AppTheme.Colors.secondaryText)
                    Text(shelf.country.name)
                        .font(AppTheme.Typography.title2)
                }

                Spacer()

                Button {
                    onSeeAllCountry(shelf.country)
                } label: {
                    HStack(spacing: 3) {
                        Text("See All")
                        Image(systemName: "chevron.right")
                            .font(.caption2.weight(.semibold))
                    }
                    .font(AppTheme.Typography.subheadline)
                    .foregroundStyle(AppTheme.Colors.secondaryText)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, AppTheme.Layout.horizontalPadding(for: sizeClass))

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: AppTheme.Spacing.sm) {
                    ForEach(columns) { column in
                        switch column {
                        case .tall(let rank, let station):
                            tallCard(station: station, rank: rank, queue: shelf.stations)
                        case .stacked(let r1, let s1, let r2, let s2):
                            VStack(spacing: AppTheme.Spacing.sm) {
                                compactCard(station: s1, rank: r1, queue: shelf.stations)
                                if let r2, let s2 {
                                    compactCard(station: s2, rank: r2, queue: shelf.stations)
                                } else {
                                    Spacer(minLength: 0)
                                }
                            }
                            .frame(width: 204, height: 204)
                        }
                    }
                }
                .padding(.horizontal, AppTheme.Layout.horizontalPadding(for: sizeClass))
            }
        }
    }

    private func tallCard(station: Station, rank: Int, queue: [Station]) -> some View {
        let isCurrent = audioPlayer.currentStation?.id == station.id

        return Button {
            audioPlayer.play(station: station, queue: queue)
        } label: {
            VStack(spacing: AppTheme.Spacing.sm) {
                HStack {
                    Text("#\(rank)")
                        .font(AppTheme.Typography.mono)
                        .foregroundStyle(AppTheme.Colors.secondaryText)
                    Spacer()
                    Circle()
                        .fill(AppTheme.Colors.liveIndicator)
                        .frame(width: 6, height: 6)
                }

                Spacer(minLength: 0)

                CachedNetworkImageView(urlString: station.logoUrl, size: 58)
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md))

                VStack(spacing: 2) {
                    Text(station.name)
                        .font(AppTheme.Typography.caption.weight(.semibold))
                        .foregroundStyle(isCurrent ? AppTheme.Colors.liveIndicator : AppTheme.Colors.primaryText)
                        .lineLimit(1)
                    Text(station.cityName ?? station.countryName ?? "Live")
                        .font(AppTheme.Typography.caption)
                        .foregroundStyle(AppTheme.Colors.secondaryText)
                        .lineLimit(1)
                }

                Spacer(minLength: 0)

                Divider()

                HStack {
                    Text(station.genreText?.isEmpty == false ? station.genreText! : "Live")
                        .font(AppTheme.Typography.caption)
                        .foregroundStyle(AppTheme.Colors.secondaryText)
                        .lineLimit(1)
                    Spacer()
                    Image(systemName: isCurrent && audioPlayer.state.isPlaying ? "waveform" : "play.fill")
                        .font(.caption2.bold())
                        .foregroundStyle(isCurrent ? AppTheme.Colors.liveIndicator : AppTheme.Colors.primaryText)
                        .frame(width: 24, height: 24)
                        .background(AppTheme.Colors.elevatedFill, in: Circle())
                }
            }
            .padding(12)
            .frame(width: 152, height: 204)
            .orbitalCard()
        }
        .buttonStyle(.plain)
    }

    private func compactCard(station: Station, rank: Int, queue: [Station]) -> some View {
        let isCurrent = audioPlayer.currentStation?.id == station.id

        return Button {
            audioPlayer.play(station: station, queue: queue)
        } label: {
            HStack(spacing: AppTheme.Spacing.sm) {
                CachedNetworkImageView(urlString: station.logoUrl, size: 42)
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.sm))

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 4) {
                        Text("#\(rank)")
                            .font(AppTheme.Typography.mono)
                            .foregroundStyle(AppTheme.Colors.secondaryText)
                        Circle()
                            .fill(AppTheme.Colors.liveIndicator)
                            .frame(width: 5, height: 5)
                    }

                    Text(station.name)
                        .font(AppTheme.Typography.caption.weight(.semibold))
                        .foregroundStyle(isCurrent ? AppTheme.Colors.liveIndicator : AppTheme.Colors.primaryText)
                        .lineLimit(1)

                    Text(station.cityName ?? "Live")
                        .font(AppTheme.Typography.caption)
                        .foregroundStyle(AppTheme.Colors.secondaryText)
                        .lineLimit(1)
                }

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 10)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .orbitalCard()
        }
        .buttonStyle(.plain)
    }
}
