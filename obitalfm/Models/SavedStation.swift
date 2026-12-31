//
//  SavedStation.swift
//  obitalfm
//

import Foundation
import SwiftData

@Model
final class SavedStation {
    @Attribute(.unique) var stationId: Int
    var externalId: Int
    var name: String
    var slug: String?
    var logoUrl: String?
    var dialBand: String?
    var dialValue: String?
    var cityExternalId: Int?
    var cityName: String?
    var countryName: String?
    var countryCode: String?
    var locationText: String?
    var latitude: Double?
    var longitude: Double?
    var genreText: String?
    var globalPopularity: Int?

    var isFavorite: Bool
    var favoritedAt: Date?
    var lastPlayedAt: Date?

    init(
        station: Station,
        isFavorite: Bool = false,
        favoritedAt: Date? = nil,
        lastPlayedAt: Date? = nil
    ) {
        self.stationId = station.id
        self.externalId = station.externalId
        self.name = station.name
        self.slug = station.slug
        self.logoUrl = station.logoUrl
        self.dialBand = station.dialBand
        self.dialValue = station.dialValue
        self.cityExternalId = station.cityExternalId
        self.cityName = station.cityName
        self.countryName = station.countryName
        self.countryCode = station.countryCode
        self.locationText = station.locationText
        self.latitude = station.latitude
        self.longitude = station.longitude
        self.genreText = station.genreText
        self.globalPopularity = station.globalPopularity
        self.isFavorite = isFavorite
        self.favoritedAt = favoritedAt
        self.lastPlayedAt = lastPlayedAt
    }

    func updateMetadata(from station: Station) {
        self.externalId = station.externalId
        self.name = station.name
        self.slug = station.slug
        self.logoUrl = station.logoUrl
        self.dialBand = station.dialBand
        self.dialValue = station.dialValue
        self.cityExternalId = station.cityExternalId
        self.cityName = station.cityName
        self.countryName = station.countryName
        self.countryCode = station.countryCode
        self.locationText = station.locationText
        self.latitude = station.latitude
        self.longitude = station.longitude
        self.genreText = station.genreText
        self.globalPopularity = station.globalPopularity
    }

    func toStation() -> Station {
        Station(
            id: stationId,
            externalId: externalId,
            name: name,
            slug: slug,
            isActive: true,
            logoUrl: logoUrl,
            dialBand: dialBand,
            dialValue: dialValue,
            cityExternalId: cityExternalId,
            cityName: cityName,
            countryName: countryName,
            countryCode: countryCode,
            locationText: locationText,
            latitude: latitude,
            longitude: longitude,
            genreText: genreText,
            globalPopularity: globalPopularity
        )
    }
}
