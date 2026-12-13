import MusicKit
import SwiftUI

struct MixtapeTrack: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let artist: String
    let durationSeconds: Int

    var formattedDuration: String {
        Self.formatTime(durationSeconds)
    }

    static func formatTime(_ seconds: Int) -> String {
        let clamped = max(0, seconds)
        let mins = clamped / 60
        let secs = clamped % 60
        return String(format: "%02d:%02d", mins, secs)
    }
}

struct Mixtape: Identifiable, Equatable {
    let id: String
    let title: String
    let subtitle: String
    let tapeCode: String
    let durationLabel: String
    let spineColor: Color
    let spineTextColor: Color
    let tracks: [MixtapeTrack]
    let musicKitPlaylist: Playlist?

    init(
        id: String,
        title: String,
        subtitle: String,
        tapeCode: String,
        durationLabel: String,
        spineColor: Color,
        spineTextColor: Color,
        tracks: [MixtapeTrack],
        musicKitPlaylist: Playlist? = nil
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.tapeCode = tapeCode
        self.durationLabel = durationLabel
        self.spineColor = spineColor
        self.spineTextColor = spineTextColor
        self.tracks = tracks
        self.musicKitPlaylist = musicKitPlaylist
    }

    static func == (lhs: Mixtape, rhs: Mixtape) -> Bool {
        lhs.id == rhs.id
    }
}

extension Mixtape {
    static let mockLibrary: [Mixtape] = [
        Mixtape(
            id: "late-night-drive",
            title: "LATE NIGHT DRIVE",
            subtitle: "SIDE A • SYNTH & CHILL • 60 MIN",
            tapeCode: "C-60",
            durationLabel: "60 MIN",
            spineColor: Color(red: 0.85, green: 0.43, blue: 0.16),
            spineTextColor: .white,
            tracks: [
                MixtapeTrack(title: "MIDNIGHT CITY", artist: "M83", durationSeconds: 258),
                MixtapeTrack(title: "NIGHTCALL", artist: "KAVINSKY", durationSeconds: 258),
                MixtapeTrack(title: "RESONANCE", artist: "HOME", durationSeconds: 212),
                MixtapeTrack(title: "A REAL HERO", artist: "COLLEGE & ELECTRIC YOUTH", durationSeconds: 267)
            ]
        ),
        Mixtape(
            id: "sunday-coffee",
            title: "SUNDAY COFFEE",
            subtitle: "SIDE A • INDIE FOLK • 90 MIN",
            tapeCode: "C-90",
            durationLabel: "90 MIN",
            spineColor: Color(red: 0.62, green: 0.56, blue: 0.34),
            spineTextColor: Color(red: 0.96, green: 0.94, blue: 0.86),
            tracks: [
                MixtapeTrack(title: "HOLOCENE", artist: "BON IVER", durationSeconds: 336),
                MixtapeTrack(title: "FLIGHTLESS BIRD", artist: "IRON & WINE", durationSeconds: 240),
                MixtapeTrack(title: "WHITE WINTER HYMNAL", artist: "FLEET FOXES", durationSeconds: 147)
            ]
        ),
        Mixtape(
            id: "90s-skate-tape",
            title: "90s SKATE TAPE",
            subtitle: "SIDE A • PUNK & ALT • 45 MIN",
            tapeCode: "C-45",
            durationLabel: "45 MIN",
            spineColor: Color(red: 0.80, green: 0.22, blue: 0.18),
            spineTextColor: .white,
            tracks: [
                MixtapeTrack(title: "SUPERMAN", artist: "GOLDFINGER", durationSeconds: 185),
                MixtapeTrack(title: "MAY 16", artist: "LAGWAGON", durationSeconds: 177),
                MixtapeTrack(title: "GUERRILLA RADIO", artist: "RAGE AGAINST THE MACHINE", durationSeconds: 206)
            ]
        ),
        Mixtape(
            id: "workout-vol-4",
            title: "WORKOUT VOL. 4",
            subtitle: "SIDE A • HIGH ENERGY • 60 MIN",
            tapeCode: "C-60",
            durationLabel: "60 MIN",
            spineColor: Color(red: 0.48, green: 0.24, blue: 0.72),
            spineTextColor: .white,
            tracks: [
                MixtapeTrack(title: "HARDER BETTER FASTER", artist: "DAFT PUNK", durationSeconds: 224),
                MixtapeTrack(title: "STRONGER", artist: "KANYE WEST", durationSeconds: 311),
                MixtapeTrack(title: "GENESIS", artist: "JUSTICE", durationSeconds: 234)
            ]
        ),
        Mixtape(
            id: "lofi-study-mix",
            title: "LO-FI STUDY MIX",
            subtitle: "SIDE A • CHILL BEATS • 90 MIN",
            tapeCode: "C-90",
            durationLabel: "90 MIN",
            spineColor: Color(red: 0.36, green: 0.62, blue: 0.72),
            spineTextColor: .white,
            tracks: [
                MixtapeTrack(title: "ARUVIAN NIGHTS", artist: "NUJABES", durationSeconds: 242),
                MixtapeTrack(title: "SNOWMAN", artist: "WYS", durationSeconds: 165),
                MixtapeTrack(title: "WARM BREEZE", artist: "JINSANG", durationSeconds: 138)
            ]
        )
    ]
}
