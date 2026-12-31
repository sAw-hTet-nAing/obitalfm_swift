//
//  DiscoverNearbyShelf.swift
//  obitalfm
//

import SwiftUI

struct DiscoverNearbyShelf: View {
    @Environment(AudioPlayerService.self) private var audioPlayer
    @Environment(\.horizontalSizeClass) private var sizeClass

    let stations: [Station]
    let onOpenGlobe: () -> Void

    private var chunks: [[Station]] {
        stride(from: 0, to: stations.count, by: 3).map {
            Array(stations[$0..<min($0 + 3, stations.count)])
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
            HStack {
                Text("Stations Near You")
                    .font(AppTheme.Typography.title2)
                Spacer()
                Button(action: onOpenGlobe) {
                    HStack(spacing: 3) {
                        Text("On Globe")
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
                LazyHStack(alignment: .top, spacing: AppTheme.Spacing.md) {
                    ForEach(Array(chunks.enumerated()), id: \.offset) { _, chunk in
                        VStack(spacing: 0) {
                            ForEach(Array(chunk.enumerated()), id: \.element.id) { idx, station in
                                Button {
                                    audioPlayer.play(station: station, queue: stations)
                                } label: {
                                    StationRowView(station: station)
                                        .padding(.horizontal, AppTheme.Spacing.md)
                                        .padding(.vertical, 10)
                                }
                                .buttonStyle(.plain)

                                if idx < chunk.count - 1 {
                                    Divider().padding(.leading, 68)
                                }
                            }
                        }
                        .orbitalCard()
                        .containerRelativeFrame(.horizontal) { width, _ in
                            sizeClass == .regular ? min(width * 0.45, 360) : width * 0.86
                        }
                    }
                }
                .scrollTargetLayout()
                .padding(.horizontal, AppTheme.Layout.horizontalPadding(for: sizeClass))
            }
            .scrollTargetBehavior(.viewAligned)
        }
    }
}
