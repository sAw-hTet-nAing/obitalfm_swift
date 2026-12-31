//
//  AudioPlayerService.swift
//  obitalfm
//
//  Created by sAw on 30/12/2026.
//

import AVFoundation
import Foundation
import MediaPlayer
import Observation
import UIKit

@MainActor
@Observable
final class AudioPlayerService {
    enum PlaybackState: Equatable {
        case idle
        case loading
        case playing
        case paused
        case failed(String)

        var isPlaying: Bool { self == .playing }
        var isLoading: Bool { self == .loading }
    }

    enum SleepTimerOption: Int, CaseIterable, Equatable {
        case off = 0
        case min15 = 15
        case min30 = 30
        case min60 = 60

        var label: String {
            switch self {
            case .off: "Sleep: Off"
            case .min15: "Sleep: 15m"
            case .min30: "Sleep: 30m"
            case .min60: "Sleep: 60m"
            }
        }

        var next: SleepTimerOption {
            let all = Self.allCases
            guard let idx = all.firstIndex(of: self) else { return .off }
            return all[(idx + 1) % all.count]
        }
    }

    // MARK: - Observable State
    var currentStation: Station?
    var currentStream: StationStream?
    var availableStreams: [StationStream] = []
    var state: PlaybackState = .idle
    var queue: [Station] = []
    var sleepTimer: SleepTimerOption = .off

    var onStationPlayed: ((Station) -> Void)?

    var canGoPrevious: Bool {
        guard let currentStation, let idx = queue.firstIndex(where: { $0.id == currentStation.id }) else {
            return false
        }
        return idx > 0
    }

    var canGoNext: Bool {
        guard let currentStation, let idx = queue.firstIndex(where: { $0.id == currentStation.id }) else {
            return false
        }
        return idx + 1 < queue.count
    }

    // MARK: - Private
    private let repo: any RadioRepositoryProtocol
    private var player: AVPlayer?
    private var statusObserver: NSKeyValueObservation?
    private var loadTask: Task<Void, Never>?
    private var sleepTask: Task<Void, Never>?

    init(repo: (any RadioRepositoryProtocol)? = nil) {
        self.repo = repo ?? RadioRepository()
        configureAudioSession()
        setupRemoteCommands()
    }

    // MARK: - Public Controls

    func play(station: Station, queue: [Station]? = nil) {
        if let queue, !queue.isEmpty {
            self.queue = queue
        } else if !self.queue.contains(where: { $0.id == station.id }) {
            self.queue = [station]
        }

        if currentStation?.id == station.id, state == .paused {
            player?.play()
            return
        }

        loadTask?.cancel()
        currentStation = station
        currentStream = nil
        availableStreams = []
        state = .loading
        onStationPlayed?(station)

        loadTask = Task {
            do {
                let streams = try await repo.fetchStationStreams(stationId: station.id)
                guard !Task.isCancelled else { return }

                let sorted = sortStreams(streams)
                availableStreams = sorted

                guard let best = sorted.first, let url = best.url else {
                    state = .failed("No playable stream found.")
                    return
                }

                startStream(best, url: url)
            } catch is CancellationError {
                return
            } catch {
                state = .failed(error.localizedDescription)
            }
        }
    }

    func playNext() {
        guard let currentStation,
              let idx = queue.firstIndex(where: { $0.id == currentStation.id }),
              idx + 1 < queue.count else { return }
        play(station: queue[idx + 1], queue: queue)
    }

    func playPrevious() {
        guard let currentStation,
              let idx = queue.firstIndex(where: { $0.id == currentStation.id }),
              idx > 0 else { return }
        play(station: queue[idx - 1], queue: queue)
    }

    func switchStream(_ stream: StationStream) {
        guard let url = stream.url else { return }
        startStream(stream, url: url)
    }

    func togglePlayPause() {
        guard let player else { return }
        if state.isPlaying {
            player.pause()
        } else {
            player.play()
        }
    }

