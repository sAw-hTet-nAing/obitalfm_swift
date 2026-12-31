//
//  Genre.swift
//  obitalfm
//
//  Created by sAw on 30/12/2026.
//


import Foundation

nonisolated struct Genre: Codable, Identifiable, Hashable, Sendable {
    let id: Int
    let externalId: Int?
    let name: String
    let slug: String?
    let radioCount: Int?
}