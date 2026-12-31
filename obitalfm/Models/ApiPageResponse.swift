//
//  ApiPageResponse.swift
//  obitalfm
//
//  Created by sAw on 29/12/2026.
//

import Foundation

nonisolated struct ApiPageResponse<T: Decodable & Sendable>: Decodable, Sendable {
    let data: [T]
    let meta: Meta

    struct Meta: Decodable, Sendable {
        let page: Int
        let limit: Int
        let total: Int
        let totalPages: Int
    }
}