    func cycleSleepTimer() {
        sleepTimer = sleepTimer.next
        sleepTask?.cancel()
        sleepTask = nil

        guard sleepTimer != .off else { return }
        let minutes = sleepTimer.rawValue
        sleepTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(minutes * 60))
            guard !Task.isCancelled else { return }
            self?.player?.pause()
            self?.sleepTimer = .off
        }
    }

    func stop() {
        loadTask?.cancel()
        sleepTask?.cancel()
        statusObserver?.invalidate()
        statusObserver = nil
        player?.pause()
        player = nil
        currentStation = nil
        currentStream = nil
        availableStreams = []
        sleepTimer = .off
        state = .idle
        MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
    }

    // MARK: - Private Helpers

    private func startStream(_ stream: StationStream, url: URL) {
        currentStream = stream
        state = .loading

        statusObserver?.invalidate()
        let item = AVPlayerItem(url: url)
        let newPlayer = AVPlayer(playerItem: item)
        self.player = newPlayer

        statusObserver = newPlayer.observe(\.timeControlStatus, options: [.new]) { [weak self] player, _ in
            Task { @MainActor [weak self] in
                guard let self else { return }
                switch player.timeControlStatus {
                case .waitingToPlayAtSpecifiedRate:
                    self.state = .loading
                case .playing:
                    self.state = .playing
                    self.updateNowPlayingInfo(isPlaying: true)
                case .paused:
                    if self.currentStation != nil {
                        self.state = .paused
                        self.updateNowPlayingInfo(isPlaying: false)
                    }
                @unknown default:
                    break
                }
            }
        }

        newPlayer.play()
    }

    /// Prefer working HTTPS streams with the highest bitrate
    private func sortStreams(_ streams: [StationStream]) -> [StationStream] {
        streams
            .filter { $0.url != nil }
            .sorted { lhs, rhs in
                let lhsWorks = lhs.works ?? true
                let rhsWorks = rhs.works ?? true
                if lhsWorks != rhsWorks { return lhsWorks }

                let lhsHttps = lhs.isHttps ?? lhs.streamUrl.hasPrefix("https")
                let rhsHttps = rhs.isHttps ?? rhs.streamUrl.hasPrefix("https")
                if lhsHttps != rhsHttps { return lhsHttps }

                return (lhs.bitrate ?? 0) > (rhs.bitrate ?? 0)
            }
    }

    private func configureAudioSession() {
        Task.detached(priority: .userInitiated) {
            do {
                let session = AVAudioSession.sharedInstance()
                try session.setCategory(.playback, mode: .default)
                try session.setActive(true)
            } catch {
                print("AudioSession error: \(error.localizedDescription)")
            }
        }
    }

    private func setupRemoteCommands() {
        let center = MPRemoteCommandCenter.shared()

        center.playCommand.addTarget { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.player?.play()
            }
            return .success
        }

        center.pauseCommand.addTarget { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.player?.pause()
            }
            return .success
        }

        center.togglePlayPauseCommand.addTarget { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.togglePlayPause()
            }
            return .success
        }

        center.nextTrackCommand.addTarget { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.playNext()
            }
            return .success
        }

        center.previousTrackCommand.addTarget { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.playPrevious()
            }
            return .success
        }
    }

    private func updateNowPlayingInfo(isPlaying: Bool) {
        guard let station = currentStation else {
            MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
            return
        }

        let info: [String: Any] = [
            MPMediaItemPropertyTitle: station.name,
            MPMediaItemPropertyArtist: station.displayLocation.isEmpty
                ? "OrbitalFM" : station.displayLocation,
            MPNowPlayingInfoPropertyIsLiveStream: true,
            MPNowPlayingInfoPropertyPlaybackRate: isPlaying ? 1.0 : 0.0,
        ]

        MPNowPlayingInfoCenter.default().nowPlayingInfo = info

        guard let logoUrl = station.logoUrl, let url = URL(string: logoUrl) else {
            return
        }

        let stationId = station.id
        Task.detached {
            guard let (data, _) = try? await URLSession.shared.data(from: url),
                  let image = UIImage(data: data) else { return }

            await MainActor.run { [weak self] in
                guard self?.currentStation?.id == stationId else { return }
                let artwork = MPMediaItemArtwork(boundsSize: image.size) { _ in image }
                var updated = MPNowPlayingInfoCenter.default().nowPlayingInfo ?? info
                updated[MPMediaItemPropertyArtwork] = artwork
                MPNowPlayingInfoCenter.default().nowPlayingInfo = updated
            }
        }
    }
}
