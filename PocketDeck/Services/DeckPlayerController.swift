import Foundation
import MusicKit
import Observation

@MainActor
@Observable
final class DeckPlayerController {
    var library: [Mixtape] = Mixtape.mockLibrary
    var loadedMixtape: Mixtape? = Mixtape.mockLibrary.first
    var isPlaying: Bool = false
    var currentTrackIndex: Int = 0
    var elapsedSeconds: Int = 0
    var statusSubtitle: String = "APPLE MUSIC TAPE PLAYER • CHECKING ACCESS"
    var isAppleMusicConnected: Bool = false
    var authorizationStatus: MusicAuthorization.Status = .notDetermined
    var showAuthPrompt: Bool = false
    var hasDismissedAuthPrompt: Bool = false
    var isRequestingAuth: Bool = false

    private var timerTask: Task<Void, Never>?
    private var isQueuePreparedForCurrentTape: Bool = false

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

    // MARK: - Library Loading & Authorization

    func checkAuthorizationAndLoadOnStartup() async {
        let status = MusicLibraryService.shared.currentAuthorizationStatus
        authorizationStatus = status

        if status == .authorized {
            showAuthPrompt = false
            await loadAuthorizedLibrary()
        } else {
            library = Mixtape.mockLibrary
            isAppleMusicConnected = false
            statusSubtitle = status == .notDetermined
                ? "APPLE MUSIC TAPE PLAYER • NOT AUTHORIZED"
                : "APPLE MUSIC TAPE PLAYER • ACCESS DENIED"
            if loadedMixtape == nil, let first = library.first {
                insert(first)
            }
            if !hasDismissedAuthPrompt {
                showAuthPrompt = true
            }
        }
    }

    func refreshAuthorizationOnForeground() async {
        let status = MusicLibraryService.shared.currentAuthorizationStatus
        guard status != authorizationStatus || (status == .authorized && !isAppleMusicConnected) else {
            return
        }
        await checkAuthorizationAndLoadOnStartup()
    }

    func requestAppleMusicAccess() async {
        guard !isRequestingAuth else { return }
        isRequestingAuth = true
        defer { isRequestingAuth = false }

        let newStatus = await MusicLibraryService.shared.requestAuthorization()
        authorizationStatus = newStatus

        if newStatus == .authorized {
            showAuthPrompt = false
            await loadAuthorizedLibrary()
        } else {
            isAppleMusicConnected = false
            statusSubtitle = "APPLE MUSIC TAPE PLAYER • ACCESS DENIED"
        }
    }

    func continueInDemoMode() {
        hasDismissedAuthPrompt = true
        showAuthPrompt = false
        library = Mixtape.mockLibrary
        isAppleMusicConnected = false
        statusSubtitle = "APPLE MUSIC TAPE PLAYER • DEMO MODE"
        if loadedMixtape == nil, let first = library.first {
            insert(first)
        }
    }

    func openAppleMusicPromptOrRefresh() {
        if authorizationStatus == .authorized {
            Task {
                await loadAuthorizedLibrary()
            }
        } else {
            showAuthPrompt = true
        }
    }

    private func loadAuthorizedLibrary() async {
        let result = await MusicLibraryService.shared.loadAuthorizedMixtapes()
        library = result.mixtapes
        statusSubtitle = result.source.statusSubtitle
        isAppleMusicConnected = result.source.isAppleMusic

        if let first = library.first {
            insert(first)
        }
    }

    // MARK: - Transport Actions

    func insert(_ mixtape: Mixtape) {
        stopTimer()
        if isAppleMusicConnected {
            ApplicationMusicPlayer.shared.stop()
        }
        isPlaying = false
        isQueuePreparedForCurrentTape = false
        loadedMixtape = mixtape
        currentTrackIndex = 0
        elapsedSeconds = 0
    }

    func eject() {
        stopTimer()
        if isAppleMusicConnected {
            ApplicationMusicPlayer.shared.stop()
        }
        isPlaying = false
        isQueuePreparedForCurrentTape = false
        loadedMixtape = nil
        currentTrackIndex = 0
        elapsedSeconds = 0
    }

    func play() {
        guard let mixtape = loadedMixtape, !isPlaying else { return }
        isPlaying = true

        if let playlist = mixtape.musicKitPlaylist {
            Task {
                await startAppleMusicPlayback(for: playlist)
            }
        }
        startTimer()
    }

    func pause() {
        guard isPlaying else { return }
        isPlaying = false
        stopTimer()
        if loadedMixtape?.musicKitPlaylist != nil {
            ApplicationMusicPlayer.shared.pause()
        }
    }

    func rewind() {
        guard let mixtape = loadedMixtape, !mixtape.tracks.isEmpty else { return }
        if mixtape.musicKitPlaylist != nil {
            Task {
                try? await ApplicationMusicPlayer.shared.skipToPreviousEntry()
                syncFromAppleMusicPlayer()
            }
            return
        }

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
        if mixtape.musicKitPlaylist != nil {
            Task {
                try? await ApplicationMusicPlayer.shared.skipToNextEntry()
                syncFromAppleMusicPlayer()
            }
            return
        }

        if currentTrackIndex + 1 < mixtape.tracks.count {
            currentTrackIndex += 1
            elapsedSeconds = 0
        } else {
            currentTrackIndex = 0
            elapsedSeconds = 0
        }
    }

    // MARK: - Apple Music Player Helpers

    private func startAppleMusicPlayback(for playlist: Playlist) async {
        let player = ApplicationMusicPlayer.shared
        if !isQueuePreparedForCurrentTape {
            player.queue = [playlist]
            isQueuePreparedForCurrentTape = true
        }
        try? await player.play()
        syncFromAppleMusicPlayer()
    }

    private func syncFromAppleMusicPlayer() {
        let player = ApplicationMusicPlayer.shared
        elapsedSeconds = max(0, Int(player.playbackTime))
        if let entryTitle = player.queue.currentEntry?.title.uppercased(),
           let index = loadedMixtape?.tracks.firstIndex(where: { $0.title == entryTitle }) {
            currentTrackIndex = index
        }
    }

    // MARK: - Playback Timer (Simulated or Apple Music Sync)

    private func startTimer() {
        stopTimer()
        timerTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled, let self, self.isPlaying else { break }
                if self.loadedMixtape?.musicKitPlaylist != nil {
                    self.syncFromAppleMusicPlayer()
                } else {
                    self.tickSimulated()
                }
            }
        }
    }

    private func stopTimer() {
        timerTask?.cancel()
        timerTask = nil
    }

    private func tickSimulated() {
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
            elapsedSeconds = trackDuration
            pause()
        }
    }
}
