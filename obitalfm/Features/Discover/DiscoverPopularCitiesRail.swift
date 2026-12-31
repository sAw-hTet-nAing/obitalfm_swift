//
//  DiscoverPopularCitiesRail.swift
//  obitalfm
//

import SwiftUI

struct DiscoverPopularCitiesRail: View {
    @Environment(\.horizontalSizeClass) private var sizeClass

    let cities: [CityBeacon]
    let onSelectCity: (CityBeacon) -> Void
    let onOpenGlobe: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
            HStack {
                Text("Popular Cities")
                    .font(AppTheme.Typography.title2)
                Spacer()
                Button(action: onOpenGlobe) {
                    HStack(spacing: 3) {
                        Text("Globe")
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
                LazyHStack(spacing: AppTheme.Spacing.sm) {
                    ForEach(cities) { city in
                        Button {
                            onSelectCity(city)
                        } label: {
                            HStack(spacing: AppTheme.Spacing.md) {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(city.name)
                                        .font(AppTheme.Typography.subheadline.weight(.semibold))
                                        .foregroundStyle(AppTheme.Colors.primaryText)
                                        .lineLimit(1)

                                    if !city.countryName.isEmpty {
                                        Text(city.countryName)
                                            .font(AppTheme.Typography.caption)
                                            .foregroundStyle(AppTheme.Colors.secondaryText)
                                            .lineLimit(1)
                                    }
                                }

                                Text("\(city.radioCount)")
                                    .font(AppTheme.Typography.mono)
                                    .foregroundStyle(AppTheme.Colors.secondaryText)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(AppTheme.Colors.elevatedFill, in: Capsule())
                            }
                            .padding(.horizontal, AppTheme.Spacing.md)
                            .padding(.vertical, 10)
                            .orbitalCard()
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, AppTheme.Layout.horizontalPadding(for: sizeClass))
            }
        }
    }
}
