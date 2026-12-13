import SwiftUI

struct ContentView: View {
    @State private var controller = DeckPlayerController()
    @Environment(\.scenePhase) private var scenePhase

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
                        controller.openAppleMusicPromptOrRefresh()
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
                        : "Demo mode: \(controller.library.count) mixtapes (tap ♪ to connect Apple Music)"
                )
                .font(.system(size: 11, weight: .regular))
                .foregroundStyle(Color.white.opacity(0.45))
                .padding(.bottom, 6)
            }
        }
        .task {
            await controller.checkAuthorizationAndLoadOnStartup()
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                Task {
                    await controller.refreshAuthorizationOnForeground()
                }
            }
        }
        .sheet(isPresented: $controller.showAuthPrompt) {
            AppleMusicAuthSheet(controller: controller)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
        }
    }
}

#Preview {
    ContentView()
        .preferredColorScheme(.dark)
}
