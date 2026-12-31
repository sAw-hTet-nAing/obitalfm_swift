//
//  obitalfmApp.swift
//  obitalfm
//
//  Created by sAw on 27/12/2026.
//

import SwiftData
import SwiftUI

@main
struct OrbitalFMApp: App {
    var body: some Scene {
        WindowGroup {
            AppRouterView()
        }
        .modelContainer(for: SavedStation.self)
    }
}
