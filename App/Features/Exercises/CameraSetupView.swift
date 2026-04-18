import SwiftUI
import TemplateData
import TemplateDomain

/// Shows the camera alignment overlay before a session begins. Uses a
/// simulated countdown in the MVP; once the real camera feed is bundled, it
/// switches automatically via the `ExerciseSessionEngine`.
struct CameraSetupView: View {
    let metadata: ExerciseMetadata

    @EnvironmentObject private var coordinator: AppCoordinator
    @State private var countdown: Int = 3
    @State private var countdownTask: Task<Void, Never>?

    var body: some View {
        ZStack {
            AppTheme.background.ignoresSafeArea()

            VStack(spacing: 20) {
                Text("Get framed")
                    .font(.title.bold())
                Text("Step back so your whole body fits inside the box.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)

                alignmentBox

                Spacer()
            }
            .padding(.top, 20)
        }
        .navigationTitle("Setup")
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 8) {
                if countdown > 0 {
                    Text("Starting in \(countdown)…")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }
                Button {
                    startSession()
                } label: {
                    Text(countdown > 0 ? "Start now" : "Start")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(AppTheme.accent, in: RoundedRectangle(cornerRadius: 14))
                        .foregroundStyle(.white)
                }
                .buttonStyle(.plain)
            }
            .padding()
            .background(.ultraThinMaterial)
        }
        .onAppear(perform: startCountdown)
        .onDisappear { countdownTask?.cancel() }
    }

    private var alignmentBox: some View {
        GeometryReader { geometry in
            let boxWidth = geometry.size.width * 0.72
            let boxHeight = geometry.size.height * 0.8
            ZStack {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(
                        AppTheme.accent.opacity(0.85),
                        style: StrokeStyle(lineWidth: 3, dash: [10, 8])
                    )
                    .frame(width: boxWidth, height: boxHeight)

                VStack(spacing: 6) {
                    Image(systemName: "figure.stand")
                        .font(.system(size: 70))
                        .foregroundStyle(AppTheme.accent.opacity(0.6))
                    Text("Stand here")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .frame(maxHeight: 420)
        .padding(.horizontal, 24)
    }

    private func startCountdown() {
        countdownTask?.cancel()
        countdown = 3
        countdownTask = Task { @MainActor in
            for i in stride(from: 3, through: 1, by: -1) {
                countdown = i
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                if Task.isCancelled { return }
            }
            countdown = 0
            startSession()
        }
    }

    private func startSession() {
        countdownTask?.cancel()
        coordinator.push(.session(metadata.id))
    }
}
