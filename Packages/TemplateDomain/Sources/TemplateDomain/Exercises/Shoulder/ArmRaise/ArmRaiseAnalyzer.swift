import Foundation

public final class ArmRaiseAnalyzer: RuleBasedAnalyzerBase {
    public init() {
        super.init(
            metadata: ArmRaiseConfig.metadata,
            thresholds: ArmRaiseConfig.thresholds,
            romLabel: "Shoulder flexion"
        )
    }

    public override func computePrimaryAngle(from pose: BodyPose) -> Double? {
        ArmRaiseAngleMath.averageShoulderFlexion(from: pose)
    }

    public override func qualityIssues(pose: BodyPose, angle: Double) -> [QualityIssue] {
        var issues: [QualityIssue] = []
        if let asym = ArmRaiseAngleMath.armAsymmetry(from: pose), asym > 20 {
            issues.append(.asymmetry)
        }
        return issues
    }

    public override func guidance(
        pose: BodyPose,
        angle: Double,
        phase: RepPhase,
        depth: Double
    ) -> String? {
        switch phase {
        case .top, .idle: return "Arms relaxed by your sides."
        case .descending: return "Raise both arms up in front of you."
        case .bottom: return "Reach overhead — thumbs up."
        case .ascending: return "Lower smoothly to your sides."
        default: return nil
        }
    }

    public override func decorate(repEvent: RepEvent, pose: BodyPose) -> RepEvent {
        var issues = repEvent.issues
        if repEvent.peakAngleDegrees < ArmRaiseConfig.thresholds.bottomAngleDegrees - 15 {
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

public struct ArmRaiseAnalyzerFactory: ExerciseAnalyzerFactory {
    public let exerciseID: ExerciseID = ArmRaiseConfig.exerciseID
    public let metadata: ExerciseMetadata = ArmRaiseConfig.metadata
    public let supportedBackends: [AnalyzerBackendKind] = [.ruleBased]

    public init() {}

    public func makeAnalyzer(backend: AnalyzerBackendKind) -> ExerciseAnalyzer {
        ArmRaiseAnalyzer()
    }
}
