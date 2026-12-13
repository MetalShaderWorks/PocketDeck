import SwiftUI

struct HeaderView: View {
    var subtitle: String = "APPLE MUSIC TAPE PLAYER • MAC COMPANION SYNCED"
    var isConnected: Bool = true
    var onMusicTap: () -> Void = {}

    var body: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 3) {
                Text("POCKET DECK")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .tracking(1.2)
                    .foregroundStyle(Color.white.opacity(0.92))

                HStack(spacing: 6) {
                    Circle()
                        .fill(isConnected ? Color(red: 0.25, green: 0.85, blue: 0.45) : Color(red: 1.0, green: 0.68, blue: 0.22))
                        .frame(width: 6, height: 6)
                        .shadow(
                            color: (isConnected ? Color(red: 0.25, green: 0.85, blue: 0.45) : Color(red: 1.0, green: 0.68, blue: 0.22)).opacity(0.7),
                            radius: 3
                        )

                    Text(subtitle)
                        .font(.system(size: 9.5, weight: .medium))
                        .tracking(0.6)
                        .foregroundStyle(Color.white.opacity(0.55))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
            }

            Spacer()

            // Apple Music badge button
            Button(action: onMusicTap) {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color(white: 0.22), Color(white: 0.13)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 40, height: 40)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(Color.white.opacity(0.14), lineWidth: 1)
                    )
                    .overlay(
                        Image(systemName: "music.note")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(Color(red: 0.98, green: 0.24, blue: 0.36))
                    )
                    .shadow(color: .black.opacity(0.5), radius: 4, y: 2)
            }
            .buttonStyle(.plain)
        }
    }
}

#Preview {
    HeaderView()
        .padding()
        .background(Color.black)
}
