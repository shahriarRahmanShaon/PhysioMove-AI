import Foundation

public final class LegRaiseAnalyzer: RuleBasedAnalyzerBase {
    public init() {
        super.init(
            metadata: LegRaiseConfig.metadata,
            thresholds: LegRaiseConfig.thresholds,
            romLabel: "Hip flexion"
        )
    }

    public override func computePrimaryAngle(from pose: BodyPose) -> Double? {
        LegRaiseAngleMath.activeLegHipAngle(from: pose)
    }

    public override func qualityIssues(pose: BodyPose, angle: Double) -> [QualityIssue] {
        var issues: [QualityIssue] = []
        if let shoulders = LandmarkUtils.midpoint(.leftShoulder, .rightShoulder, in: pose),
           let hips = LandmarkUtils.midpoint(.leftHip, .rightHip, in: pose),
           AngleMath.angleFromVerticalDegrees(from: hips, to: shoulders) > 25 {
            issues.append(.excessiveLean)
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
        case .top, .idle: return "Stand tall, hand on a wall if needed."
        case .descending: return "Lift your leg straight, knee extended."
        case .bottom: return "Hold briefly at the top."
        case .ascending: return "Lower slowly under control."
        default: return nil
        }
    }

    public override func decorate(repEvent: RepEvent, pose: BodyPose) -> RepEvent {
        var issues = repEvent.issues
        if repEvent.peakAngleDegrees > LegRaiseConfig.thresholds.bottomAngleDegrees + 15 {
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

public struct LegRaiseAnalyzerFactory: ExerciseAnalyzerFactory {
    public let exerciseID: ExerciseID = LegRaiseConfig.exerciseID
    public let metadata: ExerciseMetadata = LegRaiseConfig.metadata
    public let supportedBackends: [AnalyzerBackendKind] = [.ruleBased]

    public init() {}

    public func makeAnalyzer(backend: AnalyzerBackendKind) -> ExerciseAnalyzer {
        LegRaiseAnalyzer()
    }
}
