//
//  StationRowView.swift
//  obitalfm
//
//  Created by sAw on 30/12/2026.
//


import SwiftUI

struct StationRowView: View {
    @Environment(AudioPlayerService.self) private var audioPlayer
    let station: Station
    var rank: Int? = nil

    private var isCurrent: Bool {
        audioPlayer.currentStation?.id == station.id
    }

    var body: some View {
        HStack(spacing: AppTheme.Spacing.md) {
            if let rank {
                Text("\(rank)")
                    .font(AppTheme.Typography.mono)
                    .foregroundStyle(AppTheme.Colors.secondaryText)
                    .frame(width: 22, alignment: .trailing)
            }

            CachedNetworkImageView(urlString: station.logoUrl, size: 44)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.sm))

            VStack(alignment: .leading, spacing: 2) {
                Text(station.name)
                    .font(AppTheme.Typography.headline)
                    .foregroundStyle(isCurrent ? AppTheme.Colors.liveIndicator : AppTheme.Colors.primaryText)
                    .lineLimit(1)

                Text(subtitleText)
                    .font(AppTheme.Typography.caption)
                    .foregroundStyle(AppTheme.Colors.secondaryText)
                    .lineLimit(1)
            }

            Spacer()

            if isCurrent {
                if audioPlayer.state.isLoading {
                    ProgressView()
                } else if audioPlayer.state.isPlaying {
                    Image(systemName: "waveform")
                        .foregroundStyle(AppTheme.Colors.liveIndicator)
                        .symbolEffect(.variableColor.iterative)
                }
            }
        }
        .contentShape(Rectangle())
    }

    private var subtitleText: String {
        if !station.displayLocation.isEmpty { return station.displayLocation }
        if let genre = station.genreText, !genre.isEmpty { return genre }
        return "Live Radio"
    }
}
