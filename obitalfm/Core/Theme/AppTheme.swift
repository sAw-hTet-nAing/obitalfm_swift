//
//  AppTheme.swift
//  obitalfm
//
//  Created by sAw on 27/12/2026.
//


import SwiftUI

enum AppTheme {
    // MARK: - 1. Semantic Colors (Obsidian Dark & iOS Light)
    enum Colors {
        static let background = Color(uiColor: .systemGroupedBackground)
        static let cardBackground = Color(uiColor: .secondarySystemGroupedBackground)
        static let elevatedFill = Color(uiColor: .tertiarySystemFill)

        static let primaryText = Color.primary
        static let secondaryText = Color.secondary
        static let liveIndicator = Color(red: 0.20, green: 0.83, blue: 0.60)

        static func cardBorder(for colorScheme: ColorScheme) -> Color {
            colorScheme == .dark
                ? Color.white.opacity(0.09)
                : Color.black.opacity(0.06)
        }
    }

    // MARK: - 2. Spacing Scale (Strictly sm / md / lg)
    enum Spacing {
        static let sm: CGFloat = 8
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
    }

    // MARK: - 3. Corner Radius Scale
    enum Radius {
        static let sm: CGFloat   = 10
        static let md: CGFloat   = 14
        static let card: CGFloat = 18
        static let pill: CGFloat = 999
    }

    // MARK: - 4. Typography (Native Dynamic Type — Largest to Smallest)
    enum Typography {
        static let largeTitle: Font  = .largeTitle.bold()
        static let title: Font       = .title.bold()
        static let title2: Font      = .title2.weight(.semibold)
        static let headline: Font    = .headline
        static let body: Font        = .body
        static let subheadline: Font = .subheadline
        static let footnote: Font    = .footnote
        static let caption: Font     = .caption
        static let mono: Font        = .caption.monospaced()
    }

    // MARK: - 5. Responsive Layout Tokens (iPhone vs iPad)
    enum Layout {
        static let maxReadableWidth: CGFloat = 520

        static func horizontalPadding(for sizeClass: UserInterfaceSizeClass?) -> CGFloat {
            sizeClass == .regular ? Spacing.lg : Spacing.md
        }

        static func splashLogoSize(for sizeClass: UserInterfaceSizeClass?) -> CGFloat {
            sizeClass == .regular ? 140 : 112
        }

        static func onboardingLogoSize(for sizeClass: UserInterfaceSizeClass?) -> CGFloat {
            sizeClass == .regular ? 100 : 50
        }
    }
}

// MARK: - Reusable Native Card Modifier
struct OrbitalCardModifier: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        content
            .background(AppTheme.Colors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.card, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.Radius.card, style: .continuous)
                    .stroke(AppTheme.Colors.cardBorder(for: colorScheme), lineWidth: 0.5)
            )
    }
}

// MARK: - Reusable Primary Button Style
struct OrbitalPrimaryButtonStyle: ButtonStyle {
    @Environment(\.colorScheme) private var colorScheme

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppTheme.Typography.headline)
            .foregroundStyle(colorScheme == .dark ? Color.black : Color.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, AppTheme.Spacing.md)
            .background(AppTheme.Colors.primaryText)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
            .opacity(configuration.isPressed ? 0.82 : 1.0)
            .scaleEffect(configuration.isPressed ? 0.985 : 1.0)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

extension View {
    func orbitalCard() -> some View {
        modifier(OrbitalCardModifier())
    }
}

extension ButtonStyle where Self == OrbitalPrimaryButtonStyle {
    static var orbitalPrimary: OrbitalPrimaryButtonStyle { OrbitalPrimaryButtonStyle() }
}
