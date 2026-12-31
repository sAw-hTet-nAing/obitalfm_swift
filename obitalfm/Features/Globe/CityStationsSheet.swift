//
//  CityStationsSheet.swift
//  obitalfm
//
//  Created by sAw on 30/12/2026.
//

import SwiftUI

struct CityStationsSheet: View {
    @Environment(AudioPlayerService.self) private var audioPlayer

    let city: CityBeacon
    let state: LoadState<[Station]>

    var body: some View {
        NavigationStack {
            Group {
                switch state {
                case .idle, .loading:
                    ProgressView("Tuning into \(city.name)…")

                case .failed(let message):
                    ContentUnavailableView(
                        "Couldn't Load Stations",
                        systemImage: "wifi.exclamationmark",
                        description: Text(message)
                    )

                case .loaded(let stations) where stations.isEmpty:
                    ContentUnavailableView(
                        "No Stations Found",
                        systemImage: "radio",
                        description: Text("No active stations in \(city.name).")
                    )

                case .loaded(let stations):
                    List(stations) { station in
                        Button {
                            audioPlayer.play(station: station, queue: stations)
                        } label: {
                            StationRowView(station: station)
                        }
                        .tint(AppTheme.Colors.primaryText)
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle(city.name)
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
