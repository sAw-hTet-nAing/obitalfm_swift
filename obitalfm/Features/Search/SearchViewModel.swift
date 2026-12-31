//
//  SearchViewModel.swift
//  obitalfm
//

import Foundation
import Observation

@MainActor
@Observable
final class SearchViewModel {
    var filter = SearchFilter()
    var stationsState = PagedState<Station>()
    var quickGenres: [Genre] = []

    private let repo: any RadioRepositoryProtocol
    private var searchTask: Task<Void, Never>?
    private var lastAppliedTriggerId: UUID?

    init(repo: (any RadioRepositoryProtocol)? = nil) {
        self.repo = repo ?? RadioRepository()
    }

    func loadInitialIfNeeded(routerFilter: SearchFilter, triggerId: UUID) async {
        if quickGenres.isEmpty {
            if let genresRes = try? await repo.fetchGenres(page: 1, size: 15) {
                quickGenres = genresRes.data
            }
        }

        if lastAppliedTriggerId != triggerId {
            lastAppliedTriggerId = triggerId
            filter = routerFilter
            await performSearch(debounced: false)
        } else if stationsState.phase == .idle {
            await performSearch(debounced: false)
        }
    }

    func applyExternalFilter(_ newFilter: SearchFilter, triggerId: UUID) {
        guard lastAppliedTriggerId != triggerId else { return }
        lastAppliedTriggerId = triggerId
        filter = newFilter
        triggerSearch(debounced: false)
    }

    func onQueryChanged() {
        triggerSearch(debounced: true)
    }

    func setSort(_ sort: StationSort) {
        guard filter.sort != sort else { return }
        filter.sort = sort
        triggerSearch(debounced: false)
    }

    func setGenre(_ genre: String?) {
        let next = (filter.genre == genre) ? nil : genre
        filter.genre = next
        triggerSearch(debounced: false)
    }

    func clearCity() {
        filter.cityExternalId = nil
        filter.cityName = nil
        triggerSearch(debounced: false)
    }

    func clearCountry() {
        filter.countryCode = nil
        filter.countryName = nil
        triggerSearch(debounced: false)
    }

    func resetAllFilters() {
        filter = SearchFilter(sort: .popularity)
        triggerSearch(debounced: false)
    }

    func loadMoreIfNeeded(currentItem station: Station) {
        guard
            stationsState.hasMorePages,
            !stationsState.isLoadingMore,
            !stationsState.isLoadingInitial,
            let lastId = stationsState.items.last?.id,
            lastId == station.id
        else { return }

        Task {
            await loadNextPage()
        }
    }

    func loadNextPage() async {
        guard stationsState.hasMorePages, !stationsState.isLoadingMore else { return }
        stationsState.phase = .loadingMore

        do {
            let response = try await fetchPage(page: stationsState.currentPage + 1)
            stationsState.applyNextPage(response)
        } catch is CancellationError {
            stationsState.phase = .loaded
        } catch {
            stationsState.phase = .loadMoreFailed(error.localizedDescription)
        }
    }

    // MARK: - Private

    private func triggerSearch(debounced: Bool) {
        searchTask?.cancel()
        searchTask = Task {
            await performSearch(debounced: debounced)
        }
    }

    private func performSearch(debounced: Bool) async {
        if debounced {
            do {
                try await Task.sleep(for: .milliseconds(300))
            } catch {
                return
            }
        }
        guard !Task.isCancelled else { return }

        stationsState = PagedState<Station>()
        stationsState.phase = .loading

        do {
            let response = try await fetchPage(page: 1)
            guard !Task.isCancelled else { return }
            stationsState.applyFirstPage(response)
        } catch is CancellationError {
            return
        } catch {
            stationsState.phase = .failed(error.localizedDescription)
        }
    }

    private func fetchPage(page: Int) async throws -> ApiPageResponse<Station> {
        let trimmed = filter.query.trimmingCharacters(in: .whitespacesAndNewlines)
        return try await repo.searchStations(
            search: trimmed.isEmpty ? nil : trimmed,
            countryCode: filter.countryCode,
            cityExternalId: filter.cityExternalId,
            genre: filter.genre,
            orderBy: filter.sort.orderBy,
            orderDir: filter.sort.orderDir,
            page: page,
            size: 20
        )
    }
}
