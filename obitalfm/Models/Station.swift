//
//  Station.swift
//  obitalfm
//
//  Created by sAw on 29/12/2026.
//

import CoreLocation
import Foundation

nonisolated struct Station: Codable, Identifiable, Hashable, Sendable {
    let id: Int
    let externalId: Int
    let name: String
    let slug: String?
    let isActive: Bool?
    let logoUrl: String?
    let dialBand: String?
    let dialValue: String?
    let cityExternalId: Int?
    let cityName: String?
    let countryName: String?
    let countryCode: String?
    let locationText: String?
    let latitude: Double?
    let longitude: Double?
    let genreText: String?
    let globalPopularity: Int?

    var coordinate: CLLocationCoordinate2D? {
        guard let latitude, let longitude else { return nil }
        return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    var displayLocation: String {
        [cityName, countryName]
            .compactMap { $0?.isEmpty == false ? $0 : nil }
            .joined(separator: ", ")
    }
}


#if DEBUG
extension Station {
    static let preview = Station(
        id: 1,
        externalId: 3922,
        name: "Radio La Red",
        slug: "La_Red",
        isActive: true,
        logoUrl: "https://static-media.streema.com/media/cache/ef/68/ef68a3cee17610beebb362b3fbb996d4.png",
        dialBand: "AM",
        dialValue: "910",
        cityExternalId: 82,
        cityName: "Buenos Aires",
        countryName: "Argentina",
        countryCode: "AR",
        locationText: "Buenos Aires, Argentina",
        latitude: -34.61315,
        longitude: -58.37723,
        genreText: "News · Sports · Talk",
        globalPopularity: 330540
    )
}
#endif
