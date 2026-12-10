import SwiftUI

struct ShelfTapeItem: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let spineColor: Color
    let textColor: Color
    let isInDeck: Bool
}

struct MixtapeShelfView: View {
    private let sampleTapes: [ShelfTapeItem] = [
        ShelfTapeItem(
            title: "IN DECK",
            subtitle: "LATE NIGHT DRIVE",
            spineColor: Color.white.opacity(0.18),
            textColor: .white,
            isInDeck: true
        ),
        ShelfTapeItem(
            title: "SUNDAY COFFEE",
            subtitle: "INDIE FOLK",
            spineColor: Color(red: 0.56, green: 0.56, blue: 0.44),
            textColor: Color(red: 0.96, green: 0.94, blue: 0.86),
            isInDeck: false
        ),
        ShelfTapeItem(
            title: "90s SKATE TAPE",
            subtitle: "PUNK & ALT",
            spineColor: Color(red: 0.78, green: 0.22, blue: 0.18),
            textColor: .black,
            isInDeck: false
        ),
        ShelfTapeItem(
            title: "WORKOUT VOL. 4",
            subtitle: "HIGH ENERGY",
            spineColor: Color(red: 0.48, green: 0.24, blue: 0.72),
            textColor: .white,
            isInDeck: false
        ),
        ShelfTapeItem(
            title: "LO-FI STUDY MIX",
            subtitle: "CHILL BEATS",
            spineColor: Color(red: 0.58, green: 0.70, blue: 0.78),
            textColor: Color(red: 0.12, green: 0.16, blue: 0.20),
            isInDeck: false
        )
    ]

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

            // Shelf interior with cassette cases (expands to fill available vertical space)
            GeometryReader { geo in
                let caseHeight = max(176, geo.size.height - 20)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .bottom, spacing: 10) {
                        ForEach(sampleTapes) { tape in
                            CassetteCaseSpine(item: tape, height: caseHeight)
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.top, 14)
                    .padding(.bottom, 6)
                    .frame(minHeight: geo.size.height, alignment: .bottom)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(
                LinearGradient(
                    colors: [
                        Color(red: 0.15, green: 0.09, blue: 0.05),
                        Color(red: 0.22, green: 0.14, blue: 0.08)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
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

private struct CassetteCaseSpine: View {
    let item: ShelfTapeItem
    let height: CGFloat

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 5, style: .continuous)
                .fill(item.spineColor)
                .overlay(
                    RoundedRectangle(cornerRadius: 5, style: .continuous)
                        .stroke(Color.white.opacity(item.isInDeck ? 0.35 : 0.22), lineWidth: 1)
                )

            if item.isInDeck {
                // Clear empty case with orange "IN DECK" band
                VStack(spacing: 12) {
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
            } else {
                // Spine title + mini music badge
                VStack {
                    Spacer()
                    Text(item.title)
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .tracking(0.5)
                        .foregroundStyle(item.textColor)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                        .fixedSize()
                        .rotationEffect(.degrees(90))
                        .frame(width: 24, height: max(120, height - 46))
                    Spacer()
                    Image(systemName: "music.note")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(item.textColor.opacity(0.85))
                        .padding(.bottom, 8)
                }
                .frame(width: 44)
            }
        }
        .frame(width: 44, height: height)
        .clipped()
        .shadow(color: .black.opacity(0.55), radius: 4, x: 2, y: 3)
    }
}

#Preview {
    MixtapeShelfView()
        .padding()
        .background(Color.black)
}
