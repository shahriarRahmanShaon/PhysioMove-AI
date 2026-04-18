import SwiftUI

struct SplashView: View {
    var onFinished: () -> Void

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.08, green: 0.30, blue: 0.58),
                    Color(red: 0.16, green: 0.55, blue: 0.62),
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            VStack(spacing: 20) {
                Image(systemName: "figure.mind.and.body")
                    .font(.system(size: 82))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(.white)
                Text("PhysioMove AI")
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)
                Text("On-device movement insight")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.85))
                ProgressView()
                    .tint(.white)
                    .padding(.top, 8)
            }
        }
        .task {
            try? await Task.sleep(nanoseconds: 1_200_000_000)
            onFinished()
        }
    }
}
