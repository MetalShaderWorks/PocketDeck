import SwiftUI

struct MixtapeShelfView: View {
    let mixtapes: [Mixtape]
    let loadedMixtapeID: String?
    let onSelect: (Mixtape) -> Void

    private let slotWidth: CGFloat = 46
    private let slotSpacing: CGFloat = 8

    var body: some View {
        VStack(spacing: 0) {
            // Wooden top header bar
            VStack(spacing: 2) {
                Text("MIXTAPE SHELF")
                    .font(.system(size: 13, weight: .bold))
                    .tracking(1.1)
                    .foregroundStyle(Color(red: 0.94, green: 0.86, blue: 0.75))

                Text("TAP A CASE TO INSERT INTO DECK")
                    .font(.system(size: 9, weight: .semibold))
                    .tracking(0.8)
                    .foregroundStyle(Color(red: 0.85, green: 0.74, blue: 0.60).opacity(0.75))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(
                LinearGradient(
                    colors: [
                        Color(red: 0.36, green: 0.23, blue: 0.14),
                        Color(red: 0.24, green: 0.15, blue: 0.09)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )

            // Wooden shelf interior with molded rack dividers + cassette cases
            GeometryReader { geo in
                let caseHeight = max(172, geo.size.height - 20)
                let totalSlots = max(mixtapes.count + 1, 6)

                ScrollView(.horizontal, showsIndicators: false) {
                    ZStack(alignment: .leading) {
                        // Top and bottom molded plastic rack divider strips
                        VStack(spacing: 0) {
                            RackDividerStrip(slotCount: totalSlots, slotWidth: slotWidth, slotSpacing: slotSpacing)
                            Spacer()
                            RackDividerStrip(slotCount: totalSlots, slotWidth: slotWidth, slotSpacing: slotSpacing)
                        }
                        .frame(height: caseHeight + 8)

                        // Cassette cases seated inside the rack slots
                        HStack(alignment: .center, spacing: slotSpacing) {
                            ForEach(0..<totalSlots, id: \.self) { index in
                                if index < mixtapes.count {
                                    let tape = mixtapes[index]
                                    let isInDeck = tape.id == loadedMixtapeID
                                    Button {
                                        Haptics.heavyClick()
                                        withAnimation(.spring(response: 0.36, dampingFraction: 0.82)) {
                                            onSelect(tape)
                                        }
                                    } label: {
                                        JCardCassetteCase(
                                            mixtape: tape,
                                            isInDeck: isInDeck,
                                            width: slotWidth,
                                            height: caseHeight
                                        )
                                    }
                                    .buttonStyle(ShelfCaseButtonStyle())
                                } else {
                                    // Empty rack slot
                                    Color.clear
                                        .frame(width: slotWidth, height: caseHeight)
                                }
                            }
                        }
                        .padding(.horizontal, 14)
                    }
                    .frame(minHeight: geo.size.height, alignment: .center)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(
                ZStack {
                    LinearGradient(
                        colors: [
                            Color(red: 0.14, green: 0.09, blue: 0.05),
                            Color(red: 0.23, green: 0.14, blue: 0.08),
                            Color(red: 0.17, green: 0.10, blue: 0.06)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )

                    // Subtle vertical wood grain lines
                    HStack(spacing: 14) {
                        ForEach(0..<28, id: \.self) { idx in
                            Rectangle()
                                .fill(Color.black.opacity(idx.isMultiple(of: 2) ? 0.10 : 0.04))
                                .frame(width: 1)
                        }
                    }
                }
            )

            // Wooden shelf ledge
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.44, green: 0.30, blue: 0.18),
                            Color(red: 0.26, green: 0.16, blue: 0.09)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(height: 14)
                .overlay(
                    Rectangle()
                        .fill(Color.white.opacity(0.14))
                        .frame(height: 1),
                    alignment: .top
                )
        }
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(Color(red: 0.45, green: 0.32, blue: 0.20).opacity(0.55), lineWidth: 1.5)
        )
        .shadow(color: .black.opacity(0.6), radius: 8, y: 4)
    }
}

// MARK: - Molded Plastic Cassette Rack Divider

private struct RackDividerStrip: View {
    let slotCount: Int
    let slotWidth: CGFloat
    let slotSpacing: CGFloat

    var body: some View {
        HStack(spacing: 0) {
            // Left end rail
            RackTooth()
                .frame(width: 12)

            ForEach(0..<slotCount, id: \.self) { index in
                // Recessed slot bed
                Rectangle()
                    .fill(Color.black.opacity(0.45))
                    .frame(width: slotWidth, height: 11)

                // Divider fin between slots
                RackTooth()
                    .frame(width: index == slotCount - 1 ? 12 : slotSpacing)
            }
        }
        .frame(height: 15)
        .background(
            LinearGradient(
                colors: [Color(white: 0.15), Color(white: 0.08)],
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 2))
        .shadow(color: .black.opacity(0.5), radius: 2, y: 1)
    }
}

private struct RackTooth: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 1.5)
            .fill(
                LinearGradient(
                    colors: [Color(white: 0.24), Color(white: 0.11)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .frame(height: 15)
            .overlay(
                RoundedRectangle(cornerRadius: 1.5)
                    .stroke(Color.white.opacity(0.08), lineWidth: 0.5)
            )
    }
}

// MARK: - Clear Jewel Case + J-Card Spine

private struct JCardCassetteCase: View {
    @Environment(\.displayScale) private var displayScale

    let mixtape: Mixtape
    let isInDeck: Bool
    let width: CGFloat
    let height: CGFloat

    var body: some View {
        ZStack {
            // Outer clear plastic jewel-case shell
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.20),
                            Color.white.opacity(0.08),
                            Color.white.opacity(0.14)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            if isInDeck {
                // Empty clear jewel case with IN DECK orange band
                VStack {
                    Spacer()
                    Text("IN DECK")
                        .font(.system(size: 8.5, weight: .heavy))
                        .tracking(0.3)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 5)
                        .background(
                            LinearGradient(
                                colors: [
                                    Color(red: 0.96, green: 0.45, blue: 0.12),
                                    Color(red: 0.85, green: 0.32, blue: 0.08)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                    Spacer()
                }
                .padding(3)
            } else {
                let innerWidth = max(10, width - 7)
                let innerHeight = max(10, height - 7)

                if let cachedSpine = CaseImageCache.shared.image(
                    for: mixtape,
                    width: innerWidth,
                    height: innerHeight,
                    scale: displayScale,
                    content: {
                        JCardSpineContent(mixtape: mixtape, height: height)
                    }
                ) {
                    Image(uiImage: cachedSpine)
                        .resizable()
                        .frame(width: innerWidth, height: innerHeight)
                        .clipShape(RoundedRectangle(cornerRadius: 2.5, style: .continuous))
                        .padding(3.5)
                } else {
                    JCardSpineContent(mixtape: mixtape, height: height)
                        .clipShape(RoundedRectangle(cornerRadius: 2.5, style: .continuous))
                        .padding(3.5)
                }
            }

            // Clear plastic jewel-case specular highlight & bevel border
            LinearGradient(
                colors: [Color.white.opacity(0.24), Color.clear, Color.white.opacity(0.08)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
            .allowsHitTesting(false)

            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .stroke(Color.white.opacity(isInDeck ? 0.38 : 0.34), lineWidth: 1)
        }
        .frame(width: width, height: height)
        .shadow(color: .black.opacity(0.65), radius: 4, x: 2, y: 3)
        .animation(.easeInOut(duration: 0.2), value: isInDeck)
    }
}

private struct ShelfCaseButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .offset(y: configuration.isPressed ? -3 : 0)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

private struct JCardSpineContent: View {
    let mixtape: Mixtape
    let height: CGFloat

    private let creamPaper = Color(red: 0.92, green: 0.89, blue: 0.81)

    var body: some View {
        VStack(spacing: 0) {
            // Top header: SIDE A / STEREO + colored mini-cassette band
            VStack(spacing: 2) {
                Text("SIDE A")
                    .font(.system(size: 7.5, weight: .heavy))
                    .foregroundStyle(Color(white: 0.15))
                Text("STEREO")
                    .font(.system(size: 5.5, weight: .semibold))
                    .tracking(0.4)
                    .foregroundStyle(Color(white: 0.35))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 4)
            .background(creamPaper)

            // Colored header band with tiny cassette icon
            ZStack {
                mixtape.spineColor
                MiniCassetteGlyph()
            }
            .frame(height: 18)

            // Top retro accent stripe
            mixtape.spineColor.opacity(0.55)
                .frame(height: 3)

            // Center cream strip with vertical mixtape title & flanking vertical red lines
            ZStack {
                creamPaper

                HStack {
                    Rectangle()
                        .fill(Color(red: 0.78, green: 0.22, blue: 0.16).opacity(0.8))
                        .frame(width: 1.5)
                    Spacer()
                    Rectangle()
                        .fill(Color(red: 0.78, green: 0.22, blue: 0.16).opacity(0.8))
                        .frame(width: 1.5)
                }
                .padding(.horizontal, 6)
                .padding(.vertical, 5)

                Text(mixtape.title)
                    .font(.system(size: 11.5, weight: .heavy, design: .rounded))
                    .tracking(0.4)
                    .foregroundStyle(Color(white: 0.12))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .fixedSize()
                    .rotationEffect(.degrees(90))
                    .frame(width: 24, height: max(90, height - 102))
            }
            .frame(maxHeight: .infinity)

            // Bottom retro accent stripe
            mixtape.spineColor.opacity(0.55)
                .frame(height: 3)

            // Colored footer band: C-60 / 60 MIN
            VStack(spacing: 0) {
                Text(mixtape.tapeCode)
                    .font(.system(size: 9, weight: .heavy, design: .monospaced))
                    .foregroundStyle(mixtape.spineTextColor)
                Text(mixtape.durationLabel)
                    .font(.system(size: 6, weight: .bold))
                    .foregroundStyle(mixtape.spineTextColor.opacity(0.85))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 4)
            .background(mixtape.spineColor)

            // Bottom cream tip with music note
            ZStack {
                creamPaper
                Image(systemName: "music.note")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(Color(white: 0.18))
            }
            .frame(height: 16)
        }
    }
}

private struct MiniCassetteGlyph: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 1.5)
            .fill(Color.black.opacity(0.45))
            .frame(width: 18, height: 10)
            .overlay(
                HStack(spacing: 4) {
                    Circle().fill(Color.white.opacity(0.8)).frame(width: 3, height: 3)
                    Circle().fill(Color.white.opacity(0.8)).frame(width: 3, height: 3)
                }
            )
    }
}

#Preview {
    MixtapeShelfView(
        mixtapes: Mixtape.mockLibrary,
        loadedMixtapeID: Mixtape.mockLibrary.first?.id,
        onSelect: { _ in }
    )
    .padding()
    .background(Color.black)
}
