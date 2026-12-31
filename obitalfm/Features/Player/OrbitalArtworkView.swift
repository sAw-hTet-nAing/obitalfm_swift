//
//  OrbitalArtworkView.swift
//  obitalfm
//
//  Created by sAw on 30/12/2026.
//

import SwiftUI

struct OrbitalArtworkView: View {
    let logoUrl: String?
    let state: AudioPlayerService.PlaybackState

    private var isPaused: Bool {
        !state.isPlaying && !state.isLoading
    }
    var size: CGFloat = 200
    var body: some View {

        let outer = size * 0.93
        let middle = size * 0.70
        let logo = size * 0.41
        VStack(spacing: AppTheme.Spacing.md) {
            TimelineView(.animation(paused: isPaused)) { timeline in
                let t = timeline.date.timeIntervalSinceReferenceDate
                let speed: Double = state.isLoading ? 6.0 : 1.0
                let outerAngle = (t * (360.0 / 16.0) * speed)
                    .truncatingRemainder(dividingBy: 360)
                let innerAngle = -(t * (360.0 / 26.0) * speed)
                    .truncatingRemainder(dividingBy: 360)
                let pulse1 = (t / 2.6).truncatingRemainder(dividingBy: 1.0)
                let pulse2 = ((t + 1.3) / 2.6).truncatingRemainder(
                    dividingBy: 1.0
                )
                ZStack {
                    // Soft emerald signal pulse waves when LIVE
                    if state.isPlaying {
                        pulseRing(progress: pulse1)
                        pulseRing(progress: pulse2)
                    }
                    // Outer track + rotating arc & luminous satellite dot
                    Circle()
                        .stroke(
                            AppTheme.Colors.primaryText.opacity(0.14),
                            lineWidth: 1.25
                        )
                        .frame(width: outer, height: outer)
                    ZStack {
                        Circle()
                            .trim(from: 0.05, to: 0.35)
                            .stroke(
                                AppTheme.Colors.primaryText.opacity(0.45),
                                style: StrokeStyle(
                                    lineWidth: 2.5,
                                    lineCap: .round
                                )
                            )
                        Circle()
                            .trim(from: 0.55, to: 0.80)
                            .stroke(
                                AppTheme.Colors.primaryText.opacity(0.18),
                                style: StrokeStyle(
                                    lineWidth: 2,
                                    lineCap: .round
                                )
                            )
                        Circle()
                            .fill(AppTheme.Colors.primaryText)
                            .frame(width: 9, height: 9)
                            .offset(y: -outer / 2)
                    }
                    .frame(width: outer, height: outer)
                    .rotationEffect(.degrees(outerAngle))
                    // Middle dashed track + counter-rotating arcs & emerald dot
                    Circle()
                        .stroke(
                            AppTheme.Colors.primaryText.opacity(0.14),
                            style: StrokeStyle(lineWidth: 1, dash: [3, 6])
                        )
                        .frame(width: middle, height: middle)
                    ZStack {
                        Circle()
                            .trim(from: 0.0, to: 0.25)
                            .stroke(
                                AppTheme.Colors.primaryText.opacity(0.42),
                                style: StrokeStyle(
                                    lineWidth: 2.2,
                                    lineCap: .round
                                )
                            )
                        Circle()
                            .trim(from: 0.5, to: 0.75)
                            .stroke(
                                AppTheme.Colors.primaryText.opacity(0.42),
                                style: StrokeStyle(
                                    lineWidth: 2.2,
                                    lineCap: .round
                                )
                            )
                        Circle()
                            .fill(AppTheme.Colors.liveIndicator)
                            .frame(width: 6, height: 6)
                            .offset(x: -middle / 2)
                    }
                    .frame(width: middle, height: middle)
                    .rotationEffect(.degrees(innerAngle))
                    // Dead-center station artwork
                    CachedNetworkImageView(urlString: logoUrl, size: logo)
                        .clipShape(Circle())
                        .overlay(
                            Circle()
                                .stroke(AppTheme.Colors.primaryText.opacity(0.85), lineWidth: 2.5)
                        )
                }
                .frame(width: outer, height: outer)
            }
            statusPill
        }
    }
    private func pulseRing(progress: Double) -> some View {
        let scale = 0.92 + (progress * 0.55)
        let opacity = max(0, (1.0 - progress) * 0.55)
        return Circle()
            .stroke(AppTheme.Colors.liveIndicator, lineWidth: 1.5)
            .frame(width: size * 0.51, height: size * 0.51)
            .scaleEffect(scale)
            .opacity(opacity)
    }
    private var statusPill: some View {
        let (label, color): (String, Color) =
            switch state {
            case .loading:
                ("TUNING…", .orange)
            case .playing:
                ("LIVE", AppTheme.Colors.liveIndicator)
            case .failed:
                ("OFFLINE", .red)
            case .paused, .idle:
                ("PAUSED", AppTheme.Colors.secondaryText)
            }
        return HStack(spacing: 6) {
            Circle()
                .fill(color)
                .frame(width: 6, height: 6)
            Text(label)
                .font(AppTheme.Typography.caption.bold())
                .tracking(1.0)
                .foregroundStyle(color)
        }
        .padding(.horizontal, AppTheme.Spacing.md)
        .padding(.vertical, 6)
        .background(AppTheme.Colors.elevatedFill, in: Capsule())
    }
}
#Preview("LIVE — Dark") {
    OrbitalArtworkView(logoUrl: Station.preview.logoUrl, state: .playing)
        .padding()
        .preferredColorScheme(.dark)
}
#Preview("TUNING — Light") {
    OrbitalArtworkView(logoUrl: Station.preview.logoUrl, state: .loading)
        .padding()
        .preferredColorScheme(.light)
}
