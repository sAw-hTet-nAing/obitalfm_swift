//
//  APIError.swift
//  obitalfm
//
//  Created by sAw on 29/12/2026.
//

import Foundation

enum APIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case httpStatus(Int)
    case decodingFailed(Error)
    case network(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            "Could not build a valid server URL."
        case .invalidResponse:
            "Received an unexpected response from the server."
        case .httpStatus(let code):
            "Server returned HTTP \(code)."
        case .decodingFailed(let error):
            "Failed to decode response: \(error.localizedDescription)"
        case .network(let error):
            "Network error: \(error.localizedDescription)"
        }
    }
}
