import SwiftUI

struct ClearCassetteView: View {
    var title: String = "LATE NIGHT DRIVE"
    var subtitle: String = "SIDE A • SYNTH & CHILL • 60 MIN"
    var accentColor: Color = Color(red: 0.85, green: 0.43, blue: 0.16)
    var progress: Double = 0.2
    var leftReelAngle: Double = 0
    var rightReelAngle: Double = 0

    var body: some View {
        ZStack {
            // Deep recessed deck bay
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

            // Translucent smoked-clear cassette shell
            GeometryReader { geo in
                let w = geo.size.width
                let h = geo.size.height

                ZStack {
                    // 1. Smoked translucent plastic body
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(white: 0.22).opacity(0.68),
                                    Color(white: 0.12).opacity(0.78),
                                    Color(white: 0.17).opacity(0.72)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )

                    // 2. Internal molded plastic ribs & tape pancakes (visible through clear shell)
                    InternalShellMechanicsView(
                        width: w,
                        height: h,
                        progress: progress,
                        leftAngle: leftReelAngle,
                        rightAngle: rightReelAngle
                    )

                    // 3. Paper label with center tape window cutout
                    CassettePaperLabel(
                        title: title,
                        subtitle: subtitle,
                        accentColor: accentColor,
                        progress: progress,
                        leftAngle: leftReelAngle,
                        rightAngle: rightReelAngle
                    )
                    .padding(.horizontal, 16)
                    .padding(.top, 14)
                    .padding(.bottom, 34)

                    // 4. Bottom trapezoidal head-access bridge
                    VStack {
                        Spacer()
                        BottomCassetteBridge()
                    }

                    // 5. Outer plastic rim, corner screws & inner bevel
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .stroke(
                            LinearGradient(
                                colors: [Color.white.opacity(0.38), Color.white.opacity(0.12), Color.white.opacity(0.25)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.4
                        )

                    // 4 Corner cassette screws
                    VStack {
                        HStack {
                            CassetteScrew()
                            Spacer()
                            CassetteScrew()
                        }
                        Spacer()
                        HStack {
                            CassetteScrew()
                            Spacer()
                            CassetteScrew()
                        }
                    }
                    .padding(7)

                    // 6. Top diagonal specular plastic glare
                    LinearGradient(
                        stops: [
                            .init(color: Color.white.opacity(0.20), location: 0.0),
                            .init(color: Color.white.opacity(0.06), location: 0.35),
                            .init(color: Color.clear, location: 0.52),
                            .init(color: Color.white.opacity(0.04), location: 1.0)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .allowsHitTesting(false)
                }
            }
            .padding(9)
        }
        .frame(height: 198)
    }
}

// MARK: - Internal Shell Mechanics & Wound Tape Pancakes

private struct InternalShellMechanicsView: View {
    let width: CGFloat
    let height: CGFloat
    let progress: Double
    let leftAngle: Double
    let rightAngle: Double

    var body: some View {
        let clamped = min(1, max(0, progress))
        let leftRadius = 50.0 - (14.0 * clamped)
        let rightRadius = 36.0 + (14.0 * clamped)

        ZStack {
            // Subtle molded internal wall frame
            RoundedRectangle(cornerRadius: 5, style: .continuous)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
                .padding(11)

            // Wound magnetic tape pancakes behind the label (visible through translucent edges)
            ZStack {
                TapePancakeView(outerRadius: leftRadius, angle: leftAngle)
                    .offset(x: -50)
                TapePancakeView(outerRadius: rightRadius, angle: rightAngle)
                    .offset(x: 50)
            }
            .offset(y: -10)

            // Bottom-left & bottom-right guide rollers + tape ribbon path
            VStack {
                Spacer()
                HStack {
                    GuideRoller()
                    Spacer()
                    GuideRoller()
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 16)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

private struct TapePancakeView: View {
    let outerRadius: CGFloat
    let angle: Double

    var body: some View {
        ZStack {
            // Dark brown wound magnetic tape
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color(red: 0.14, green: 0.09, blue: 0.06),
                            Color(red: 0.25, green: 0.17, blue: 0.11),
                            Color(red: 0.16, green: 0.10, blue: 0.07),
                            Color(red: 0.22, green: 0.14, blue: 0.09)
                        ],
                        center: .center,
                        startRadius: 16,
                        endRadius: outerRadius
                    )
                )
                .frame(width: outerRadius * 2, height: outerRadius * 2)

            // Subtle concentric tape winding grooves
            ForEach([0.62, 0.76, 0.88], id: \.self) { scale in
                Circle()
                    .stroke(Color.black.opacity(0.32), lineWidth: 0.8)
                    .frame(width: outerRadius * 2 * scale, height: outerRadius * 2 * scale)
            }

            // Outer clear-plastic spool flange ring
            Circle()
                .stroke(Color.white.opacity(0.16), lineWidth: 1)
                .frame(width: outerRadius * 2 - 2, height: outerRadius * 2 - 2)
        }
        .rotationEffect(.degrees(angle))
    }
}

private struct GuideRoller: View {
    var body: some View {
        ZStack {
            Circle()
                .fill(Color(white: 0.55).opacity(0.6))
                .frame(width: 14, height: 14)
            Circle()
                .stroke(Color.white.opacity(0.45), lineWidth: 1)
                .frame(width: 14, height: 14)
            Circle()
                .fill(Color(white: 0.18))
                .frame(width: 5, height: 5)
        }
    }
}

// MARK: - Paper Label & Center Window

private struct CassettePaperLabel: View {
    let title: String
    let subtitle: String
    let accentColor: Color
    let progress: Double
    let leftAngle: Double
    let rightAngle: Double

    var body: some View {
        ZStack {
            // Aged cream paper base
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.94, green: 0.91, blue: 0.83),
                            Color(red: 0.89, green: 0.85, blue: 0.76)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .stroke(Color.black.opacity(0.28), lineWidth: 0.8)
                )
                .shadow(color: .black.opacity(0.35), radius: 2, y: 1)

            VStack(spacing: 0) {
                // Playlist title (multiply-blended into paper)
                Text(title)
                    .font(.system(size: 16, weight: .heavy, design: .rounded))
                    .italic()
                    .tracking(0.8)
                    .foregroundStyle(Color(red: 0.13, green: 0.13, blue: 0.14).opacity(0.9))
                    .blendMode(.multiply)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .padding(.top, 8)
                    .padding(.horizontal, 12)

                Spacer(minLength: 4)

                // Retro tri-color stripes harmonized with mixtape theme + center window
                ZStack {
                    VStack(spacing: 0) {
                        accentColor.frame(height: 8)
                        accentColor.opacity(0.72).frame(height: 8)
                        Color(red: 0.92, green: 0.78, blue: 0.48).opacity(0.85).frame(height: 8)
                    }
                    .blendMode(.multiply)

                    // Recessed dark window with reels, cogs & measurement ticks
                    CenterTapeWindow(
                        progress: progress,
                        leftAngle: leftAngle,
                        rightAngle: rightAngle
                    )
                    .padding(.horizontal, 26)
                }

                Spacer(minLength: 4)

                // Bottom label metadata
                Text(subtitle)
                    .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                    .tracking(0.5)
                    .foregroundStyle(Color(red: 0.22, green: 0.20, blue: 0.19).opacity(0.85))
                    .blendMode(.multiply)
                    .lineLimit(1)
                    .padding(.bottom, 7)
                    .padding(.horizontal, 10)
            }

            // Subtle paper-grain texture overlay for cohesive print look
            PaperGrainOverlay()
                .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                .allowsHitTesting(false)
        }
    }
}

private struct PaperGrainOverlay: View {
    var body: some View {
        Canvas { context, size in
            let step: CGFloat = 6
            var y: CGFloat = 0
            while y < size.height {
                var x: CGFloat = 0
                while x < size.width {
                    let seed = Int(x * 13 + y * 31) % 7
                    if seed == 0 {
                        context.fill(
                            Path(CGRect(x: x, y: y, width: 1.5, height: 1.5)),
                            with: .color(Color.black.opacity(0.035))
                        )
                    } else if seed == 3 {
                        context.fill(
                            Path(CGRect(x: x, y: y, width: 1, height: 1)),
                            with: .color(Color.white.opacity(0.05))
                        )
                    }
                    x += step
                }
                y += step
            }
        }
    }
}

private struct CenterTapeWindow: View {
    let progress: Double
    let leftAngle: Double
    let rightAngle: Double

    var body: some View {
        let clamped = min(1, max(0, progress))
        let leftRadius = 35.0 - (9.0 * clamped)
        let rightRadius = 26.0 + (9.0 * clamped)

        ZStack {
            // Smoked window recess
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color(white: 0.08).opacity(0.90))
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(Color.black.opacity(0.75), lineWidth: 2)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 19, style: .continuous)
                        .stroke(Color.white.opacity(0.18), lineWidth: 0.8)
                        .padding(1)
                )

            // Visible tape pancakes peeking into the center window (concentric with cogs)
            ZStack {
                TapePancakeView(outerRadius: leftRadius, angle: leftAngle)
                    .offset(x: -50)
                TapePancakeView(outerRadius: rightRadius, angle: rightAngle)
                    .offset(x: 50)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .clipShape(RoundedRectangle(cornerRadius: 19, style: .continuous))

            // Center tape-level measurement ticks
            ZStack {
                Rectangle()
                    .fill(Color.white.opacity(0.28))
                    .frame(width: 56, height: 1)

                HStack(spacing: 7) {
                    ForEach(0..<7, id: \.self) { index in
                        Rectangle()
                            .fill(Color.white.opacity(index == 3 ? 0.55 : 0.30))
                            .frame(width: 1, height: index == 3 ? 12 : 7)
                    }
                }
            }

            // Prominent 6-tooth drive cogs (exact same ±50 x-offset)
            ZStack {
                ProminentReelCog(angle: leftAngle)
                    .offset(x: -50)
                ProminentReelCog(angle: rightAngle)
                    .offset(x: 50)
            }
        }
        .frame(height: 44)
    }
}

