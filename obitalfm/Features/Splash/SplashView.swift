//
//  SplashView.swift
//  obitalfm
//
//  Created by sAw on 27/12/2026.
//


import SwiftUI

struct SplashView: View {
    let onFinished: () -> Void

    @Environment(\.horizontalSizeClass) private var sizeClass
    @State private var isRevealed = false

    var body: some View {
        ZStack {
            AppTheme.Colors.background
                .ignoresSafeArea()

            VStack(spacing: AppTheme.Spacing.lg) {
                OrbitalLogoMark(size: AppTheme.Layout.splashLogoSize(for: sizeClass))
                    .scaleEffect(isRevealed ? 1.0 : 0.82)
                    .opacity(isRevealed ? 1.0 : 0.0)

                VStack(spacing: AppTheme.Spacing.sm) {
                    Text("OrbitalFM")
                        .font(AppTheme.Typography.largeTitle)
                        .foregroundStyle(AppTheme.Colors.primaryText)

                    Text("Global Radio in Orbit")
                        .font(AppTheme.Typography.subheadline)
                        .foregroundStyle(AppTheme.Colors.secondaryText)
                }
                .opacity(isRevealed ? 1.0 : 0.0)
                .offset(y: isRevealed ? 0 : AppTheme.Spacing.sm)
            }
            .padding(AppTheme.Layout.horizontalPadding(for: sizeClass))
        }
        .task {
            withAnimation(.spring(response: 0.65, dampingFraction: 0.82)) {
                isRevealed = true
            }
            try? await Task.sleep(for: .seconds(1.5))
            onFinished()
        }
    }
}

#Preview("Splash — Dark") {
    SplashView(onFinished: {})
        .preferredColorScheme(.dark)
}

#Preview("Splash — Light") {
    SplashView(onFinished: {})
        .preferredColorScheme(.light)
}
