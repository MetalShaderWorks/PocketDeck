import SwiftUI

struct TapeDeckView: View {
    @Bindable var controller: DeckPlayerController
    @State private var reelAngle: Double = 0
    @State private var lastReelTick: Date = .now

    var body: some View {
        VStack(spacing: 10) {
            // Translucent cassette window (with spinning reels during playback) or empty deck bay
            TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: !controller.isPlaying)) { context in
                Group {
                    if let mixtape = controller.loadedMixtape {
                        ClearCassetteView(
                            title: mixtape.title,
                            subtitle: mixtape.subtitle,
                            accentColor: mixtape.spineColor,
                            progress: controller.playbackProgress,
                            leftReelAngle: reelAngle,
                            rightReelAngle: reelAngle * 1.08
                        )
                    } else {
                        EmptyDeckBayView()
                    }
                }
                .onChange(of: context.date) { _, newDate in
                    guard controller.isPlaying else { return }
                    let dt = min(0.1, max(0, newDate.timeIntervalSince(lastReelTick)))
                    lastReelTick = newDate
                    reelAngle += dt * 90.0
                }
                .onChange(of: controller.isPlaying) { _, playing in
                    if playing {
                        lastReelTick = .now
                    }
                }
            }
            .padding(.horizontal, 14)
            .padding(.top, 12)

            // Amber LED display row
            HStack(spacing: 10) {
                LEDTimerBox(timeText: controller.formattedElapsedTime)
                LEDTrackInfoBox(
                    trackTitle: controller.trackHeadlineText,
                    subtitle: controller.trackSubtitleText
                )
            }
            .padding(.horizontal, 14)

            // Transport controls row
            HStack(spacing: 6) {
                TransportButton(
                    label: "EJECT",
                    icon: "eject.fill",
                    isActive: false,
                    isDisabled: !controller.hasTapeLoaded,
                    action: { controller.eject() }
                )
                TransportButton(
                    label: "REW",
                    icon: "backward.fill",
                    isActive: false,
                    isDisabled: !controller.hasTapeLoaded,
                    action: { controller.rewind() }
                )
                TransportButton(
                    label: "PLAY",
                    icon: "play.fill",
                    isActive: controller.isPlaying,
                    isDisabled: !controller.hasTapeLoaded,
                    action: { controller.play() }
                )
                TransportButton(
                    label: "PAUSE",
                    icon: "pause.fill",
                    isActive: controller.hasTapeLoaded && !controller.isPlaying && controller.elapsedSeconds > 0,
                    isDisabled: !controller.hasTapeLoaded,
                    action: { controller.pause() }
                )
                TransportButton(
                    label: "FF",
                    icon: "forward.fill",
                    isActive: false,
                    isDisabled: !controller.hasTapeLoaded,
                    action: { controller.fastForward() }
                )
            }
            .padding(.horizontal, 14)
            .padding(.bottom, 12)
        }
        .background(
            // Brushed dark-metal bezel
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(white: 0.24),
                            Color(white: 0.16),
                            Color(white: 0.13),
                            Color(white: 0.18)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(Color.white.opacity(0.16), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.65), radius: 10, y: 5)
        )
        .overlay(
            // Corner Phillips screws
            VStack {
                HStack {
                    DeckScrew()
                    Spacer()
                    DeckScrew()
                }
                Spacer()
                HStack {
                    DeckScrew()
                    Spacer()
                    DeckScrew()
                }
            }
            .padding(6)
        )
    }
}

private struct EmptyDeckBayView: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(white: 0.05), Color(white: 0.09), Color(white: 0.05)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(Color.white.opacity(0.12), lineWidth: 1)
                )

            // Empty deck spindles
            HStack(spacing: 76) {
                EmptyDeckSpindle()
                EmptyDeckSpindle()
            }
            .offset(y: -10)

            VStack {
                Spacer()
                Text("EMPTY DECK — SELECT A MIXTAPE BELOW")
                    .font(.system(size: 9.5, weight: .semibold, design: .monospaced))
                    .tracking(0.8)
                    .foregroundStyle(Color.white.opacity(0.35))
                    .padding(.bottom, 16)
            }
        }
        .frame(height: 198)
    }
}

private struct EmptyDeckSpindle: View {
    var body: some View {
        ZStack {
            Circle()
                .fill(Color(white: 0.14))
                .frame(width: 30, height: 30)
                .overlay(Circle().stroke(Color.white.opacity(0.12), lineWidth: 1))
            Circle()
                .fill(Color(white: 0.06))
                .frame(width: 10, height: 10)
        }
    }
}

private struct CassetteWindowPlaceholder: View {
    var body: some View {
        ZStack {
            // Recessed bay
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color(white: 0.07))
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )

