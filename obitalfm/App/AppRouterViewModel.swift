//
//  AppRouterViewModel.swift
//  obitalfm
//
//  Created by sAw on 28/12/2026.
//




import Foundation
import Observation

enum AppRoute: Equatable {
    case splash
    case onboarding
    case main
}

@MainActor
@Observable
final class AppRouterViewModel{
    private static let onboardingKey = "hasCompletedOnboarding"
    
    private(set) var route: AppRoute = .splash
        var selectedTab: AppTab = .discover
        let locationManager: LocationManager
    
    var hasCompletedOnBoarding:Bool{
        UserDefaults.standard.bool(forKey: Self.onboardingKey)
    }
    
    
    init(locationManager:LocationManager? = nil){
        self.locationManager = locationManager ?? LocationManager()
    }
    
    
    func finishSplash(){
        route = hasCompletedOnBoarding ? .main : .onboarding
    }
    
    func completeOnBoarding(requestLocation:Bool){
        if requestLocation{
            locationManager.requestPermission()
        }
        UserDefaults.standard.set(true, forKey: Self.onboardingKey)
        route = .main
    }
    
    
    
}
