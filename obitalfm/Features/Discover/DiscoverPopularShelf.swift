//
//  DiscoverPopularShelf.swift
//  obitalfm
//

import SwiftUI

struct DiscoverPopularShelf: View {
    @Environment(AudioPlayerService.self) private var audioPlayer
    @Environment(\.horizontalSizeClass) private var sizeClass

    let title: String
    let stations: [Station]
    var startRank: Int = 6
    var onSeeAll: (() -> Void)? = nil

    private var tileSize: CGFloat {
        sizeClass == .regular ? 136 : 114
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
            HStack {
                Text(title)
                    .font(AppTheme.Typography.title2)
                Spacer()
                if let onSeeAll {
                    Button(action: onSeeAll) {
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
            }
            .padding(.horizontal, AppTheme.Layout.horizontalPadding(for: sizeClass))

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: AppTheme.Spacing.md) {
                    ForEach(Array(stations.enumerated()), id: \.element.id) { index, station in
                        stationTile(station, rank: startRank + index)
                    }
                }
                .padding(.horizontal, AppTheme.Layout.horizontalPadding(for: sizeClass))
            }
        }
    }

    private func stationTile(_ station: Station, rank: Int) -> some View {
        let isCurrent = audioPlayer.currentStation?.id == station.id

        return Button {
            audioPlayer.play(station: station, queue: stations)
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                ZStack {
                    CachedNetworkImageView(urlString: station.logoUrl, size: tileSize)

                    VStack {
                        HStack {
                            Text("#\(rank)")
                                .font(AppTheme.Typography.mono)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(.ultraThinMaterial, in: Capsule())

                            Spacer()

                            Circle()
                                .fill(AppTheme.Colors.liveIndicator)
                                .frame(width: 6, height: 6)
                        }

                        Spacer()

                        HStack {
                            Spacer()
                            Image(systemName: isCurrent && audioPlayer.state.isPlaying ? "waveform" : "play.fill")
                                .font(.caption2.bold())
                                .foregroundStyle(
                                    isCurrent ? AppTheme.Colors.liveIndicator : AppTheme.Colors.primaryText
                                )
                                .frame(width: 26, height: 26)
                                .background(.ultraThinMaterial, in: Circle())
                        }
                    }
                    .padding(AppTheme.Spacing.sm)
                }
                .frame(width: tileSize, height: tileSize)
                .orbitalCard()

                Text(station.name)
                    .font(AppTheme.Typography.caption.weight(.semibold))
                    .foregroundStyle(isCurrent ? AppTheme.Colors.liveIndicator : AppTheme.Colors.primaryText)
                    .lineLimit(1)

                Text(station.cityName ?? station.countryName ?? "Live")
                    .font(AppTheme.Typography.caption)
                    .foregroundStyle(AppTheme.Colors.secondaryText)
                    .lineLimit(1)
            }
            .frame(width: tileSize, alignment: .leading)
        }
        .buttonStyle(.plain)
    }
}
