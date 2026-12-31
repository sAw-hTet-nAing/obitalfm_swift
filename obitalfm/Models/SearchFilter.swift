//
//  SearchFilter.swift
//  obitalfm
//

import Foundation

enum StationSort: String, CaseIterable, Identifiable, Equatable, Sendable {
    case popularity
    case name

    var id: String { rawValue }

    var label: String {
        switch self {
        case .popularity: "Popular"
        case .name: "A–Z"
        }
    }

    var orderBy: String {
        switch self {
        case .popularity: "globalPopularity"
        case .name: "name"
        }
    }

    var orderDir: String {
        switch self {
        case .popularity: "DESC"
        case .name: "ASC"
        }
    }
}

struct SearchFilter: Equatable, Sendable {
    var query: String = ""
    var sort: StationSort = .popularity
    var genre: String? = nil
    var cityExternalId: Int? = nil
    var cityName: String? = nil
    var countryCode: String? = nil
    var countryName: String? = nil

    var hasActiveContextFilters: Bool {
        genre != nil || cityExternalId != nil || countryCode != nil
    }

    var isEmpty: Bool {
        query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !hasActiveContextFilters
    }
}
