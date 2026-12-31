//
//  Endpoint.swift
//  obitalfm
//
//  Created by sAw on 29/12/2026.
//

import Foundation

struct Endpoint: Sendable {
    let path: String
    let method: HTTPMethod
    let queryItems: [URLQueryItem]
    let body: Data?

    init(
        path: String,
        method: HTTPMethod = .get,
        queryItems: [URLQueryItem] = [],
        body: Data? = nil
    ) {
        self.path = path
        self.method = method
        self.queryItems = queryItems
        self.body = body
    }

    func url(baseURL: String) throws -> URL {
        guard var components = URLComponents(string: baseURL + path) else {
            throw APIError.invalidURL
        }
        if !queryItems.isEmpty {
            components.queryItems = queryItems
        }
        guard let url = components.url else {
            throw APIError.invalidURL
        }
        return url
    }
}

extension Endpoint {
    static func globeCities(
        minLat: Double? = nil,
        maxLat: Double? = nil,
        minLon: Double? = nil,
        maxLon: Double? = nil,
        limit: Int = 250
    ) -> Endpoint {
        var items = [URLQueryItem(name: "limit", value: String(limit))]
        if let minLat, let maxLat {
            items.append(URLQueryItem(name: "minLat", value: String(minLat)))
            items.append(URLQueryItem(name: "maxLat", value: String(maxLat)))
        }
        if let minLon, let maxLon {
            items.append(URLQueryItem(name: "minLon", value: String(minLon)))
            items.append(URLQueryItem(name: "maxLon", value: String(maxLon)))
        }
        return Endpoint(path: "/cities/globe", method: .get, queryItems: items)
    }

    static func stationsByCity(
        cityExternalId: Int,
        page: Int = 1,
        size: Int = 20
    ) -> Endpoint {
        Endpoint(
            path: "/stations",
            queryItems: [
                URLQueryItem(
                    name: "cityExternalId",
                    value: String(cityExternalId)
                ),
                URLQueryItem(name: "orderBy", value: "globalPopularity"),
                URLQueryItem(name: "orderDir", value: "DESC"),
                URLQueryItem(name: "page", value: String(page)),
                URLQueryItem(name: "size", value: String(size)),
            ]
        )
    }

    static func nearbyStations(
        latitude: Double,
        longitude: Double,
        radiusKm: Double,
        page: Int = 1,
        size: Int = 20
    ) -> Endpoint {
        Endpoint(
            path: "/stations/nearby",
            queryItems: [
                URLQueryItem(name: "latitude", value: String(latitude)),
                URLQueryItem(name: "longitude", value: String(longitude)),
                URLQueryItem(name: "radiusKm", value: String(radiusKm)),
                URLQueryItem(name: "page", value: String(page)),
                URLQueryItem(name: "size", value: String(size)),
            ]
        )
    }

    static func stationStreams(stationId: Int) -> Endpoint {
        Endpoint(path: "/stations/\(stationId)/streams")
    }

    static func leaderboard(
        countryCode: String? = nil,
        page: Int = 1,
        size: Int = 20
    ) -> Endpoint {
        var items = [
            URLQueryItem(name: "page", value: String(page)),
            URLQueryItem(name: "size", value: String(size)),
        ]
        if let countryCode, !countryCode.isEmpty {
            items.append(URLQueryItem(name: "countryCode", value: countryCode))
        }
        return Endpoint(path: "/stations/leaderboard", queryItems: items)
    }

    static func genres(page: Int = 1, size: Int = 15) -> Endpoint {
        Endpoint(
            path: "/genres",
            queryItems: [
                URLQueryItem(name: "orderBy", value: "radioCount"),
                URLQueryItem(name: "orderDir", value: "DESC"),
                URLQueryItem(name: "page", value: String(page)),
                URLQueryItem(name: "size", value: String(size)),
            ]
        )
    }

    static func stationsByGenre(
        genre: String,
        page: Int = 1,
        size: Int = 20
    ) -> Endpoint {
        Endpoint(
            path: "/stations",
            queryItems: [
                URLQueryItem(name: "genre", value: genre),
                URLQueryItem(name: "orderBy", value: "globalPopularity"),
                URLQueryItem(name: "orderDir", value: "DESC"),
                URLQueryItem(name: "page", value: String(page)),
                URLQueryItem(name: "size", value: String(size)),
            ]
        )
    }

    static func countries(page: Int = 1, size: Int = 12) -> Endpoint {
        Endpoint(
            path: "/countries",
            queryItems: [
                URLQueryItem(name: "orderBy", value: "radioCount"),
                URLQueryItem(name: "orderDir", value: "DESC"),
                URLQueryItem(name: "page", value: String(page)),
                URLQueryItem(name: "size", value: String(size)),
            ]
        )
    }

    static func searchStations(
        search: String? = nil,
        countryCode: String? = nil,
        cityExternalId: Int? = nil,
        genre: String? = nil,
        orderBy: String = "globalPopularity",
        orderDir: String = "DESC",
        page: Int = 1,
        size: Int = 20
    ) -> Endpoint {
        var items = [
            URLQueryItem(name: "orderBy", value: orderBy),
            URLQueryItem(name: "orderDir", value: orderDir),
            URLQueryItem(name: "page", value: String(page)),
            URLQueryItem(name: "size", value: String(size)),
        ]
        if let search, !search.isEmpty {
            items.append(URLQueryItem(name: "search", value: search))
        }
        if let countryCode, !countryCode.isEmpty {
            items.append(URLQueryItem(name: "countryCode", value: countryCode))
        }
        if let cityExternalId {
            items.append(URLQueryItem(name: "cityExternalId", value: String(cityExternalId)))
        }
        if let genre, !genre.isEmpty {
            items.append(URLQueryItem(name: "genre", value: genre))
        }
        return Endpoint(path: "/stations", queryItems: items)
    }

    static func popularCities(limit: Int = 12) -> Endpoint {
        Endpoint(
            path: "/cities/popular",
            queryItems: [URLQueryItem(name: "limit", value: String(limit))]
        )
    }

    static func popularCountries(limit: Int = 10) -> Endpoint {
        Endpoint(
            path: "/countries/popular",
            queryItems: [URLQueryItem(name: "limit", value: String(limit))]
        )
    }
}

enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case delete = "DELETE"
}
