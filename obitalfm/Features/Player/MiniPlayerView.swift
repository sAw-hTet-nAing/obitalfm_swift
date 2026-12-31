//
//  MiniPlayerView.swift
//  obitalfm
//
//  Created by sAw on 30/12/2026.
//

import SwiftUI

struct MiniPlayerView: View {
    @Environment(AudioPlayerService.self) private var audioPlayer
    var onTap: () -> Void

    var body: some View {
        if let station = audioPlayer.currentStation {
            HStack(spacing: AppTheme.Spacing.md) {
                CachedNetworkImageView(urlString: station.logoUrl, size: 36)
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.sm))
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(station.name)
                        .font(AppTheme.Typography.subheadline.weight(.semibold))
                        .lineLimit(1)

                    subtitleView(for: station)
                }

                Spacer()

                playPauseButton
            }
            .padding(.horizontal, AppTheme.Spacing.md)
            .contentShape(Rectangle())
            .onTapGesture(perform: onTap)
        }
    }

    @ViewBuilder
    private func subtitleView(for station: Station) -> some View {
        switch audioPlayer.state {
        case .loading:
            Text("Connecting…")
                .font(AppTheme.Typography.caption)
                .foregroundStyle(AppTheme.Colors.secondaryText)
        case .failed(let message):
            Text(message)
                .font(AppTheme.Typography.caption)
                .foregroundStyle(.red)
                .lineLimit(1)
        default:
            HStack(spacing: 4) {
                Circle()
                    .fill(AppTheme.Colors.liveIndicator)
                    .frame(width: 6, height: 6)
                Text(
                    station.displayLocation.isEmpty
                        ? "Live Radio" : station.displayLocation
                )
                .font(AppTheme.Typography.caption)
                .foregroundStyle(AppTheme.Colors.secondaryText)
                .lineLimit(1)
            }
        }
    }

    private var playPauseButton: some View {
        Button {
            audioPlayer.togglePlayPause()
        } label: {
            if audioPlayer.state.isLoading {
                ProgressView()
                    .frame(width: 28, height: 28)
            } else {
                Image(
                    systemName: audioPlayer.state.isPlaying
                        ? "pause.fill" : "play.fill"
                )
                .font(.title3)
                .frame(width: 28, height: 28)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(audioPlayer.state.isPlaying ? "Pause" : "Play")
    }
}


#Preview("MiniPlayer — Playing") {
    let player = AudioPlayerService()
    player.currentStation = .preview
    player.state = .playing

    return MiniPlayerView(onTap: {})
        .padding(.vertical, AppTheme.Spacing.sm)
        .background(.ultraThinMaterial, in: Capsule())
        .padding()
        .environment(player)
}
