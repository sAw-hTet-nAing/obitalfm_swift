//
//  StationStream.swift
//  obitalfm
//
//  Created by sAw on 30/12/2026.
//

import Foundation

nonisolated struct StationStream: Codable, Identifiable, Hashable, Sendable {
    let id: Int
    let stationId: Int
    let externalStreamId: Int?
    let streamUrl: String
    let isHttps: Bool?
    let protocolName: String?
    let codec: String?
    let bitrate: Int?
    let contentType: String?
    let works: Bool?

    enum CodingKeys: String, CodingKey {
        case id, stationId, externalStreamId, streamUrl, isHttps
        case protocolName = "protocol"
        case codec, bitrate, contentType, works
    }

    var url: URL? { URL(string: streamUrl) }
}
