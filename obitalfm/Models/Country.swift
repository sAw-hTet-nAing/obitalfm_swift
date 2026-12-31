//
//  Country.swift
//  obitalfm
//
//  Created by sAw on 30/12/2026.
//

import Foundation

nonisolated struct Country:Codable,Identifiable,Hashable,Sendable{
    let id:Int
    let externalId: Int?
    let name:String
    let code:String?
    let radioCount:Int?
}
