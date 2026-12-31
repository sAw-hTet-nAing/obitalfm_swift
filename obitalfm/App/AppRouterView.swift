//
//  AppRouterView.swift
//  obitalfm
//
//  Created by sAw on 28/12/2026.
//

import SwiftData
import SwiftUI

struct AppRouterView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel = AppRouterViewModel()
    @State private var audioPlayer = AudioPlayerService()
    @State private var libraryStore = LibraryStore()

    var body: some View {
        ZStack {
            switch viewModel.route {
            case .splash:
                SplashView {
                    withAnimation(.easeInOut(duration: 0.35)) {
                        viewModel.finishSplash()
                    }
                }
                .transition(.opacity)
            case .onboarding:
                OnBoardingView(locationManager: viewModel.locationManager) {
                    withAnimation(.easeInOut(duration: 0.35)) {
                        viewModel.completeOnBoarding(requestLocation: false)
                    }
                }
                .transition(.opacity)

            case .main:
                RootTabView(router: viewModel)
                    .environment(audioPlayer)
                    .environment(libraryStore)
                    .transition(.opacity)
            }
        }
        .onAppear {
            libraryStore.attach(context: modelContext)
            let store = libraryStore
            audioPlayer.onStationPlayed = { [weak store] station in
                store?.recordPlayed(station)
            }
        }
    }
}

#Preview("Full Flow — Dark") {
    AppRouterView()
        .modelContainer(for: SavedStation.self, inMemory: true)
        .preferredColorScheme(.dark)
}

#Preview("Full Flow — Light") {
    AppRouterView()
        .modelContainer(for: SavedStation.self, inMemory: true)
        .preferredColorScheme(.light)
}
