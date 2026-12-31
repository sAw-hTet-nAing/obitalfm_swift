//
//  RootTabView.swift
//  obitalfm
//
//  Created by sAw on 28/12/2026.
//

import SwiftData
import SwiftUI

enum AppTab: Hashable {
    case discover
    case globe
    case library
    case search
}

struct RootTabView: View {
    @Environment(AudioPlayerService.self) private var audioPlayer
    @Bindable var router: AppRouterViewModel
    @State private var showNowPlaying = false

    var body: some View {
        TabView(selection: $router.selectedTab) {
            Tab("Discover", systemImage: "safari", value: AppTab.discover) {
                NavigationStack {
                    DiscoverView(router: router)
                }
            }

            Tab("Globe", systemImage: "globe", value: AppTab.globe) {
                NavigationStack {
                    GlobeView(router: router)
                }
            }

            Tab("Library", systemImage: "heart", value: AppTab.library) {
                NavigationStack {
                    LibraryView()
                }
            }

            // Separated floating Search tab (native iOS Tab(role: .search))
            Tab(value: AppTab.search, role: .search) {
                NavigationStack {
                    SearchView(router: router)
                }
            }
        }
        .tabViewStyle(.sidebarAdaptable)
        .modifier(
            MiniPlayerAccessoryModifier(
                isEnabled: audioPlayer.currentStation != nil,
                onTap: { showNowPlaying = true }
            )
        )
        .sheet(isPresented: $showNowPlaying) {
            NowPlayingSheet { coordinate in
                router.focusGlobe(at: coordinate)
            }
            .presentationDragIndicator(.visible)
        }
    }
}

private struct MiniPlayerAccessoryModifier: ViewModifier {
    let isEnabled: Bool
    let onTap: () -> Void

    func body(content: Content) -> some View {
        if #available(iOS 26.1, *) {
            content.tabViewBottomAccessory(isEnabled: isEnabled) {
                MiniPlayerView(onTap: onTap)
            }
        } else {
            content.tabViewBottomAccessory {
                if isEnabled {
                    MiniPlayerView(onTap: onTap)
                }
            }
        }
    }
}

#Preview("Tabs — iPhone Dark") {
    let player = AudioPlayerService()
    player.currentStation = .preview
    player.state = .playing
    return RootTabView(router: AppRouterViewModel())
        .preferredColorScheme(.dark)
        .environment(player)
        .environment(LibraryStore())
        .modelContainer(for: SavedStation.self, inMemory: true)
}

#Preview("Tabs — iPhone Light") {
    let player = AudioPlayerService()
    player.currentStation = .preview
    player.state = .playing
    return RootTabView(router: AppRouterViewModel())
        .preferredColorScheme(.light)
        .environment(player)
        .environment(LibraryStore())
        .modelContainer(for: SavedStation.self, inMemory: true)
}
