//
//  APIClient.swift
//  obitalfm
//
//  Created by sAw on 29/12/2026.
//

import Foundation

protocol APIClientProtocol: Sendable {
    func request<T: Decodable & Sendable>(_ endpoint: Endpoint) async throws
        -> T
}

final class APIClient: APIClientProtocol {
    static let shared = APIClient()

    let baseURL: String
    private let session: URLSession

    #if targetEnvironment(simulator)
        private static let defaultBaseURL = "http://localhost:8080/api/v1"
    #else
        private static let defaultBaseURL = "http://sAws-MacBook-Pro.local:8080/api/v1"
    #endif

    init(
        baseURL: String = defaultBaseURL,
        session: URLSession = .shared
    ) {
        self.baseURL = baseURL
        self.session = session
    }

    func request<T: Decodable & Sendable>(_ endpoint: Endpoint) async throws
        -> T
    {
        let url = try endpoint.url(baseURL: baseURL)

        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method.rawValue
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let data: Data
        let response: URLResponse

        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw APIError.network(error)
        }

        guard let http = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        guard (200...299).contains(http.statusCode) else {
            throw APIError.httpStatus(http.statusCode)
        }

        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw APIError.decodingFailed(error)
        }
    }

}
