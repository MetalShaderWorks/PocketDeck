import Foundation
import Observation

@MainActor
@Observable
final class DeckPlayerController {
    var library: [Mixtape] = Mixtape.mockLibrary
    var loadedMixtape: Mixtape? = Mixtape.mockLibrary.first
    var isPlaying: Bool = false
    var currentTrackIndex: Int = 0
    var elapsedSeconds: Int = 0

    private var timerTask: Task<Void, Never>?

    var currentTrack: MixtapeTrack? {
        guard let mixtape = loadedMixtape,
              mixtape.tracks.indices.contains(currentTrackIndex) else {
            return nil
        }
        return mixtape.tracks[currentTrackIndex]
    }

    var formattedElapsedTime: String {
        MixtapeTrack.formatTime(elapsedSeconds)
    }

    var trackHeadlineText: String {
        guard let track = currentTrack else {
            return loadedMixtape == nil ? "NO TAPE INSERTED" : "END OF TAPE"
        }
        return "\(track.title) — \(track.artist)"
    }

    var trackSubtitleText: String {
        guard let track = currentTrack else {
            return loadedMixtape == nil
                ? "Tap a case on the shelf below"
                : "Press PLAY or EJECT"
        }
        let trackNum = String(format: "%02d", currentTrackIndex + 1)
        return "Track \(trackNum) • Apple Music • \(track.formattedDuration)"
    }

    var hasTapeLoaded: Bool {
        loadedMixtape != nil
    }

    var playbackProgress: Double {
        guard let mixtape = loadedMixtape, !mixtape.tracks.isEmpty else { return 0 }
        let totalSeconds = mixtape.tracks.reduce(0) { $0 + $1.durationSeconds }
        guard totalSeconds > 0 else { return 0 }
        let priorSeconds = mixtape.tracks.prefix(currentTrackIndex).reduce(0) { $0 + $1.durationSeconds }
        let current = priorSeconds + elapsedSeconds
        return min(1.0, max(0.0, Double(current) / Double(totalSeconds)))
    }

    // MARK: - Transport Actions

    func insert(_ mixtape: Mixtape) {
        stopTimer()
        isPlaying = false
        loadedMixtape = mixtape
        currentTrackIndex = 0
        elapsedSeconds = 0
    }

    func eject() {
        stopTimer()
        isPlaying = false
        loadedMixtape = nil
        currentTrackIndex = 0
        elapsedSeconds = 0
    }

    func play() {
        guard loadedMixtape != nil, !isPlaying else { return }
        isPlaying = true
        startTimer()
    }

    func pause() {
        guard isPlaying else { return }
        isPlaying = false
        stopTimer()
    }

    func rewind() {
        guard let mixtape = loadedMixtape, !mixtape.tracks.isEmpty else { return }
        if elapsedSeconds > 3 {
            elapsedSeconds = 0
        } else if currentTrackIndex > 0 {
            currentTrackIndex -= 1
            elapsedSeconds = 0
        } else {
            elapsedSeconds = 0
        }
    }

    func fastForward() {
        guard let mixtape = loadedMixtape, !mixtape.tracks.isEmpty else { return }
        if currentTrackIndex + 1 < mixtape.tracks.count {
            currentTrackIndex += 1
            elapsedSeconds = 0
        } else {
            // Wrap to track 1 when skipping past the last track
            currentTrackIndex = 0
            elapsedSeconds = 0
        }
    }

    // MARK: - Simulated Playback Timer

    private func startTimer() {
        stopTimer()
        timerTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled, let self, self.isPlaying else { break }
                self.tick()
            }
        }
    }

    private func stopTimer() {
        timerTask?.cancel()
        timerTask = nil
    }

    private func tick() {
        guard let mixtape = loadedMixtape,
              mixtape.tracks.indices.contains(currentTrackIndex) else {
            pause()
            return
        }

        let trackDuration = mixtape.tracks[currentTrackIndex].durationSeconds
        if elapsedSeconds + 1 < trackDuration {
            elapsedSeconds += 1
        } else if currentTrackIndex + 1 < mixtape.tracks.count {
            currentTrackIndex += 1
            elapsedSeconds = 0
        } else {
            // Reached end of side
            elapsedSeconds = trackDuration
            pause()
        }
    }
}
