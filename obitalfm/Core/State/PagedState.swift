//
//  PageState.swift
//  obitalfm
//
//  Created by sAw on 30/12/2026.
//

import Foundation

struct PagedState<T: Decodable & Sendable>: Sendable {
    enum Phase: Equatable, Sendable {
        case idle
        case loading
        case loaded
        case failed(String)
        case loadingMore
        case loadMoreFailed(String)
    }

    var items: [T] = []
    var currentPage: Int = 0
    var totalPages: Int = 1
    var phase: Phase = .idle

    var hasMorePages: Bool { currentPage < totalPages }
    var isLoadingInitial: Bool { phase == .loading }
    var isLoadingMore: Bool { phase == .loadingMore }

    mutating func applyFirstPage(_ response: ApiPageResponse<T>) {
        items = response.data
        currentPage = response.meta.page
        totalPages = response.meta.totalPages
        phase = .loaded
    }

    mutating func applyNextPage(_ response: ApiPageResponse<T>) {
        items.append(contentsOf: response.data)
        currentPage = response.meta.page
        totalPages = response.meta.totalPages
        phase = .loaded
    }
}
