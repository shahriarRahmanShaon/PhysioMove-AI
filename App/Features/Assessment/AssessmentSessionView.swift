import SwiftUI
import TemplateData
import TemplateDomain

#if canImport(AVFoundation)
import AVFoundation
#endif

struct AssessmentSessionView: View {
    let metadata: ExerciseMetadata

    @EnvironmentObject private var appController: AppController
    @EnvironmentObject private var coordinator: AppCoordinator

    @StateObject private var viewModel = AssessmentSessionViewModel()
    @State private var showAbortConfirmation = false

    var body: some View {
        ZStack {
            AppTheme.background.ignoresSafeArea()

            if let snapshot = viewModel.snapshot {
                VStack(spacing: 20) {
                    skeletonPreview(snapshot: snapshot)
                        .frame(maxHeight: .infinity)

                    statusPanel(snapshot: snapshot)
                        .padding()
                        .background(AppTheme.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .padding(.horizontal)
                }
                .padding(.vertical)
            } else {
                ProgressView("Preparing…")
            }
        }
        .navigationTitle(metadata.title)
#if os(iOS) || os(visionOS)
        .navigationBarBackButtonHidden(true)
#endif
        .toolbar {
#if os(iOS) || os(visionOS)
            ToolbarItem(placement: .topBarLeading) {
                Button("Cancel") { showAbortConfirmation = true }
            }
#else
            ToolbarItem {
                Button("Cancel") { showAbortConfirmation = true }
            }
#endif
        }
        .onAppear {
            viewModel.configure(
                appController: appController,
                metadata: metadata
            )
            Task { await viewModel.start() }
        }
        .onDisappear { viewModel.stop() }
        .confirmationDialog(
            "End session?",
            isPresented: $showAbortConfirmation,
            titleVisibility: .visible
        ) {
            Button("End", role: .destructive) {
                viewModel.stop()
                coordinator.pop()
            }
            Button("Keep going", role: .cancel) {}
        }
        .sheet(item: $viewModel.completion) { completion in
            SessionCompletionView(
                result: completion.result,
                metadata: metadata,
                onContinue: {
                    viewModel.completion = nil
                    Task {
                        await viewModel.restart()
                    }
                },
                onBackToList: {
                    viewModel.completion = nil
                    coordinator.popToRoot()
                }
            )
#if os(iOS) || os(visionOS)
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
#endif
            .interactiveDismissDisabled(true)
        }
    }

    private func skeletonPreview(snapshot: SessionFrameSnapshot) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(Color.black)

#if canImport(AVFoundation) && (os(iOS) || os(visionOS) || os(macOS))
            if let session = viewModel.captureSession {
                CameraPreviewView(session: session)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            } else if viewModel.isUsingFallback {
                simulatedBackdrop
            }
#else
            simulatedBackdrop
#endif

            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(
                    snapshot.alignmentOK ? Color.green.opacity(0.8) : AppTheme.accent.opacity(0.6),
                    style: StrokeStyle(lineWidth: 3, dash: snapshot.alignmentOK ? [] : [10, 8])
                )

            // Dashed framing guide so the user knows where to stand.
            GeometryReader { geo in
                let insetX = geo.size.width * 0.14
                let insetY = geo.size.height * 0.08
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(
                        Color.white.opacity(0.55),
                        style: StrokeStyle(lineWidth: 2, dash: [6, 6])
                    )
                    .frame(
                        width: geo.size.width - insetX * 2,
                        height: geo.size.height - insetY * 2
                    )
                    .position(x: geo.size.width / 2, y: geo.size.height / 2)
            }

            if let pose = snapshot.pose {
                PoseSkeletonView(pose: pose, highlightTint: metadata.region.tint)
                    .padding(20)
            } else {
                ProgressView().tint(.white)
            }

            VStack {
                HStack(spacing: 8) {
                    Label(
                        snapshot.alignmentOK ? "Aligned" : "Aligning…",
                        systemImage: snapshot.alignmentOK ? "checkmark.circle.fill" : "viewfinder"
                    )
                    .font(.caption.bold())
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(.ultraThinMaterial, in: Capsule())

                    if viewModel.isUsingFallback {
                        Label("Simulated", systemImage: "waveform")
                            .font(.caption.bold())
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Color.orange.opacity(0.85), in: Capsule())
                            .foregroundStyle(.white)
                    }
                    Spacer()
                }
                Spacer()
                if let hint = snapshot.alignmentHint {
                    Text(hint)
                        .font(.subheadline)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(.ultraThinMaterial, in: Capsule())
                        .foregroundStyle(.white)
                }
            }
            .padding(14)
        }
        .padding(.horizontal)
    }

    private var simulatedBackdrop: some View {
        LinearGradient(
            colors: [Color.black, Color(white: 0.08)],
            startPoint: .top,
            endPoint: .bottom
        )
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private func statusPanel(snapshot: SessionFrameSnapshot) -> some View {
        VStack(spacing: 16) {
            HStack(spacing: 20) {
                RepProgressRing(
                    count: snapshot.completedReps,
                    target: snapshot.targetReps,
                    tint: metadata.region.tint
                )

                VStack(alignment: .leading, spacing: 6) {
                    Text("Phase")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(phaseLabel(snapshot.frame?.phase))
                        .font(.headline)
                    if let angle = snapshot.frame?.primaryAngleDegrees {
                        Text("\(Int(angle))° angle")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()
            }

            if let issues = snapshot.frame?.liveIssues, !issues.isEmpty {
                IssueStrip(issues: issues)
            }
        }
    }

    private func phaseLabel(_ phase: RepPhase?) -> String {
        guard let phase else { return "Waiting…" }
        switch phase {
        case .idle: return "Get ready"
        case .preparing: return "Preparing"
        case .top: return "Top"
        case .descending: return "Descending"
        case .bottom: return "Bottom"
        case .ascending: return "Ascending"
        }
    }
}

private struct RepProgressRing: View {
    let count: Int
    let target: Int
    let tint: Color

    private var progress: Double {
        guard target > 0 else { return 0 }
        return min(1, Double(count) / Double(target))
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(tint.opacity(0.2), lineWidth: 10)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(tint, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeOut(duration: 0.3), value: progress)
            VStack(spacing: 0) {
                Text("\(count)")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(tint)
                Text("of \(target)")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(width: 90, height: 90)
    }
}

private struct IssueStrip: View {
    let issues: [QualityIssue]

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(issues, id: \.self) { issue in
                    Label(label(for: issue), systemImage: "exclamationmark.triangle")
                        .font(.caption.bold())
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color.orange.opacity(0.15), in: Capsule())
                        .foregroundStyle(.orange)
                }
            }
        }
    }

    private func label(for issue: QualityIssue) -> String {
        switch issue {
        case .insufficientDepth: return "Go deeper"
        case .excessiveLean: return "Too much lean"
        case .asymmetry: return "Asymmetry"
        case .unstableBalance: return "Unstable"
        case .tooFast: return "Too fast"
        case .tooSlow: return "Too slow"
        case .outOfFrame: return "Out of frame"
        case .lowConfidence: return "Can't see clearly"
        }
    }
}
