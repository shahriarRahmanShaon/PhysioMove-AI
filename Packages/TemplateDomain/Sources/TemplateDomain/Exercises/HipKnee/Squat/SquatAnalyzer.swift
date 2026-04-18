import Foundation

public final class SquatAnalyzer: RuleBasedAnalyzerBase {
    public init() {
        super.init(
            metadata: SquatConfig.metadata,
            thresholds: SquatConfig.thresholds,
            romLabel: "Knee flexion"
        )
    }

    public override func computePrimaryAngle(from pose: BodyPose) -> Double? {
        SquatAngleMath.kneeAngle(from: pose)
    }

    public override func qualityIssues(pose: BodyPose, angle: Double) -> [QualityIssue] {
        var issues: [QualityIssue] = []
        if let lean = SquatAngleMath.trunkLean(from: pose), lean > 45 {
            issues.append(.excessiveLean)
        }
        if
            let left = SquatAngleMath.singleKneeAngle(hip: .leftHip, knee: .leftKnee, ankle: .leftAnkle, in: pose),
            let right = SquatAngleMath.singleKneeAngle(hip: .rightHip, knee: .rightKnee, ankle: .rightAnkle, in: pose),
            abs(left - right) > 20
        {
            issues.append(.asymmetry)
        }
        if angle > SquatConfig.thresholds.topAngleDegrees - 20,
           angle < SquatConfig.thresholds.bottomAngleDegrees + 20 {
            // we're mid-range, no depth issue yet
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
        case .top, .idle: return "Stand tall, feet shoulder-width."
        case .descending: return "Lower slowly — push hips back."
        case .bottom: return "Hold for a moment, chest up."
        case .ascending: return "Drive through your heels."
        default: return nil
        }
    }

    public override func decorate(repEvent: RepEvent, pose: BodyPose) -> RepEvent {
        var issues = repEvent.issues
        if repEvent.peakAngleDegrees > SquatConfig.thresholds.bottomAngleDegrees + 15 {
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

public struct SquatAnalyzerFactory: ExerciseAnalyzerFactory {
    public let exerciseID: ExerciseID = SquatConfig.exerciseID
    public let metadata: ExerciseMetadata = SquatConfig.metadata
    public let supportedBackends: [AnalyzerBackendKind] = [.ruleBased]

    public init() {}

    public func makeAnalyzer(backend: AnalyzerBackendKind) -> ExerciseAnalyzer {
        SquatAnalyzer()
    }
}
