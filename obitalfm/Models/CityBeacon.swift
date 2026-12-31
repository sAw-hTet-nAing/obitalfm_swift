//
//  CityBeacon.swift
//  obitalfm
//
//  Created by sAw on 29/12/2026.
//


import Foundation
import CoreLocation

nonisolated struct CityBeacon:Codable,Identifiable,Hashable,Sendable{
    let cityExternalId:Int
    let name:String
    let countryName:String
    let latitude:Double
    let longitude:Double
    let radioCount:Int
    
    var id: Int{ cityExternalId}
    
    var coordinate:CLLocationCoordinate2D{
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}