private struct ProminentReelCog: View {
    let angle: Double

    var body: some View {
        ZStack {
            // Outer white/silver hub ring
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color(white: 0.88), Color(white: 0.65)],
                        center: .center,
                        startRadius: 6,
                        endRadius: 15
                    )
                )
                .frame(width: 28, height: 28)
                .overlay(
                    Circle()
                        .stroke(Color.black.opacity(0.55), lineWidth: 1)
                )

            // Dark inner hub well
            Circle()
                .fill(Color(white: 0.10))
                .frame(width: 18, height: 18)

            // 6 prominent inward-pointing drive teeth
            ForEach(0..<6, id: \.self) { idx in
                RoundedRectangle(cornerRadius: 0.8)
                    .fill(Color(white: 0.92))
                    .frame(width: 2.6, height: 5.5)
                    .offset(y: -7)
                    .rotationEffect(.degrees(Double(idx) * 60))
            }

            // Subtle amber/orange inner accent ring (matches mockup cog detail)
            Circle()
                .stroke(Color(red: 0.90, green: 0.45, blue: 0.18).opacity(0.75), lineWidth: 1.2)
                .frame(width: 21, height: 21)

            // Center spindle hole
            Circle()
                .fill(Color(white: 0.05))
                .frame(width: 8, height: 8)
                .overlay(
                    Circle()
                        .stroke(Color.white.opacity(0.3), lineWidth: 0.6)
                )
        }
        .rotationEffect(.degrees(angle))
        .shadow(color: .black.opacity(0.6), radius: 2, y: 1)
    }
}

