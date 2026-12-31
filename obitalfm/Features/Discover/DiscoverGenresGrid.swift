//
//  DiscoverGenresGrid.swift
//  obitalfm
//

import SwiftUI

struct DiscoverGenresGrid: View {
    @Environment(\.horizontalSizeClass) private var sizeClass

    let genres: [Genre]
    let onSelect: (Genre) -> Void

    private let rows = [
        GridItem(.fixed(60), spacing: AppTheme.Spacing.sm),
        GridItem(.fixed(60), spacing: AppTheme.Spacing.sm),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
            HStack {
                Text("Browse Genres")
                    .font(AppTheme.Typography.title2)
                Spacer()
                Text("\(genres.count) genres")
                    .font(AppTheme.Typography.caption)
                    .foregroundStyle(AppTheme.Colors.secondaryText)
            }
            .padding(.horizontal, AppTheme.Layout.horizontalPadding(for: sizeClass))

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHGrid(rows: rows, spacing: AppTheme.Spacing.sm) {
                    ForEach(genres) { genre in
                        Button {
                            onSelect(genre)
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(genre.name)
                                        .font(AppTheme.Typography.subheadline.weight(.semibold))
                                        .foregroundStyle(AppTheme.Colors.primaryText)
                                        .lineLimit(1)

                                    if let count = genre.radioCount {
                                        Text(formatCount(count))
                                            .font(AppTheme.Typography.mono)
                                            .foregroundStyle(AppTheme.Colors.secondaryText)
                                    }
                                }

                                Spacer(minLength: 8)

                                Image(systemName: "chevron.right")
                                    .font(.caption2.weight(.semibold))
                                    .foregroundStyle(AppTheme.Colors.secondaryText)
                            }
                            .padding(.horizontal, AppTheme.Spacing.md)
                            .frame(width: sizeClass == .regular ? 176 : 154, height: 60)
                            .orbitalCard()
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, AppTheme.Layout.horizontalPadding(for: sizeClass))
            }
        }
    }

    private func formatCount(_ count: Int) -> String {
        if count >= 1_000 {
            return String(format: "%.1fk", Double(count) / 1_000.0)
        }
        return "\(count)"
    }
}
