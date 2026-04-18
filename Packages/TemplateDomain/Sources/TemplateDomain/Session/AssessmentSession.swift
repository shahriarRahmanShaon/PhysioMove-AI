import Foundation

/// Tracks the overall state of a single guided exercise session.
public enum SessionState: Sendable, Equatable {
    case idle
    case aligning
    case running
    case completed
    case aborted
}

/// Observable snapshot emitted to the UI for each processed pose frame.
public struct SessionFrameSnapshot: Sendable {
    public let state: SessionState
    public let pose: BodyPose?
    public let frame: ExerciseFrameResult?
    public let completedReps: Int
    public let targetReps: Int
    public let alignmentOK: Bool
    public let alignmentHint: String?

    public init(
        state: SessionState,
        pose: BodyPose?,
        frame: ExerciseFrameResult?,
        completedReps: Int,
        targetReps: Int,
        alignmentOK: Bool,
        alignmentHint: String?
    ) {
        self.state = state
        self.pose = pose
        self.frame = frame
        self.completedReps = completedReps
        self.targetReps = targetReps
        self.alignmentOK = alignmentOK
        self.alignmentHint = alignmentHint
    }
}

/// Heuristic check that the user is visible and roughly framed correctly
/// before any reps count. Exercise-agnostic; individual analyzers can
/// tighten this inside their own frame processing.
public struct AlignmentCheck: Sendable {
    public let requiredLandmarks: [BodyLandmarkID]
    public let minOverallConfidence: Double
    public let minLandmarkConfidence: Double
    public let minVerticalCoverage: Double

    public init(
        requiredLandmarks: [BodyLandmarkID] = [
            .leftShoulder, .rightShoulder, .leftHip, .rightHip,
        ],
        minOverallConfidence: Double = 0.4,
        minLandmarkConfidence: Double = 0.3,
        minVerticalCoverage: Double = 0.4
    ) {
        self.requiredLandmarks = requiredLandmarks
        self.minOverallConfidence = minOverallConfidence
        self.minLandmarkConfidence = minLandmarkConfidence
        self.minVerticalCoverage = minVerticalCoverage
    }

    public struct Result: Sendable {
        public let isAligned: Bool
        public let hint: String?
    }

    public func evaluate(_ pose: BodyPose) -> Result {
        guard !pose.isEmpty else {
            return Result(isAligned: false, hint: "Step into the frame so your whole body is visible.")
        }
        guard pose.overallConfidence >= minOverallConfidence else {
            return Result(isAligned: false, hint: "Move into better light and face the camera.")
        }
        for id in requiredLandmarks {
            guard let lm = pose[id], lm.confidence >= minLandmarkConfidence else {
                return Result(isAligned: false, hint: "Make sure your shoulders and hips are in the frame.")
            }
        }
        let ys = pose.landmarks.values.map(\.y)
        if let minY = ys.min(), let maxY = ys.max(), (maxY - minY) < minVerticalCoverage {
            return Result(isAligned: false, hint: "Step back — we need to see more of your body.")
        }
        return Result(isAligned: true, hint: nil)
    }
}
