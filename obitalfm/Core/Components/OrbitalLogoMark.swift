//
//  OrbitalLogoMark.swift
//  obitalfm
//
//  Created by sAw on 27/12/2026.
//

import SwiftUI

struct OrbitalLogoMark: View {
    var size: CGFloat = 110
    var isAnimating: Bool = true

    @State private var rotation: Double = 0

    var body: some View {
        ZStack {
            // Outer layer: 4 single non-overlapping arcs + satellite dot at 0° (rotated to -45° upper-right)
            ZStack {
                arc(from: 0.065, to: 0.210, lineWidth: size * 0.044, opacity: 0.50) // Right
                arc(from: 0.290, to: 0.460, lineWidth: size * 0.044, opacity: 0.42) // Bottom
                arc(from: 0.540, to: 0.710, lineWidth: size * 0.044, opacity: 0.50) // Left
                arc(from: 0.790, to: 0.935, lineWidth: size * 0.044, opacity: 0.58) // Top

                // Satellite dot sits cleanly in the gap between 0.935 and 0.065
                Circle()
                    .fill(AppTheme.Colors.primaryText)
                    .frame(width: size * 0.095, height: size * 0.095)
                    .offset(x: size * 0.50, y: 0)
            }
            .frame(width: size, height: size)
            .rotationEffect(.degrees(-45 + rotation))

            // Secondary (middle) layer: 4 symmetrical non-overlapping arcs
            ZStack {
                ForEach(0..<4, id: \.self) { index in
                    let base = CGFloat(index) * 0.25
                    arc(
                        from: base + 0.045,
                        to: base + 0.205,
                        lineWidth: size * 0.046,
                        opacity: 0.74
                    )
                }
            }
            .frame(width: size * 0.72, height: size * 0.72)
            .rotationEffect(.degrees(-45 - rotation * 0.6))

            // Core "O" ring
            Circle()
                .stroke(AppTheme.Colors.primaryText, lineWidth: size * 0.072)
                .frame(width: size * 0.38, height: size * 0.38)
        }
        .onAppear {
            guard isAnimating else { return }
            withAnimation(.linear(duration: 20).repeatForever(autoreverses: false)) {
                rotation = 360
            }
        }
    }

    private func arc(from start: CGFloat, to end: CGFloat, lineWidth: CGFloat, opacity: Double) -> some View {
        Circle()
            .trim(from: start, to: end)
            .stroke(
                AppTheme.Colors.primaryText.opacity(opacity),
                style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
            )
    }
}
#Preview("Dark") {
    OrbitalLogoMark()
        .padding(AppTheme.Spacing.lg)
        .background(AppTheme.Colors.background)
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    OrbitalLogoMark()
        .padding(AppTheme.Spacing.lg)
        .background(AppTheme.Colors.background)
        .preferredColorScheme(.light)
}
