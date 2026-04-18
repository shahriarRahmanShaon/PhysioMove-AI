import Foundation
import TemplateDomain

#if canImport(AVFoundation)
import AVFoundation
#endif

/// Orchestrates a single guided session: pose provider -> alignment check ->
/// analyzer -> assessment. The UI only subscribes to `snapshots` and triggers
/// `start()` / `stop()`.
@MainActor
public final class ExerciseSessionEngine: ObservableObject {
    @Published public private(set) var snapshot: SessionFrameSnapshot
    @Published public private(set) var finalResult: AssessmentResult?
    @Published public private(set) var isUsingCamera: Bool = false
    @Published public private(set) var isUsingFallback: Bool = false

    private let metadata: ExerciseMetadata
    private let analyzer: ExerciseAnalyzer
    private let alignment: AlignmentCheck
    private let assessment: AssessmentEngine
    private let provider: PoseProvider

    private var consumeTask: Task<Void, Never>?
    private var alignedFramesInRow: Int = 0
    private let alignmentFramesRequired: Int = 15
    private var state: SessionState = .idle

    public init(
        metadata: ExerciseMetadata,
        analyzer: ExerciseAnalyzer,
        provider: PoseProvider,
        assessment: AssessmentEngine = RuleBasedAssessmentEngine(),
        alignment: AlignmentCheck = AlignmentCheck()
    ) {
        self.metadata = metadata
        self.analyzer = analyzer
        self.provider = provider
        self.assessment = assessment
        self.alignment = alignment
        self.snapshot = SessionFrameSnapshot(
            state: .idle,
            pose: nil,
            frame: nil,
            completedReps: 0,
            targetReps: metadata.targetReps,
            alignmentOK: false,
            alignmentHint: "Stand where your whole body is in frame."
        )
    }

#if canImport(AVFoundation) && (os(iOS) || os(visionOS) || os(macOS))
    /// Exposes the underlying `AVCaptureSession` if the Vision provider is
    /// running a live camera. Returns `nil` when simulated.
    public var captureSessionForPreview: AVCaptureSession? {
        (provider as? VisionPoseProvider)?.captureSessionForPreview
    }

    public var previewIsMirrored: Bool {
        (provider as? VisionPoseProvider)?.previewIsMirrored ?? false
    }
#endif

    public func start() async {
        guard state == .idle || state == .aborted || state == .completed else { return }
        analyzer.reset()
        alignedFramesInRow = 0
        finalResult = nil
        state = .aligning
        updateSnapshot(pose: nil, frame: nil, alignmentOK: false, hint: "Stand where your whole body is in frame.")

        do {
            try await provider.start()
        } catch {
            isUsingFallback = true
            updateSnapshot(
                pose: nil,
                frame: nil,
                alignmentOK: false,
                hint: "Camera unavailable. Running in simulated mode."
            )
        }

        if let vision = provider as? VisionPoseProvider {
            isUsingCamera = vision.hasLiveCamera
            isUsingFallback = vision.didFallback
        } else {
            isUsingCamera = false
            isUsingFallback = true
        }

        consumeTask = Task { [weak self] in
            guard let self else { return }
            for await pose in self.provider.poseStream {
                await self.consume(pose: pose)
                if self.state == .completed || self.state == .aborted { break }
            }
        }
    }

    public func stop() {
        consumeTask?.cancel()
        consumeTask = nil
        provider.stop()
        if state == .running {
            finalizeSession()
        } else {
            state = .aborted
        }
    }

    private func consume(pose: BodyPose) async {
        switch state {
        case .idle, .aborted, .completed: return

        case .aligning:
            let result = alignment.evaluate(pose)
            if result.isAligned {
                alignedFramesInRow += 1
            } else {
                alignedFramesInRow = 0
            }
            let aligned = alignedFramesInRow >= alignmentFramesRequired
            if aligned {
                state = .running
                analyzer.reset()
                let frame = analyzer.process(pose: pose)
                updateSnapshot(pose: pose, frame: frame, alignmentOK: true, hint: nil)
            } else {
                updateSnapshot(pose: pose, frame: nil, alignmentOK: false, hint: result.hint)
            }

        case .running:
            let frame = analyzer.process(pose: pose)
            updateSnapshot(pose: pose, frame: frame, alignmentOK: true, hint: frame.guidance)
            if frame.repCount >= metadata.targetReps {
                finalizeSession()
            }
        }
    }

    private func finalizeSession() {
        state = .completed
        provider.stop()
        consumeTask?.cancel()
        consumeTask = nil
        let analysis = analyzer.finalize()
        let result = assessment.assess(analysis, metadata: metadata)
        finalResult = result
        snapshot = SessionFrameSnapshot(
            state: .completed,
            pose: snapshot.pose,
            frame: snapshot.frame,
            completedReps: analysis.completedReps,
            targetReps: metadata.targetReps,
            alignmentOK: true,
            alignmentHint: nil
        )
    }

    private func updateSnapshot(
        pose: BodyPose?,
        frame: ExerciseFrameResult?,
        alignmentOK: Bool,
        hint: String?
    ) {
        snapshot = SessionFrameSnapshot(
            state: state,
            pose: pose,
            frame: frame,
            completedReps: frame?.repCount ?? snapshot.completedReps,
            targetReps: metadata.targetReps,
            alignmentOK: alignmentOK,
            alignmentHint: hint
        )
    }
}
