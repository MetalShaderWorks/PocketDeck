import SwiftUI

struct ContentView: View {
    @State private var controller = DeckPlayerController()

    var body: some View {
        ZStack {
            // Deep charcoal chassis background
            LinearGradient(
                colors: [
                    Color(red: 0.11, green: 0.11, blue: 0.12),
                    Color(red: 0.06, green: 0.06, blue: 0.07)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 12) {
                HeaderView(
                    subtitle: controller.statusSubtitle,
                    isConnected: controller.isAppleMusicConnected,
                    onMusicTap: {
                        Haptics.mechanicalClick()
                        Task {
                            await controller.loadLibrary()
                        }
                    }
                )
                .padding(.horizontal, 16)
                .padding(.top, 4)

                TapeDeckView(controller: controller)
                    .padding(.horizontal, 12)

                MixtapeShelfView(
                    mixtapes: controller.library,
                    loadedMixtapeID: controller.loadedMixtape?.id,
                    onSelect: { mixtape in
                        controller.insert(mixtape)
                    }
                )
                .padding(.horizontal, 12)

                Text(
                    controller.isAppleMusicConnected
                        ? "Apple Music library: \(controller.library.count) mixtapes ready"
                        : "Demo mode: \(controller.library.count) mixtapes (Apple Music active on device)"
                )
                .font(.system(size: 11, weight: .regular))
                .foregroundStyle(Color.white.opacity(0.45))
                .padding(.bottom, 6)
            }
        }
        .task {
            await controller.loadLibrary()
        }
    }
}

#Preview {
    ContentView()
        .preferredColorScheme(.dark)
}
