//
//  RootTabView.swift
//  obitalfm
//
//  Created by sAw on 28/12/2026.
//

import SwiftUI

enum AppTab: Hashable {
    case discover
    case globe
    case library
    case search
}

struct RootTabView: View {
    @Bindable var router: AppRouterViewModel
    @State private var searchText: String = ""

    var body: some View {
        TabView(selection: $router.selectedTab) {
            Tab("Discover", systemImage: "safari", value: AppTab.discover) {
                NavigationStack {
                    placeholderView(
                        title: "Discover",
                        icon: "safari",
                        subtitle:
                            "Leaderboard, Genres & Nearby Signals (Step 6)"
                    )
                }
            }

            Tab("Globe", systemImage: "globe", value: AppTab.globe) {
                NavigationStack {
                    placeholderView(
                        title: "Globe",
                        icon: "globe",
                        subtitle: "3D MapKit Radio Globe + Live API (Step 5)"
                    )
                }
            }

            Tab("Library", systemImage: "heart", value: AppTab.library) {
                NavigationStack {
                    placeholderView(
                        title: "Library",
                        icon: "heart",
                        subtitle: "Saved Favorites & Recently Tuned (Step 9)"
                    )
                }
            }

            // Separated floating Search tab (native iOS Tab(role: .search))
            Tab("Search",systemImage: "magnifyingglass",value: AppTab.search,role: .prominent,) {
                NavigationStack {
                    placeholderView(
                        title: "Search",
                        icon: "magnifyingglass",
                        subtitle:
                            "Search 50,000+ stations by name, city, or genre (Step 8)"
                    )
                    .searchable(
                        text: $searchText,
                        prompt: "Stations, cities, countries"
                    )
                }
            }
        }
        .tabViewStyle(.sidebarAdaptable)
        
    }

    private func placeholderView(title: String, icon: String, subtitle: String)
        -> some View
    {
        ZStack {
            AppTheme.Colors.background
                .ignoresSafeArea()

            ContentUnavailableView {
                Label(title, systemImage: icon)
            } description: {
                Text(subtitle)
                    .font(AppTheme.Typography.subheadline)
            }
        }
        .navigationTitle(title)
    }
}

#Preview("Tabs — iPhone Dark") {
    RootTabView(router: AppRouterViewModel())
        .preferredColorScheme(.dark)
}

#Preview("Tabs — iPhone Light") {
    RootTabView(router: AppRouterViewModel())
        .preferredColorScheme(.light)
}

