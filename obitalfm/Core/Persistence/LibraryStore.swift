//
//  LibraryStore.swift
//  obitalfm
//

import Foundation
import Observation
import SwiftData

@MainActor
@Observable
final class LibraryStore {
    private(set) var favorites: [SavedStation] = []
    private(set) var recentlyTuned: [SavedStation] = []
    private(set) var favoriteIds: Set<Int> = []

    private var modelContext: ModelContext?

    func attach(context: ModelContext) {
        guard modelContext !== context else { return }
        modelContext = context
        reload()
    }

    func isFavorite(_ stationId: Int) -> Bool {
        favoriteIds.contains(stationId)
    }

    func toggleFavorite(_ station: Station) {
        guard let context = modelContext else { return }
        if let existing = fetchSavedStation(id: station.id, in: context) {
            existing.updateMetadata(from: station)
            existing.isFavorite.toggle()
            existing.favoritedAt = existing.isFavorite ? Date() : nil
            if !existing.isFavorite && existing.lastPlayedAt == nil {
                context.delete(existing)
            }
        } else {
            let record = SavedStation(
                station: station,
                isFavorite: true,
                favoritedAt: Date()
            )
            context.insert(record)
        }
        saveAndReload(context)
    }

    func removeFavorite(_ saved: SavedStation) {
        guard let context = modelContext else { return }
        saved.isFavorite = false
        saved.favoritedAt = nil
        if saved.lastPlayedAt == nil {
            context.delete(saved)
        }
        saveAndReload(context)
    }

    func recordPlayed(_ station: Station) {
        guard let context = modelContext else { return }
        if let existing = fetchSavedStation(id: station.id, in: context) {
            existing.updateMetadata(from: station)
            existing.lastPlayedAt = Date()
        } else {
            let record = SavedStation(
                station: station,
                isFavorite: false,
                lastPlayedAt: Date()
            )
            context.insert(record)
        }
        pruneHistoryIfNeeded(in: context)
        saveAndReload(context)
    }

    func removeFromRecent(_ saved: SavedStation) {
        guard let context = modelContext else { return }
        saved.lastPlayedAt = nil
        if !saved.isFavorite {
            context.delete(saved)
        }
        saveAndReload(context)
    }

    func clearRecentlyTuned() {
        guard let context = modelContext else { return }
        for item in recentlyTuned {
            item.lastPlayedAt = nil
            if !item.isFavorite {
                context.delete(item)
            }
        }
        saveAndReload(context)
    }

    // MARK: - Private

    private func reload() {
        guard let context = modelContext else { return }

        let favDescriptor = FetchDescriptor<SavedStation>(
            predicate: #Predicate { $0.isFavorite == true },
            sortBy: [SortDescriptor(\.favoritedAt, order: .reverse)]
        )
        let recentDescriptor = FetchDescriptor<SavedStation>(
            predicate: #Predicate { $0.lastPlayedAt != nil },
            sortBy: [SortDescriptor(\.lastPlayedAt, order: .reverse)]
        )

        favorites = (try? context.fetch(favDescriptor)) ?? []
        recentlyTuned = (try? context.fetch(recentDescriptor)) ?? []
        favoriteIds = Set(favorites.map(\.stationId))
    }

    private func fetchSavedStation(id: Int, in context: ModelContext) -> SavedStation? {
        let targetId = id
        var descriptor = FetchDescriptor<SavedStation>(
            predicate: #Predicate { $0.stationId == targetId }
        )
        descriptor.fetchLimit = 1
        return try? context.fetch(descriptor).first
    }

    private func pruneHistoryIfNeeded(in context: ModelContext) {
        let descriptor = FetchDescriptor<SavedStation>(
            predicate: #Predicate { $0.lastPlayedAt != nil },
            sortBy: [SortDescriptor(\.lastPlayedAt, order: .reverse)]
        )
        guard let all = try? context.fetch(descriptor), all.count > 50 else { return }
        for overflow in all.dropFirst(50) {
            overflow.lastPlayedAt = nil
            if !overflow.isFavorite {
                context.delete(overflow)
            }
        }
    }

    private func saveAndReload(_ context: ModelContext) {
        try? context.save()
        reload()
    }
}
