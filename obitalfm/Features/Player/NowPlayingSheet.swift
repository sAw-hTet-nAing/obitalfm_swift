//
//  NowPlayingSheet.swift
//  obitalfm
//
//  Created by sAw on 30/12/2026.
//

import CoreLocation
import SwiftUI

struct NowPlayingSheet: View {
    @Environment(AudioPlayerService.self) private var audioPlayer
    @Environment(LibraryStore.self) private var libraryStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    var onLocateOnGlobe: ((CLLocationCoordinate2D) -> Void)? = nil

    var body: some View {
        if let station = audioPlayer.currentStation {
            GeometryReader { proxy in
                let isCompactHeight = proxy.size.height < 700
                let artworkSize: CGFloat = isCompactHeight ? 148 : 210
                let sectionSpacing = isCompactHeight ? AppTheme.Spacing.md : AppTheme.Spacing.lg

                ScrollView(showsIndicators: false) {
                    VStack(spacing: sectionSpacing) {
                        headerBar(for: station)
                        Spacer(minLength: 0)

                        OrbitalArtworkView(
                            logoUrl: station.logoUrl,
                            state: audioPlayer.state,
                            size: artworkSize
                        )

                        VStack(spacing: AppTheme.Spacing.sm) {
                            Text(station.name)
                                .font(AppTheme.Typography.title2)
                                .multilineTextAlignment(.center)
                                .lineLimit(2)

                            if let genre = station.genreText, !genre.isEmpty {
                                Text(genre)
                                    .font(AppTheme.Typography.caption)
                                    .foregroundStyle(AppTheme.Colors.secondaryText)
                                    .lineLimit(1)
                            }
                        }

                        streamQualityCard

                        transportControls

                        utilityBar(for: station)

                        Spacer(minLength: 0)
                    }
                    .frame(minHeight: proxy.size.height - (AppTheme.Spacing.md * 2))
                    .padding(.horizontal, AppTheme.Spacing.lg)
                    .padding(.vertical, AppTheme.Spacing.md)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            .background(sheetBackground.ignoresSafeArea())
        }
    }

    // MARK: - Subviews

    private func headerBar(for station: Station) -> some View {
        let isFav = libraryStore.isFavorite(station.id)

        return HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.down")
                    .font(AppTheme.Typography.headline)
                    .frame(width: 36, height: 36)
                    .background(AppTheme.Colors.elevatedFill, in: Circle())
            }
            .tint(AppTheme.Colors.primaryText)

            Spacer()

            VStack(spacing: 2) {
                Text("NOW TUNING")
                    .font(AppTheme.Typography.caption)
                    .tracking(1.2)
                    .foregroundStyle(AppTheme.Colors.secondaryText)
                Text(
                    station.displayLocation.isEmpty
                        ? "Live Radio" : station.displayLocation
                )
                .font(AppTheme.Typography.footnote.weight(.medium))
                .lineLimit(1)
            }

            Spacer()

            Button {
                libraryStore.toggleFavorite(station)
            } label: {
                Image(systemName: isFav ? "heart.fill" : "heart")
                    .font(AppTheme.Typography.headline)
                    .foregroundStyle(isFav ? AppTheme.Colors.liveIndicator : AppTheme.Colors.primaryText)
                    .frame(width: 36, height: 36)
                    .background(AppTheme.Colors.elevatedFill, in: Circle())
            }
            .accessibilityLabel(isFav ? "Remove from Favorites" : "Add to Favorites")
        }
    }

