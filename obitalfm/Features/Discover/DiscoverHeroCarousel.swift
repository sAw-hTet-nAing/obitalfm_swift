//
//  DiscoverHeroCarousel.swift
//  obitalfm
//

import SwiftUI

struct DiscoverHeroCarousel: View {
    @Environment(AudioPlayerService.self) private var audioPlayer
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.horizontalSizeClass) private var sizeClass

    let countryName: String
    let stations: [Station]

    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
            HStack {
                Text("Top 5 in \(countryName)")
                    .font(AppTheme.Typography.title2)
                Spacer()
                HStack(spacing: 5) {
                    Circle()
                        .fill(AppTheme.Colors.liveIndicator)
                        .frame(width: 6, height: 6)
                    Text("LIVE")
                        .font(AppTheme.Typography.mono)
                        .foregroundStyle(AppTheme.Colors.secondaryText)
                }
            }
            .padding(.horizontal, AppTheme.Layout.horizontalPadding(for: sizeClass))

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: AppTheme.Spacing.md) {
                    ForEach(Array(stations.enumerated()), id: \.element.id) { index, station in
                        heroCard(station: station, rank: index + 1)
                            .containerRelativeFrame(.horizontal) { width, _ in
                                sizeClass == .regular ? min(width * 0.44, 360) : width * 0.84
                            }
                    }
                }
                .scrollTargetLayout()
                .padding(.horizontal, AppTheme.Layout.horizontalPadding(for: sizeClass))
            }
            .scrollTargetBehavior(.viewAligned)
        }
    }

    private func heroCard(station: Station, rank: Int) -> some View {
        let isPlayingThis = audioPlayer.currentStation?.id == station.id && audioPlayer.state.isPlaying

        return Button {
            audioPlayer.play(station: station, queue: stations)
        } label: {
            ZStack(alignment: .topTrailing) {
                orbitalWatermark

                VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                    HStack {
                        HStack(spacing: 6) {
                            Circle()
                                .fill(AppTheme.Colors.liveIndicator)
                                .frame(width: 6, height: 6)
                            Text("#\(rank) IN \(countryName.uppercased())")
                                .font(AppTheme.Typography.caption.weight(.semibold))
                                .tracking(0.8)
                                .foregroundStyle(AppTheme.Colors.secondaryText)
                                .lineLimit(1)
                        }

                        Spacer()

                        if let dial = dialText(for: station) {
                            Text(dial)
                                .font(AppTheme.Typography.mono)
                                .foregroundStyle(AppTheme.Colors.secondaryText)
                        }
                    }

                    HStack(spacing: AppTheme.Spacing.md) {
                        CachedNetworkImageView(urlString: station.logoUrl, size: 52)
                            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.sm))

                        VStack(alignment: .leading, spacing: 3) {
                            Text(station.name)
                                .font(AppTheme.Typography.headline)
                                .foregroundStyle(AppTheme.Colors.primaryText)
                                .lineLimit(1)

                            Text(station.displayLocation.isEmpty ? "Global Broadcast" : station.displayLocation)
                                .font(AppTheme.Typography.caption)
                                .foregroundStyle(AppTheme.Colors.secondaryText)
                                .lineLimit(1)
                        }

                        Spacer(minLength: 0)
                    }

                    Divider()

                    HStack {
                        Text(station.genreText?.isEmpty == false ? station.genreText! : "Live Radio")
                            .font(AppTheme.Typography.caption)
                            .foregroundStyle(AppTheme.Colors.secondaryText)
                            .lineLimit(1)

                        Spacer()

                        Text(isPlayingThis ? "Playing" : "Play")
                            .font(AppTheme.Typography.caption.weight(.semibold))
                            .foregroundStyle(colorScheme == .dark ? .black : .white)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 6)
                            .background(AppTheme.Colors.primaryText, in: Capsule())
                    }
                }
                .padding(AppTheme.Spacing.md)
            }
            .clipped()
            .orbitalCard()
        }
        .buttonStyle(.plain)
    }

    private var orbitalWatermark: some View {
        ZStack {
            Circle().stroke(AppTheme.Colors.primaryText, lineWidth: 1.5).frame(width: 48, height: 48)
            Circle().stroke(AppTheme.Colors.primaryText, style: StrokeStyle(lineWidth: 1, dash: [8, 6])).frame(width: 82, height: 82)
            Circle().stroke(AppTheme.Colors.primaryText, lineWidth: 0.75).frame(width: 112, height: 112)
        }
        .opacity(0.06)
        .offset(x: 24, y: -24)
        .allowsHitTesting(false)
    }

    private func dialText(for station: Station) -> String? {
        guard let value = station.dialValue, !value.isEmpty else { return nil }
        if let band = station.dialBand, !band.isEmpty { return "\(value) \(band)" }
        return value
    }
}
