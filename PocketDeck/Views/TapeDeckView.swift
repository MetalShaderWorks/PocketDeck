import SwiftUI

struct TapeDeckView: View {
    @Bindable var controller: DeckPlayerController
    @State private var reelAngle: Double = 0
    @State private var lastReelTick: Date = .now

    var body: some View {
        VStack(spacing: 10) {
            // Translucent cassette window (with spinning reels & insert/eject transition) or empty deck bay
            TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: !controller.isPlaying)) { context in
                ZStack {
                    if let mixtape = controller.loadedMixtape {
                        ClearCassetteView(
                            title: mixtape.title,
                            subtitle: mixtape.subtitle,
                            accentColor: mixtape.spineColor,
                            progress: controller.playbackProgress,
                            leftReelAngle: reelAngle,
                            rightReelAngle: reelAngle * 1.08
                        )
                        .id(mixtape.id)
                        .transition(.asymmetric(
                            insertion: .move(edge: .top).combined(with: .opacity),
                            removal: .move(edge: .top).combined(with: .opacity)
                        ))
                    } else {
                        EmptyDeckBayView()
                            .id("empty-deck")
                            .transition(.opacity)
                    }
                }
                .clipped()
                .animation(.spring(response: 0.36, dampingFraction: 0.82), value: controller.loadedMixtape?.id)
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
                    action: {
                        Haptics.heavyClick()
                        withAnimation(.spring(response: 0.36, dampingFraction: 0.82)) {
                            controller.eject()
                        }
                    }
                )
                TransportButton(
                    label: "REW",
                    icon: "backward.fill",
                    isActive: false,
                    isDisabled: !controller.hasTapeLoaded,
                    action: {
                        Haptics.mechanicalClick()
                        controller.rewind()
                    }
                )
                TransportButton(
                    label: "PLAY",
                    icon: "play.fill",
                    isActive: controller.isPlaying,
                    isDisabled: !controller.hasTapeLoaded,
                    action: {
                        Haptics.mechanicalClick()
                        controller.play()
                    }
                )
                TransportButton(
                    label: "PAUSE",
                    icon: "pause.fill",
                    isActive: controller.hasTapeLoaded && !controller.isPlaying && controller.elapsedSeconds > 0,
                    isDisabled: !controller.hasTapeLoaded,
                    action: {
                        Haptics.mechanicalClick()
                        controller.pause()
                    }
                )
                TransportButton(
                    label: "FF",
                    icon: "forward.fill",
                    isActive: false,
                    isDisabled: !controller.hasTapeLoaded,
                    action: {
                        Haptics.mechanicalClick()
                        controller.fastForward()
                    }
                )
            }
            .padding(.horizontal, 14)
            .padding(.bottom, 12)
        }
        .background(
            // Brushed dark-metal bezel with subtle horizontal grain
            ZStack {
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

                BrushedMetalGrain()
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .allowsHitTesting(false)
            }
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

private struct BrushedMetalGrain: View {
    var body: some View {
        Canvas { context, size in
            var y: CGFloat = 1
            while y < size.height {
                let opacity = (Int(y) % 3 == 0) ? 0.03 : 0.015
                context.fill(
                    Path(CGRect(x: 0, y: y, width: size.width, height: 0.7)),
                    with: .color(Color.white.opacity(opacity))
                )
                y += 3
            }
        }
    }
}

private struct LEDTimerBox: View {
    let timeText: String

    var body: some View {
        ZStack {
            // Unlit segment ghosting
            Text("88:88")
                .font(.system(size: 21, weight: .bold, design: .monospaced))
                .foregroundStyle(Color(red: 1.0, green: 0.68, blue: 0.22).opacity(0.08))

            Text(timeText)
                .font(.system(size: 21, weight: .bold, design: .monospaced))
                .foregroundStyle(Color(red: 1.0, green: 0.68, blue: 0.22))
                .shadow(color: Color(red: 1.0, green: 0.58, blue: 0.1).opacity(0.55), radius: 5)
        }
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
                    .shadow(
                        color: isActive ? Color(red: 1.0, green: 0.58, blue: 0.14).opacity(0.35) : .black.opacity(0.5),
                        radius: isActive ? 6 : 2,
                        y: isActive ? 0 : 2
                    )
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(TactileTransportButtonStyle())
        .disabled(isDisabled)
    }
}

private struct TactileTransportButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .offset(y: configuration.isPressed ? 1.5 : 0)
            .brightness(configuration.isPressed ? -0.05 : 0)
            .animation(.easeOut(duration: 0.09), value: configuration.isPressed)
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