    private var streamQualityCard: some View {
        VStack(spacing: AppTheme.Spacing.sm) {
            HStack {
                Text("Audio Stream")
                    .font(AppTheme.Typography.caption)
                    .foregroundStyle(AppTheme.Colors.secondaryText)
                Spacer()
                if let stream = audioPlayer.currentStream {
                    Text(streamLabel(stream))
                        .font(AppTheme.Typography.mono)
                }
            }

            if audioPlayer.availableStreams.count > 1 {
                HStack(spacing: AppTheme.Spacing.sm) {
                    ForEach(Array(audioPlayer.availableStreams.prefix(3))) { stream in
                        let isSelected = audioPlayer.currentStream?.id == stream.id
                        Button {
                            audioPlayer.switchStream(stream)
                        } label: {
                            Text(streamShortLabel(stream))
                                .font(AppTheme.Typography.caption.weight(.medium))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, AppTheme.Spacing.sm)
                                .background(
                                    isSelected ? AppTheme.Colors.cardBackground : Color.clear,
                                    in: RoundedRectangle(cornerRadius: AppTheme.Radius.sm)
                                )
                        }
                        .tint(AppTheme.Colors.primaryText)
                    }
                }
                .padding(4)
                .background(
                    AppTheme.Colors.elevatedFill,
                    in: RoundedRectangle(cornerRadius: AppTheme.Radius.md)
                )
            }
        }
        .padding(AppTheme.Spacing.md)
        .orbitalCard()
    }

    private var transportControls: some View {
        HStack(spacing: AppTheme.Spacing.lg * 1.5) {
            Button {
                audioPlayer.playPrevious()
            } label: {
                Image(systemName: "backward.end.fill")
                    .frame(width: 44, height: 44)
                    .background(AppTheme.Colors.elevatedFill, in: Circle())
            }
            .tint(AppTheme.Colors.primaryText)
            .disabled(!audioPlayer.canGoPrevious)
            .opacity(audioPlayer.canGoPrevious ? 1.0 : 0.4)

            Button {
                audioPlayer.togglePlayPause()
            } label: {
                Group {
                    if audioPlayer.state.isLoading {
                        ProgressView()
                            .tint(colorScheme == .dark ? .black : .white)
                    } else {
                        Image(systemName: audioPlayer.state.isPlaying ? "pause.fill" : "play.fill")
                            .font(.title2)
                    }
                }
                .foregroundStyle(colorScheme == .dark ? .black : .white)
                .frame(width: 64, height: 64)
                .background(AppTheme.Colors.primaryText, in: Circle())
            }
            .accessibilityLabel(audioPlayer.state.isPlaying ? "Pause" : "Play")

            Button {
                audioPlayer.playNext()
            } label: {
                Image(systemName: "forward.end.fill")
                    .frame(width: 44, height: 44)
                    .background(AppTheme.Colors.elevatedFill, in: Circle())
            }
            .tint(AppTheme.Colors.primaryText)
            .disabled(!audioPlayer.canGoNext)
            .opacity(audioPlayer.canGoNext ? 1.0 : 0.4)
        }
    }

    private func utilityBar(for station: Station) -> some View {
        HStack {
            Button {
                audioPlayer.cycleSleepTimer()
            } label: {
                Label(audioPlayer.sleepTimer.label, systemImage: "moon.fill")
                    .foregroundStyle(
                        audioPlayer.sleepTimer == .off
                            ? AppTheme.Colors.secondaryText
                            : AppTheme.Colors.liveIndicator
                    )
            }
            .buttonStyle(.plain)

            Spacer()

            HStack(spacing: 4) {
                AirPlayButton()
                    .frame(width: 24, height: 24)
                Text("AirPlay")
            }

            Spacer()

            Button {
                dismiss()
                if let coord = station.coordinate {
                    onLocateOnGlobe?(coord)
                }
            } label: {
                Label("On Globe", systemImage: "globe")
            }
            .tint(AppTheme.Colors.secondaryText)
            .disabled(station.coordinate == nil)
            .opacity(station.coordinate == nil ? 0.4 : 1.0)
        }
        .font(AppTheme.Typography.caption)
        .foregroundStyle(AppTheme.Colors.secondaryText)
        .padding(.horizontal, AppTheme.Spacing.sm)
    }

    private var sheetBackground: LinearGradient {
        LinearGradient(
            colors: colorScheme == .dark
                ? [Color(white: 0.11), Color.black]
                : [Color.white, Color(uiColor: .systemGroupedBackground)],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    private func streamLabel(_ s: StationStream) -> String {
        let codec = (s.codec ?? "STREAM").uppercased()
        if let br = s.bitrate, br > 0 { return "\(codec) · \(br) kbps" }
        return codec
    }

    private func streamShortLabel(_ s: StationStream) -> String {
        let codec = (s.codec ?? "LIVE").uppercased()
        if let br = s.bitrate, br > 0 { return "\(codec) \(br)k" }
        return codec
    }
}

#Preview("Now Playing — Dark") {
    let player = AudioPlayerService()
    player.currentStation = .preview
    player.state = .playing

    return NowPlayingSheet()
        .environment(player)
        .environment(LibraryStore())
        .preferredColorScheme(.dark)
}

#Preview("Now Playing — Light") {
    let player = AudioPlayerService()
    player.currentStation = .preview
    player.state = .playing

    return NowPlayingSheet()
        .environment(player)
        .environment(LibraryStore())
        .preferredColorScheme(.light)
}
