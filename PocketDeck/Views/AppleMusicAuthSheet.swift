import MusicKit
import SwiftUI
import UIKit

struct AppleMusicAuthSheet: View {
    @Bindable var controller: DeckPlayerController
    @Environment(\.openURL) private var openURL

    private var isDeniedOrRestricted: Bool {
        controller.authorizationStatus == .denied || controller.authorizationStatus == .restricted
    }

    private var statusBadgeText: String {
        switch controller.authorizationStatus {
        case .notDetermined:
            return "NOT CONNECTED"
        case .denied:
            return "PERMISSION DENIED"
        case .restricted:
            return "RESTRICTED"
        case .authorized:
            return "CONNECTED"
        @unknown default:
            return "NOT AUTHORIZED"
        }
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(white: 0.14), Color(white: 0.08)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 18) {
                // Apple Music badge icon
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color(white: 0.24), Color(white: 0.14)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 58, height: 58)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(Color.white.opacity(0.16), lineWidth: 1)
                    )
                    .overlay(
                        Image(systemName: "music.note")
                            .font(.system(size: 26, weight: .semibold))
                            .foregroundStyle(Color(red: 0.98, green: 0.24, blue: 0.36))
                    )
                    .shadow(color: .black.opacity(0.5), radius: 6, y: 3)

                // Status pill
                HStack(spacing: 6) {
                    Circle()
                        .fill(Color(red: 1.0, green: 0.65, blue: 0.20))
                        .frame(width: 6, height: 6)
                    Text(statusBadgeText)
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .tracking(0.8)
                        .foregroundStyle(Color(red: 1.0, green: 0.72, blue: 0.30))
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Color.black.opacity(0.45))
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .stroke(Color(red: 1.0, green: 0.65, blue: 0.20).opacity(0.35), lineWidth: 1)
                )

                VStack(spacing: 8) {
                    Text("Apple Music Not Authorized")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)

                    Text("PocketDeck needs access to your Apple Music library to load your playlists as cassette mixtapes and play them in the tape deck.")
                        .font(.system(size: 13.5))
                        .foregroundStyle(Color.white.opacity(0.72))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 10)
                }

                VStack(spacing: 10) {
                    if isDeniedOrRestricted {
                        Button {
                            Haptics.mechanicalClick()
                            if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
                                openURL(settingsURL)
                            }
                        } label: {
                            Label("Open iOS Settings", systemImage: "gearshape.fill")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(.black)
                                .frame(maxWidth: .infinity)
                                .frame(height: 46)
                                .background(Color(red: 1.0, green: 0.68, blue: 0.24))
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                    } else {
                        Button {
                            Haptics.mechanicalClick()
                            Task {
                                await controller.requestAppleMusicAccess()
                            }
                        } label: {
                            HStack(spacing: 8) {
                                if controller.isRequestingAuth {
                                    ProgressView()
                                        .tint(.black)
                                } else {
                                    Image(systemName: "music.note.list")
                                }
                                Text(controller.isRequestingAuth ? "Requesting Access..." : "Connect Apple Music")
                            }
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(.black)
                            .frame(maxWidth: .infinity)
                            .frame(height: 46)
                            .background(Color(red: 1.0, green: 0.68, blue: 0.24))
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                        .disabled(controller.isRequestingAuth)
                    }

                    Button {
                        Haptics.mechanicalClick()
                        controller.continueInDemoMode()
                    } label: {
                        Text("Continue in Demo Mode")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(Color.white.opacity(0.82))
                            .frame(maxWidth: .infinity)
                            .frame(height: 42)
                            .background(Color.white.opacity(0.08))
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .stroke(Color.white.opacity(0.14), lineWidth: 1)
                            )
                    }
                }
                .padding(.top, 4)
            }
            .padding(22)
        }
    }
}

#Preview {
    AppleMusicAuthSheet(controller: DeckPlayerController())
}