            // Clear cassette shell placeholder (Step 1)
            ZStack {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.14),
                                Color.white.opacity(0.06),
                                Color.white.opacity(0.10)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .stroke(Color.white.opacity(0.24), lineWidth: 1)
                    )

                VStack(spacing: 0) {
                    // Cream paper label
                    VStack(spacing: 4) {
                        Text("LATE NIGHT DRIVE")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .tracking(0.8)
                            .foregroundStyle(Color(red: 0.14, green: 0.14, blue: 0.15))
                            .padding(.top, 8)

                        // Retro stripe band + reels window
                        ZStack {
                            VStack(spacing: 0) {
                                Color(red: 0.85, green: 0.34, blue: 0.20).frame(height: 6)
                                Color(red: 0.92, green: 0.56, blue: 0.22).frame(height: 6)
                                Color(red: 0.93, green: 0.82, blue: 0.58).frame(height: 6)
                            }

                            // Center tape window with two reels
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(Color(white: 0.14).opacity(0.88))
                                .frame(width: 170, height: 42)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                                        .stroke(Color.white.opacity(0.22), lineWidth: 1)
                                )
                                .overlay(
                                    HStack(spacing: 56) {
                                        CassetteReelPlaceholder()
                                        CassetteReelPlaceholder()
                                    }
                                )
                        }
                        .padding(.vertical, 4)

                        Text("SIDE A • SYNTH & CHILL • 60 MIN")
                            .font(.system(size: 9, weight: .semibold, design: .monospaced))
                            .tracking(0.6)
                            .foregroundStyle(Color(red: 0.25, green: 0.23, blue: 0.22))
                            .padding(.bottom, 7)
                    }
                    .frame(maxWidth: .infinity)
                    .background(Color(red: 0.93, green: 0.90, blue: 0.82))
                    .clipShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
                    .padding(.horizontal, 16)
                    .padding(.top, 14)

                    Spacer(minLength: 10)

                    // Bottom cassette bridge
                    HStack(spacing: 22) {
                        Circle().fill(Color.white.opacity(0.2)).frame(width: 7, height: 7)
                        RoundedRectangle(cornerRadius: 2).fill(Color.white.opacity(0.15)).frame(width: 44, height: 8)
                        Circle().fill(Color.white.opacity(0.2)).frame(width: 7, height: 7)
                    }
                    .padding(.bottom, 8)
                }

                // Specular glass highlight
                LinearGradient(
                    colors: [Color.white.opacity(0.18), Color.clear],
                    startPoint: .topLeading,
                    endPoint: .center
                )
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .allowsHitTesting(false)
            }
            .padding(10)
        }
        .frame(height: 196)
    }
}

private struct CassetteReelPlaceholder: View {
    var body: some View {
        ZStack {
            Circle()
                .fill(Color(white: 0.25))
                .frame(width: 30, height: 30)
            Circle()
                .stroke(Color.white.opacity(0.65), lineWidth: 2)
                .frame(width: 16, height: 16)
            Circle()
                .fill(Color(white: 0.08))
                .frame(width: 8, height: 8)
        }
    }
}

private struct LEDTimerBox: View {
    let timeText: String

    var body: some View {
        Text(timeText)
            .font(.system(size: 21, weight: .bold, design: .monospaced))
            .foregroundStyle(Color(red: 1.0, green: 0.68, blue: 0.22))
            .shadow(color: Color(red: 1.0, green: 0.58, blue: 0.1).opacity(0.55), radius: 5)
            .frame(width: 82, height: 42)
            .background(Color(red: 0.08, green: 0.06, blue: 0.04))
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .stroke(Color.white.opacity(0.14), lineWidth: 1)
            )
    }
}

private struct LEDTrackInfoBox: View {
    let trackTitle: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(trackTitle)
                .font(.system(size: 13, weight: .bold, design: .monospaced))
                .foregroundStyle(Color(red: 1.0, green: 0.68, blue: 0.22))
                .shadow(color: Color(red: 1.0, green: 0.58, blue: 0.1).opacity(0.45), radius: 4)
                .lineLimit(1)

            Text(subtitle)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(Color(red: 0.78, green: 0.62, blue: 0.42).opacity(0.85))
                .lineLimit(1)
        }
        .padding(.horizontal, 10)
        .frame(maxWidth: .infinity, minHeight: 42, maxHeight: 42, alignment: .leading)
        .background(Color(red: 0.08, green: 0.06, blue: 0.04))
        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .stroke(Color.white.opacity(0.14), lineWidth: 1)
        )
    }
}

private struct TransportButton: View {
    let label: String
    let icon: String
    let isActive: Bool
    let isDisabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(label)
                    .font(.system(size: 8.5, weight: .semibold))
                    .tracking(0.6)
                    .foregroundStyle(Color.white.opacity(isDisabled ? 0.3 : 0.65))

                RoundedRectangle(cornerRadius: 5, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: isActive
                                ? [Color(red: 0.45, green: 0.30, blue: 0.18), Color(red: 0.22, green: 0.15, blue: 0.10)]
                                : [Color(white: 0.28), Color(white: 0.17)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(height: 36)
                    .overlay(
                        RoundedRectangle(cornerRadius: 5, style: .continuous)
                            .stroke(
                                isActive ? Color(red: 1.0, green: 0.65, blue: 0.24).opacity(0.6) : Color.white.opacity(0.15),
                                lineWidth: 1
                            )
                    )
                    .overlay(
                        Image(systemName: icon)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(
                                isActive
                                    ? Color(red: 1.0, green: 0.74, blue: 0.34)
                                    : Color.white.opacity(isDisabled ? 0.35 : 0.82)
                            )
                            .shadow(color: isActive ? Color(red: 1.0, green: 0.6, blue: 0.15).opacity(0.8) : .clear, radius: 5)
                    )
                    .shadow(color: .black.opacity(0.5), radius: 2, y: 2)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
        .disabled(isDisabled)
    }
}

private struct DeckScrew: View {
    var body: some View {
        Circle()
            .fill(Color(white: 0.28))
            .frame(width: 9, height: 9)
            .overlay(
                Circle()
                    .stroke(Color.black.opacity(0.7), lineWidth: 1)
            )
            .overlay(
                Rectangle()
                    .fill(Color.black.opacity(0.65))
                    .frame(width: 5, height: 1)
                    .rotationEffect(.degrees(35))
            )
    }
}

#Preview {
    TapeDeckView(controller: DeckPlayerController())
        .padding()
        .background(Color.black)
}
