//
//  AppRouterViewModel.swift
//  obitalfm
//
//  Created by sAw on 28/12/2026.
//

import CoreLocation
import Foundation
import Observation

enum AppRoute: Equatable {
    case splash
    case onboarding
    case main
}

struct GlobeFocusRequest: Equatable {
    let id = UUID()
    let coordinate: CLLocationCoordinate2D

    static func == (lhs: GlobeFocusRequest, rhs: GlobeFocusRequest) -> Bool {
        lhs.id == rhs.id
    }
}

@MainActor
@Observable
final class AppRouterViewModel {
    private static let onboardingKey = "hasCompletedOnboarding"

    private(set) var route: AppRoute = .splash
    var selectedTab: AppTab = .discover
    var searchFilter = SearchFilter()
    var searchTriggerId = UUID()
    var globeFocusRequest: GlobeFocusRequest?

    let locationManager: LocationManager

    var hasCompletedOnBoarding: Bool {
        UserDefaults.standard.bool(forKey: Self.onboardingKey)
    }

    init(locationManager: LocationManager? = nil) {
        self.locationManager = locationManager ?? LocationManager()
    }

    func finishSplash() {
        route = hasCompletedOnBoarding ? .main : .onboarding
    }

    func completeOnBoarding(requestLocation: Bool) {
        if requestLocation {
            locationManager.requestPermission()
        }
        UserDefaults.standard.set(true, forKey: Self.onboardingKey)
        route = .main
    }

    func openSearch(with filter: SearchFilter) {
        searchFilter = filter
        searchTriggerId = UUID()
        selectedTab = .search
    }

    func focusGlobe(at coordinate: CLLocationCoordinate2D) {
        globeFocusRequest = GlobeFocusRequest(coordinate: coordinate)
        selectedTab = .globe
    }
}
