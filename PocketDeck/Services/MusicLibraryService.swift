import Foundation
import MusicKit
import SwiftUI

@MainActor
final class MusicLibraryService {
    static let shared = MusicLibraryService()

    enum LibrarySource {
        case appleMusic(count: Int)
        case mockFallback(reason: String)

        var isAppleMusic: Bool {
            if case .appleMusic = self { return true }
            return false
        }

        var statusSubtitle: String {
            switch self {
            case .appleMusic(let count):
                return "APPLE MUSIC TAPE PLAYER • \(count) PLAYLISTS SYNCED"
            case .mockFallback(let reason):
                return "APPLE MUSIC TAPE PLAYER • \(reason.uppercased())"
            }
        }
    }

    private let palette: [(bg: Color, text: Color)] = [
        (Color(red: 0.85, green: 0.43, blue: 0.16), .white),
        (Color(red: 0.62, green: 0.56, blue: 0.34), Color(red: 0.96, green: 0.94, blue: 0.86)),
        (Color(red: 0.80, green: 0.22, blue: 0.18), .white),
        (Color(red: 0.48, green: 0.24, blue: 0.72), .white),
        (Color(red: 0.36, green: 0.62, blue: 0.72), .white)
    ]

    private init() {}

    var currentAuthorizationStatus: MusicAuthorization.Status {
        #if targetEnvironment(simulator)
        return .notDetermined
        #else
        return MusicAuthorization.currentStatus
        #endif
    }

    func loadAuthorizedMixtapes() async -> (mixtapes: [Mixtape], source: LibrarySource) {
        #if targetEnvironment(simulator)
        return (Mixtape.mockLibrary, .mockFallback(reason: "Simulator Demo"))
        #else
        guard MusicAuthorization.currentStatus == .authorized else {
            return (Mixtape.mockLibrary, .mockFallback(reason: "Not Authorized"))
        }

        do {
            var request = MusicLibraryRequest<Playlist>()
            request.limit = 25
            let response = try await request.response()

            var loaded: [Mixtape] = []
            for (index, playlist) in response.items.enumerated() {
                let detailed = try? await playlist.with([.tracks])
                let tracks: [MixtapeTrack] = (detailed?.tracks ?? []).map { track in
                    MixtapeTrack(
                        title: track.title.uppercased(),
                        artist: track.artistName.uppercased(),
                        durationSeconds: max(1, Int(track.duration ?? 180))
                    )
                }

                let totalMinutes = max(15, tracks.reduce(0) { $0 + $1.durationSeconds } / 60)
                let (tapeCode, durationLabel): (String, String) = {
                    if totalMinutes <= 45 { return ("C-45", "45 MIN") }
                    if totalMinutes <= 60 { return ("C-60", "60 MIN") }
                    return ("C-90", "90 MIN")
                }()

                let theme = palette[index % palette.count]
                let mixtape = Mixtape(
                    id: playlist.id.rawValue,
                    title: playlist.name.uppercased(),
                    subtitle: "SIDE A • APPLE MUSIC • \(durationLabel)",
                    tapeCode: tapeCode,
                    durationLabel: durationLabel,
                    spineColor: theme.bg,
                    spineTextColor: theme.text,
                    tracks: tracks,
                    musicKitPlaylist: detailed ?? playlist
                )
                loaded.append(mixtape)
            }

            if loaded.isEmpty {
                return (Mixtape.mockLibrary, .mockFallback(reason: "No Playlists Found"))
            }

            return (loaded, .appleMusic(count: loaded.count))
        } catch {
            return (Mixtape.mockLibrary, .mockFallback(reason: "Offline Preview"))
        }
        #endif
    }

    func requestAuthorization() async -> MusicAuthorization.Status {
        #if targetEnvironment(simulator)
        return .denied
        #else
        return await MusicAuthorization.request()
        #endif
    }
}
