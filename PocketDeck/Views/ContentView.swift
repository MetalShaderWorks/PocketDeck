import SwiftUI

struct ContentView: View {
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
                HeaderView()
                    .padding(.horizontal, 16)
                    .padding(.top, 4)

                TapeDeckView()
                    .padding(.horizontal, 12)

                MixtapeShelfView()
                    .padding(.horizontal, 12)

                Text("Mac companion app: 5 mixtapes synced to Apple Music")
                    .font(.system(size: 11, weight: .regular))
                    .foregroundStyle(Color.white.opacity(0.45))
                    .padding(.bottom, 6)
            }
        }
    }
}

#Preview {
    ContentView()
        .preferredColorScheme(.dark)
}