// MARK: - Bottom Cassette Bridge & Screws

private struct BottomCassetteBridge: View {
    var body: some View {
        ZStack {
            // Trapezoidal lower housing
            CassetteTrapezoidShape()
                .fill(
                    LinearGradient(
                        colors: [Color(white: 0.20).opacity(0.85), Color(white: 0.12).opacity(0.92)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .overlay(
                    CassetteTrapezoidShape()
                        .stroke(Color.white.opacity(0.20), lineWidth: 1)
                )
                .frame(width: 188, height: 24)

            // Alignment holes, capstan cutouts & center screw
            HStack(spacing: 18) {
                Circle()
                    .fill(Color(white: 0.06))
                    .frame(width: 8, height: 8)
                    .overlay(Circle().stroke(Color.white.opacity(0.22), lineWidth: 0.8))

                RoundedRectangle(cornerRadius: 2)
                    .fill(Color(white: 0.06))
                    .frame(width: 14, height: 9)
                    .overlay(RoundedRectangle(cornerRadius: 2).stroke(Color.white.opacity(0.18), lineWidth: 0.6))

                CassetteScrew()

                RoundedRectangle(cornerRadius: 2)
                    .fill(Color(white: 0.06))
                    .frame(width: 14, height: 9)
                    .overlay(RoundedRectangle(cornerRadius: 2).stroke(Color.white.opacity(0.18), lineWidth: 0.6))

                Circle()
                    .fill(Color(white: 0.06))
                    .frame(width: 8, height: 8)
                    .overlay(Circle().stroke(Color.white.opacity(0.22), lineWidth: 0.8))
            }
            .offset(y: 2)
        }
        .padding(.bottom, 2)
    }
}

private struct CassetteTrapezoidShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let inset: CGFloat = 14
        path.move(to: CGPoint(x: rect.minX + inset, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - inset, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

private struct CassetteScrew: View {
    var body: some View {
        Circle()
            .fill(
                LinearGradient(
                    colors: [Color(white: 0.55), Color(white: 0.28)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .frame(width: 7, height: 7)
            .overlay(
                Rectangle()
                    .fill(Color.black.opacity(0.75))
                    .frame(width: 4, height: 0.9)
                    .rotationEffect(.degrees(-35))
            )
    }
}

#Preview {
    ClearCassetteView()
        .padding()
        .background(Color.black)
}
