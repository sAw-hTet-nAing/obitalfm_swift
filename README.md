# OrbitalFM — iOS & iPadOS

> **A native SwiftUI internet radio app featuring a 3D MapKit radio globe, Apple Music–inspired editorial discovery, Liquid Glass mini-player, and offline-ready SwiftData library.**

![Platform](https://img.shields.io/badge/Platform-iOS%20%7C%20iPadOS-000000?logo=apple&logoColor=white)
![Swift](https://img.shields.io/badge/Swift-6%20Concurrency-F05138?logo=swift&logoColor=white)
![SwiftUI](https://img.shields.io/badge/UI-SwiftUI%20%2B%20MapKit-0A84FF?logo=swift&logoColor=white)
![SwiftData](https://img.shields.io/badge/Persistence-SwiftData-34D399)
![Audio](https://img.shields.io/badge/Audio-AVFoundation%20%2B%20MediaPlayer-1C1C1E)

OrbitalFM connects to the **OrbitalFM Spring Boot Backend** (`/api/v1`) to stream live radio stations from around the world with a clean monochrome **Obsidian Dark** & **iOS Light** aesthetic, single emerald live-signal accents, and adaptive layouts for both **iPhone** and **iPad**.

---

## Highlights & Features

- **Native Launch Screen & Animated Splash:** Semantic Light/Dark vector Launch Screen seamlessly handing off into the animated concentric `OrbitalLogoMark` splash and Location onboarding flow.
- **Apple Music–Inspired Discover Tab:**
  - **Top 5 in Your Country** editorial hero carousel (auto-detected via `Locale.current` with Worldwide fallback).
  - **Popular Right Now (#6–#15)** horizontal cover-art shelf with **See All** into Search sorted by popularity.
  - **Browse Genres** 2-row horizontal scrolling grid launching filtered Search.
  - **Stations Near You** 3-row horizontal swipeable shelf powered by `CoreLocation`.
  - **Popular Cities** ranked by station popularity.
  - **Top 10 Popular Countries** — **#1 Country** showcased in a horizontal staggered bento grid, **#2–#10** in horizontal cover-art shelves.
- **2-Tier 3D MapKit Radio Globe:**
  - **Tier 1 (Global Altitude):** Glowing emerald city beacons sized by station count (`GET /api/v1/cities/globe`) opening an Apple Maps–style half-sheet of stations.
  - **Tier 2 (Regional Zoom `< 1,200 km`):** Automatically switches to nearby playable stations (`GET /api/v1/stations/nearby`) with debounced, cancellable camera queries and a **Locate Me** button.
- **Live Audio Engine & Orbital Now Playing UI:**
  - `AVPlayer` streaming with smart stream prioritization (working → HTTPS → highest bitrate), live stream switching, playback queue (**Previous / Next**), and **Sleep Timer** (`Off / 15m / 30m / 60m`).
  - Background audio playback, **Lock Screen / Control Center / Dynamic Island** integration (`MPNowPlayingInfoCenter` & `MPRemoteCommandCenter`), and native **AirPlay** routing (`AVRoutePickerView`).
  - Native Liquid Glass `.tabViewBottomAccessory` **Mini-Player** expanding into a responsive **Now Playing Sheet** featuring a `TimelineView`-driven dead-center **Orbital Artwork** animation (`LIVE` pulse waves, `TUNING…` fast sweep, smooth `PAUSED` freeze).
  - **On Globe** jump directly from Now Playing to the station's exact coordinates on the 3D Globe.
- **Dedicated Search Tab (`Tab(role: .search)`):**
  - Native `.searchable` with 300ms debounce, **Popular / A–Z** sort toggle, removable context filter chips (`Genre`, `City`, `Country`), quick genre pills, and infinite scroll pagination (`PagedState<T>`).
- **Offline-Ready Library Tab (`SwiftData`):**
  - Persists **Favorites** and **Recently Tuned** history locally via `SavedStation` (`@Model`) and `LibraryStore`, with swipe actions and instant queue playback.
- **120fps Image Caching:** Centralized `CachedNetworkImageView` backed by **Kingfisher** with memory + disk caching and retina downsampling.

---

## Architecture

OrbitalFM follows **MVVM + Repository + Protocol-Oriented DI** built with Swift's modern **`@Observable`** macro and **Swift 6 strict concurrency**:

```text
SwiftUI View  ──▶  @MainActor @Observable ViewModel  ──▶  RadioRepositoryProtocol  ──▶  Generic APIClient (URLSession)
                         │                                                                      │
                         ▼                                                                      ▼
              LoadState<T> / PagedState<T>                                            OrbitalFM Backend (/api/v1)
```

### Folder Structure

```text
obitalfm/
├── obitalfmApp.swift                # @main OrbitalFMApp + SwiftData .modelContainer
├── App/
│   ├── AppRouterViewModel.swift     # Root route, tab selection, cross-tab Search & Globe routing
│   ├── AppRouterView.swift          # Splash -> Onboarding -> Main + @Environment injection
│   └── RootTabView.swift            # TabView (.sidebarAdaptable), Tab(role: .search), Mini-Player
├── Core/
│   ├── Audio/                       # AudioPlayerService (AVPlayer, Lock Screen, Sleep Timer, Queue)
│   ├── Components/                  # CachedNetworkImageView, StationRowView, OrbitalLogoMark, AirPlayButton, LocationManager
│   ├── Netwrok/                     # Generic APIClient, Endpoint factories, APIError
│   ├── Persistence/                 # LibraryStore (SwiftData Favorites & Recently Tuned)
│   ├── State/                       # Generic LoadState<T> & PagedState<T>
│   └── Theme/                       # AppTheme (Obsidian Dark & iOS Light tokens, Dynamic Type, responsive helpers)
├── Models/                          # nonisolated Sendable Codable DTOs + SavedStation (@Model) + SearchFilter
├── Repositories/                    # RadioRepositoryProtocol & RadioRepository
└── Features/
    ├── Splash/                      # Animated SplashView
    ├── OnBoarding/                  # Location onboarding flow
    ├── Discover/                    # Apple Music–inspired monochrome Discover + modular sections
    ├── Globe/                       # 3D MapKit GlobeView, GlobeViewModel, CityStationsSheet
    ├── Player/                      # MiniPlayerView, NowPlayingSheet, OrbitalArtworkView
    ├── Search/                      # SearchView, SearchViewModel
    └── Library/                     # SwiftData LibraryView (Favorites & Recently Tuned)
```

---

## Getting Started

### Prerequisites
- **Xcode** with iOS SDK & Swift 6 support
- **OrbitalFM Spring Boot Backend** running locally on port `8080`

### 1. Open in Xcode
```bash
open obitalfm.xcodeproj
```
Xcode automatically resolves the **Kingfisher** Swift Package dependency.

### 2. Configure the Backend URL
In `Core/Netwrok/APIClient.swift`, set `defaultBaseURL` for physical device testing:
```swift
#if targetEnvironment(simulator)
    private static let defaultBaseURL = "http://localhost:8080/api/v1"
#else
    private static let defaultBaseURL = "http://<your-mac-name>.local:8080/api/v1"
#endif
```
*(Run `scutil --get LocalHostName` in Terminal to find your Mac's `.local` hostname, or replace with your production HTTPS API URL.)*

### 3. Run on Simulator or iPhone
- Select an iPhone or iPad Simulator (or a physical device on the same Wi-Fi network) and press **`Cmd + R`**.
- **Note for physical device debugging with 3D MapKit:** If Xcode's debug Metal validator pauses inside MapKit on device, disable **Metal → API Validation** under **Edit Scheme → Run → Diagnostics**.
- **Capabilities enabled:** Background Modes (`Audio, AirPlay, and Picture in Picture`), `NSAllowsLocalNetworking`, and `NSAllowsArbitraryLoadsForMedia` (for HTTP radio streams).

---

## Companion Backend

Pair this app with the **OrbitalFM Spring Boot Backend** (`com.saw.orbitalfm`), which provides all `/api/v1/*` endpoints, PostgreSQL + Liquibase migrations, and RapidAPI station ingestion.

---

## License

This project is open source and available under the [MIT License](LICENSE).
