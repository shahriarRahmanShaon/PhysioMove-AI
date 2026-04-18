import Foundation

/// Reusable scaffolding for rule-based analyzers. Each concrete exercise
/// subclasses this to supply:
///   - an `ExerciseMetadata`
///   - a `RepThresholds`
///   - `computePrimaryAngle(from:)` returning the current signal degrees
///   - `qualityIssues(pose:angle:)` returning live issues
///
/// This keeps per-exercise files tiny while still giving each one full
/// control over math and state when needed.
open class RuleBasedAnalyzerBase: ExerciseAnalyzer {
    public let metadata: ExerciseMetadata
    public var exerciseID: ExerciseID { metadata.id }

    private let thresholds: RepThresholds
    private let stateMachine: RepStateMachine
    private var smoother = AngleSmoother(alpha: 0.35)
    private var reps: [RepEvent] = []
    private var romLabel: String
    private var minAngle: Double = .infinity
    private var maxAngle: Double = -.infinity
    private var firstTimestamp: TimeInterval?
    private var lastTimestamp: TimeInterval?

    public init(metadata: ExerciseMetadata, thresholds: RepThresholds, romLabel: String) {
        self.metadata = metadata
        self.thresholds = thresholds
        self.stateMachine = RepStateMachine(thresholds: thresholds)
        self.romLabel = romLabel
    }

    // MARK: - Subclass overrides

    /// Compute the primary scalar angle for this exercise. Return `nil` when
    /// the pose is insufficient (low confidence, missing joints, etc.).
    open func computePrimaryAngle(from pose: BodyPose) -> Double? {
        fatalError("Subclasses must override computePrimaryAngle(from:)")
    }

    /// Emit any live quality issues visible in this frame.
    open func qualityIssues(pose: BodyPose, angle: Double) -> [QualityIssue] { [] }

    /// Optional contextual guidance string for the current frame.
    open func guidance(
        pose: BodyPose,
        angle: Double,
        phase: RepPhase,
        depth: Double
    ) -> String? { nil }

    /// Hook so subclasses can inspect completed reps (e.g. attach custom issues).
    open func decorate(repEvent: RepEvent, pose: BodyPose) -> RepEvent { repEvent }

    // MARK: - ExerciseAnalyzer

    public func reset() {
        smoother.reset()
        stateMachine.reset()
        reps.removeAll()
        minAngle = .infinity
        maxAngle = -.infinity
        firstTimestamp = nil
        lastTimestamp = nil
    }

    public func process(pose: BodyPose) -> ExerciseFrameResult {
        if firstTimestamp == nil { firstTimestamp = pose.timestamp }
        lastTimestamp = pose.timestamp

        guard let rawAngle = computePrimaryAngle(from: pose) else {
            return ExerciseFrameResult(
                phase: stateMachine.phase,
                primaryAngleDegrees: smoother.current,
                repCount: stateMachine.repCount,
                completedRep: nil,
                liveIssues: [.lowConfidence],
                guidance: "Hold still — we're finding your body."
            )
        }

        let angle = smoother.update(rawAngle)
        minAngle = min(minAngle, angle)
        maxAngle = max(maxAngle, angle)

        let liveIssues = qualityIssues(pose: pose, angle: angle)
        let qualityScore = max(0.0, 1.0 - Double(liveIssues.count) * 0.15)

        let output = stateMachine.process(
            angle: angle,
            timestamp: pose.timestamp,
            qualityIssues: liveIssues,
            qualityScore: qualityScore
        )

        var completed = output.completedRep
        if var rep = completed {
            rep = decorate(repEvent: rep, pose: pose)
            reps.append(rep)
            completed = rep
        }

        return ExerciseFrameResult(
            phase: output.phase,
            primaryAngleDegrees: angle,
            repCount: stateMachine.repCount,
            completedRep: completed,
            liveIssues: liveIssues,
            guidance: guidance(pose: pose, angle: angle, phase: output.phase, depth: output.depthFraction)
        )
    }

    public func finalize() -> ExerciseAnalysisResult {
        let duration: Double = {
            guard let start = firstTimestamp, let end = lastTimestamp else { return 0 }
            return max(0, end - start)
        }()

        let rom = ROMSummary(metrics: [
            ROMMetric(
                jointLabel: romLabel,
                minAngleDegrees: minAngle.isFinite ? minAngle : 0,
                maxAngleDegrees: maxAngle.isFinite ? maxAngle : 0,
                lastAngleDegrees: smoother.current ?? 0
            ),
        ])

        let averageQuality = reps.isEmpty ? 0 : reps.map(\.qualityScore).reduce(0, +) / Double(reps.count)
        var counts: [QualityIssue: Int] = [:]
        for issue in reps.flatMap(\.issues) { counts[issue, default: 0] += 1 }
        let dominant = counts
            .filter { $0.value >= max(1, reps.count / 2) }
            .map(\.key)

        return ExerciseAnalysisResult(
            exerciseID: metadata.id,
            completedReps: stateMachine.repCount,
            targetReps: metadata.targetReps,
            rom: rom,
            reps: reps,
            averageQualityScore: averageQuality,
            dominantIssues: dominant,
            durationSeconds: duration
        )
    }
}
