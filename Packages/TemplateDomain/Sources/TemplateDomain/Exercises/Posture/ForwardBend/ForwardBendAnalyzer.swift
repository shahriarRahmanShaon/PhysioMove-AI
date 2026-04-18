import Foundation

public final class ForwardBendAnalyzer: RuleBasedAnalyzerBase {
    public init() {
        super.init(
            metadata: ForwardBendConfig.metadata,
            thresholds: ForwardBendConfig.thresholds,
            romLabel: "Trunk flexion"
        )
    }

    public override func computePrimaryAngle(from pose: BodyPose) -> Double? {
        ForwardBendAngleMath.trunkFlexion(from: pose)
    }

    public override func qualityIssues(pose: BodyPose, angle: Double) -> [QualityIssue] {
        var issues: [QualityIssue] = []
        let shoulderConfidence = LandmarkUtils.averageConfidence(
            [.leftShoulder, .rightShoulder, .leftHip, .rightHip], in: pose
        )
        if shoulderConfidence < 0.3 { issues.append(.lowConfidence) }
        return issues
    }

    public override func guidance(
        pose: BodyPose,
        angle: Double,
        phase: RepPhase,
        depth: Double
    ) -> String? {
        switch phase {
        case .top, .idle: return "Stand tall, relax your shoulders."
        case .descending: return "Hinge from your hips — no bouncing."
        case .bottom: return "Breathe here for a moment."
        case .ascending: return "Rise slowly with a flat back."
        default: return nil
        }
    }

    public override func decorate(repEvent: RepEvent, pose: BodyPose) -> RepEvent {
        var issues = repEvent.issues
        if repEvent.peakAngleDegrees < ForwardBendConfig.thresholds.bottomAngleDegrees - 15 {
            issues.append(.insufficientDepth)
        }
        return RepEvent(
            index: repEvent.index,
            startTimestamp: repEvent.startTimestamp,
            endTimestamp: repEvent.endTimestamp,
            peakAngleDegrees: repEvent.peakAngleDegrees,
            qualityScore: repEvent.qualityScore,
            issues: issues
        )
    }
}

public struct ForwardBendAnalyzerFactory: ExerciseAnalyzerFactory {
    public let exerciseID: ExerciseID = ForwardBendConfig.exerciseID
    public let metadata: ExerciseMetadata = ForwardBendConfig.metadata
    public let supportedBackends: [AnalyzerBackendKind] = [.ruleBased]

    public init() {}

    public func makeAnalyzer(backend: AnalyzerBackendKind) -> ExerciseAnalyzer {
        ForwardBendAnalyzer()
    }
}
