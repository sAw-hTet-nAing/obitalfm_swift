//
//  OnBoardingView.swift
//  obitalfm
//
//  Created by sAw on 27/12/2026.
//

import SwiftUI

struct OnBoardingView: View {
    let locationManager: LocationManager
    let onComplete: () -> Void

    @Environment(\.horizontalSizeClass) private var sizeClass

    var body: some View {
        ZStack {
            AppTheme.Colors.background
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                // Hero Logo + Title
                VStack(spacing: AppTheme.Spacing.md) {
                    OrbitalLogoMark(size: AppTheme.Layout.onboardingLogoSize(for: sizeClass))

                    VStack(spacing: AppTheme.Spacing.sm) {
                        Text("Welcome to OrbitalFM")
                            .font(AppTheme.Typography.title)
                            .foregroundStyle(AppTheme.Colors.primaryText)
                            .multilineTextAlignment(.center)

                        Text("Explore 50,000+ live internet radio stations around the planet.")
                            .font(AppTheme.Typography.subheadline)
                            .foregroundStyle(AppTheme.Colors.secondaryText)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding(.bottom, AppTheme.Spacing.lg)

                // Native Feature Highlights Card
                VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                    featureRow(
                        icon: "globe",
                        title: "Orbit the 3D Globe",
                        subtitle: "Pan and zoom across cities to discover live signals anywhere."
                    )
                    Divider()
                    featureRow(
                        icon: "waveform",
                        title: "Adaptive Streams",
                        subtitle: "Switch bitrates smoothly with background & Lock Screen playback."
                    )
                    Divider()
                    featureRow(
                        icon: "location",
                        title: "Nearby Stations",
                        subtitle: "Optionally share your location to tune into local broadcasts."
                    )
                }
                .padding(AppTheme.Spacing.md)
                .orbitalCard()

                Spacer()

                // Action Buttons
                VStack(spacing: AppTheme.Spacing.sm) {
                    Button("Enable Location & Start") {
                        locationManager.requestPermission()
                        onComplete()
                    }
                    .buttonStyle(.orbitalPrimary)

                    Button("Continue Without Location") {
                        onComplete()
                    }
                    .font(AppTheme.Typography.subheadline.weight(.medium))
                    .foregroundStyle(AppTheme.Colors.secondaryText)
                    .padding(.vertical, AppTheme.Spacing.sm)
                }
                .padding(.bottom, AppTheme.Spacing.md)
            }
            .padding(.horizontal, AppTheme.Layout.horizontalPadding(for: sizeClass))
            .frame(maxWidth: AppTheme.Layout.maxReadableWidth)
        }
    }

    private func featureRow(icon: String, title: String, subtitle: String) -> some View {
        HStack(alignment: .top, spacing: AppTheme.Spacing.sm) {
            Image(systemName: icon)
                .font(AppTheme.Typography.body)
                .foregroundStyle(AppTheme.Colors.primaryText)
                .frame(width: AppTheme.Spacing.lg, height: AppTheme.Spacing.lg)

            VStack(alignment: .leading, spacing: AppTheme.Spacing.sm / 2) {
                Text(title)
                    .font(AppTheme.Typography.headline)
                    .foregroundStyle(AppTheme.Colors.primaryText)
                Text(subtitle)
                    .font(AppTheme.Typography.footnote)
                    .foregroundStyle(AppTheme.Colors.secondaryText)
            }
        }
    }
}

#Preview("Onboarding — Dark") {
    OnBoardingView(locationManager: LocationManager(), onComplete: {})
        .preferredColorScheme(.dark)
}

#Preview("Onboarding — Light") {
    OnBoardingView(locationManager: LocationManager(), onComplete: {})
        .preferredColorScheme(.light)
}
