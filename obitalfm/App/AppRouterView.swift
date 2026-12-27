//
//  AppRouterView.swift
//  obitalfm
//
//  Created by sAw on 28/12/2026.
//

import SwiftUI

struct AppRouterView: View {

    @State private var viewModel = AppRouterViewModel()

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
                    .transition(.opacity)

            }
        }

    }

}

#Preview("Full Flow — Dark") {
    AppRouterView()
        .preferredColorScheme(.dark)
}
