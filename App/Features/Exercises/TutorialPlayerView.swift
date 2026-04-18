import SwiftUI
import TemplateDomain

/// Placeholder for an exercise tutorial video / GIF. When media is bundled,
/// the video/gif name from metadata gets resolved here. In the MVP we show
/// an animated SF Symbol preview so the UX flow is end-to-end runnable.
struct TutorialPlayerView: View {
    let metadata: ExerciseMetadata

    @EnvironmentObject private var coordinator: AppCoordinator
    @State private var isAnimating = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                preview

                VStack(alignment: .leading, spacing: 10) {
                    Text("How it goes").font(.headline)
                    Text(metadata.longDescription)
                        .font(.body)
                        .foregroundStyle(.secondary)
                }

                Spacer(minLength: 40)
            }
            .padding()
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle("Tutorial")
        .onAppear { isAnimating = true }
        .safeAreaInset(edge: .bottom) {
            Button {
                coordinator.push(.setup(metadata.id))
            } label: {
                Text("I'm ready")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(AppTheme.accent, in: RoundedRectangle(cornerRadius: 14))
                    .foregroundStyle(.white)
            }
            .buttonStyle(.plain)
            .padding()
            .background(.ultraThinMaterial)
        }
    }

    private var preview: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(metadata.region.tint.opacity(0.2))
            Image(systemName: metadata.symbolName)
                .font(.system(size: 100))
                .foregroundStyle(metadata.region.tint)
                .scaleEffect(isAnimating ? 1.08 : 0.92)
                .animation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true), value: isAnimating)
        }
        .frame(height: 280)
    }
}
