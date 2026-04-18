import Foundation
import TemplateDomain

/// Stub implementation of the MediaPipe-backed pose provider.
///
/// The final integration will link `MediaPipeTasksVision` and translate its
/// 33-point pose landmarker output into our `BodyPose` contract. For now the
/// provider reports itself unavailable so the selector cleanly falls back to
/// `VisionPoseProvider`, keeping the rest of the pipeline working end-to-end.
public final class MediaPipePoseProvider: PoseProvider, @unchecked Sendable {
    public let kind: PoseProviderKind = .mediaPipe
    public private(set) var isRunning: Bool = false
    public let poseStream: AsyncStream<BodyPose>
    private let continuation: AsyncStream<BodyPose>.Continuation

    public init() {
        var cont: AsyncStream<BodyPose>.Continuation!
        self.poseStream = AsyncStream { cont = $0 }
        self.continuation = cont
    }

    public func start() async throws {
        throw PoseProviderError.backendUnavailable(
            reason: "MediaPipe integration not yet linked. Falling back to Vision."
        )
    }

    public func stop() {
        isRunning = false
    }

    deinit {
        continuation.finish()
    }
}

/// Maps a MediaPipe 33-point pose index to our canonical landmark IDs.
/// Exposed so a future integration module can convert detections into our
/// `BodyPose` without needing to re-derive the mapping.
public enum MediaPipeLandmarkMapping {
    public static let indexToID: [Int: BodyLandmarkID] = [
        0: .nose,
        2: .leftEye,
        5: .rightEye,
        7: .leftEar,
        8: .rightEar,
        11: .leftShoulder,
        12: .rightShoulder,
        13: .leftElbow,
        14: .rightElbow,
        15: .leftWrist,
        16: .rightWrist,
        23: .leftHip,
        24: .rightHip,
        25: .leftKnee,
        26: .rightKnee,
        27: .leftAnkle,
        28: .rightAnkle,
        29: .leftHeel,
        30: .rightHeel,
        31: .leftFootIndex,
        32: .rightFootIndex,
    ]
}
