//
//  LibraryView.swift
//  obitalfm
//

import SwiftData
import SwiftUI

struct LibraryView: View {
    @Environment(AudioPlayerService.self) private var audioPlayer
    @Environment(LibraryStore.self) private var libraryStore
    @State private var selectedSection: LibrarySection = .favorites
    @State private var showClearAlert = false

    enum LibrarySection: String, CaseIterable, Identifiable {
        case favorites = "Favorites"
        case recent = "Recently Tuned"

        var id: String { rawValue }
    }

    var body: some View {
        Group {
            switch selectedSection {
            case .favorites:
                favoritesContent
            case .recent:
                recentContent
            }
        }
        .background(AppTheme.Colors.background)
        .navigationTitle("Library")
        .safeAreaInset(edge: .top) {
            Picker("Library Section", selection: $selectedSection) {
                ForEach(LibrarySection.allCases) { section in
                    Text(section.rawValue).tag(section)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, AppTheme.Spacing.md)
            .padding(.vertical, AppTheme.Spacing.sm)
            .background(.bar)
        }
        .toolbar {
            if selectedSection == .recent, !libraryStore.recentlyTuned.isEmpty {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Clear") {
                        showClearAlert = true
                    }
                    .foregroundStyle(AppTheme.Colors.secondaryText)
                }
            }
        }
        .alert("Clear Recently Tuned?", isPresented: $showClearAlert) {
            Button("Clear History", role: .destructive) {
                libraryStore.clearRecentlyTuned()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Your saved Favorites will remain untouched.")
        }
    }

    // MARK: - Favorites

    @ViewBuilder
    private var favoritesContent: some View {
        if libraryStore.favorites.isEmpty {
            ContentUnavailableView(
                "No Favorite Stations",
                systemImage: "heart",
                description: Text("Tap the heart in Now Playing to save stations here for quick access.")
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            let stations = libraryStore.favorites.map { $0.toStation() }
            List {
                ForEach(libraryStore.favorites) { saved in
                    let station = saved.toStation()
                    Button {
                        audioPlayer.play(station: station, queue: stations)
                    } label: {
                        StationRowView(station: station)
                    }
                    .tint(AppTheme.Colors.primaryText)
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            libraryStore.removeFavorite(saved)
                        } label: {
                            Label("Unfavorite", systemImage: "heart.slash")
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
        }
    }

    // MARK: - Recently Tuned

    @ViewBuilder
    private var recentContent: some View {
        if libraryStore.recentlyTuned.isEmpty {
            ContentUnavailableView(
                "No Recently Tuned Stations",
                systemImage: "clock",
                description: Text("Stations you listen to across Discover, Globe, and Search appear here automatically.")
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            let stations = libraryStore.recentlyTuned.map { $0.toStation() }
            List {
                ForEach(libraryStore.recentlyTuned) { saved in
                    let station = saved.toStation()
                    Button {
                        audioPlayer.play(station: station, queue: stations)
                    } label: {
                        StationRowView(station: station)
                    }
                    .tint(AppTheme.Colors.primaryText)
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            libraryStore.removeFromRecent(saved)
                        } label: {
                            Label("Remove", systemImage: "trash")
                        }
                    }
                    .swipeActions(edge: .leading) {
                        Button {
                            libraryStore.toggleFavorite(station)
                        } label: {
                            Label(
                                saved.isFavorite ? "Unfavorite" : "Favorite",
                                systemImage: saved.isFavorite ? "heart.slash" : "heart.fill"
                            )
                        }
                        .tint(AppTheme.Colors.liveIndicator)
                    }
                }
            }
            .listStyle(.insetGrouped)
        }
    }
}

#Preview("Library — Dark") {
    NavigationStack {
        LibraryView()
    }
    .environment(AudioPlayerService())
    .environment(LibraryStore())
    .modelContainer(for: SavedStation.self, inMemory: true)
    .preferredColorScheme(.dark)
}
