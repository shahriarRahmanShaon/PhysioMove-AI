import Foundation
import TemplateDomain

/// A deterministic pose provider used for previews, simulator runs, and tests.
///
/// Drives a simple sine-wave motion on the chosen exercise axis so every UI
/// surface (rep counter, angle meter, guidance text) can be exercised without
/// a real camera. This also doubles as the current default provider so the
/// build stays platform-portable while a real Vision/MediaPipe implementation
/// is wired in.
public final class SimulatedPoseProvider: PoseProvider, @unchecked Sendable {
    public let kind: PoseProviderKind = .vision
    public private(set) var isRunning: Bool = false

    public let poseStream: AsyncStream<BodyPose>
    private let continuation: AsyncStream<BodyPose>.Continuation

    private var task: Task<Void, Never>?
    private let frameInterval: Double
    private let mode: Mode

    public enum Mode: Sendable {
        case squat
        case forwardBend
        case legRaise
        case armRaise
    }

    public init(mode: Mode = .squat, frameRate: Double = 30) {
        self.mode = mode
        self.frameInterval = 1.0 / max(5, frameRate)
        var cont: AsyncStream<BodyPose>.Continuation!
        self.poseStream = AsyncStream { cont = $0 }
        self.continuation = cont
    }

    public func start() async throws {
        guard !isRunning else { return }
        isRunning = true
        task = Task { [weak self] in
            guard let self else { return }
            var t: Double = 0
            while !Task.isCancelled, self.isRunning {
                let pose = self.generatePose(at: t)
                self.continuation.yield(pose)
                t += self.frameInterval
                try? await Task.sleep(nanoseconds: UInt64(self.frameInterval * 1_000_000_000))
            }
        }
    }

    public func stop() {
        isRunning = false
        task?.cancel()
        task = nil
    }

    deinit {
        continuation.finish()
    }

    private func generatePose(at t: Double) -> BodyPose {
        // Cycle between "top" and "bottom" poses ~every 4s.
        let cycle = (sin(t * 2 * .pi / 4.0) + 1) / 2 // 0...1
        return Self.pose(mode: mode, depth: cycle, timestamp: t)
    }

    /// Publicly exposed generator so tests/previews can synthesize frames.
    public static func pose(mode: Mode, depth: Double, timestamp: TimeInterval) -> BodyPose {
        switch mode {
        case .squat: return squatPose(depth: depth, timestamp: timestamp)
        case .forwardBend: return forwardBendPose(depth: depth, timestamp: timestamp)
        case .legRaise: return legRaisePose(depth: depth, timestamp: timestamp)
        case .armRaise: return armRaisePose(depth: depth, timestamp: timestamp)
        }
    }

    // MARK: - Pose generators (normalized image-space, origin top-left)

    private static func squatPose(depth: Double, timestamp: TimeInterval) -> BodyPose {
        let hipY = 0.45 + 0.15 * depth
        let kneeY = 0.65 + 0.05 * depth
        let ankleY = 0.9
        let shoulderY = 0.25 + 0.12 * depth
        return pose(timestamp: timestamp, points: [
            .nose: (0.5, shoulderY - 0.05),
            .leftShoulder: (0.42, shoulderY),
            .rightShoulder: (0.58, shoulderY),
            .leftElbow: (0.38, shoulderY + 0.1),
            .rightElbow: (0.62, shoulderY + 0.1),
            .leftWrist: (0.36, shoulderY + 0.2),
            .rightWrist: (0.64, shoulderY + 0.2),
            .leftHip: (0.45, hipY),
            .rightHip: (0.55, hipY),
            .leftKnee: (0.44, kneeY),
            .rightKnee: (0.56, kneeY),
            .leftAnkle: (0.44, ankleY),
            .rightAnkle: (0.56, ankleY),
        ])
    }

    private static func forwardBendPose(depth: Double, timestamp: TimeInterval) -> BodyPose {
        let hipY = 0.55
        let shoulderY = 0.30 + 0.40 * depth
        let shoulderX = 0.50 + 0.15 * depth // leans forward visually
        return pose(timestamp: timestamp, points: [
            .nose: (shoulderX + 0.02, shoulderY - 0.03),
            .leftShoulder: (shoulderX - 0.06, shoulderY),
            .rightShoulder: (shoulderX + 0.06, shoulderY),
            .leftElbow: (shoulderX - 0.08, shoulderY + 0.12),
            .rightElbow: (shoulderX + 0.08, shoulderY + 0.12),
            .leftWrist: (shoulderX - 0.09, shoulderY + 0.22),
            .rightWrist: (shoulderX + 0.09, shoulderY + 0.22),
            .leftHip: (0.46, hipY),
            .rightHip: (0.54, hipY),
            .leftKnee: (0.46, 0.75),
            .rightKnee: (0.54, 0.75),
            .leftAnkle: (0.46, 0.92),
            .rightAnkle: (0.54, 0.92),
        ])
    }

    private static func legRaisePose(depth: Double, timestamp: TimeInterval) -> BodyPose {
        let hipY = 0.55
        let rightKneeY = 0.72 - 0.35 * depth
        return pose(timestamp: timestamp, points: [
            .nose: (0.5, 0.18),
            .leftShoulder: (0.44, 0.28),
            .rightShoulder: (0.56, 0.28),
            .leftElbow: (0.42, 0.4),
            .rightElbow: (0.58, 0.4),
            .leftWrist: (0.42, 0.52),
            .rightWrist: (0.58, 0.52),
            .leftHip: (0.46, hipY),
            .rightHip: (0.54, hipY),
            .leftKnee: (0.46, 0.75),
            .rightKnee: (0.56, rightKneeY),
            .leftAnkle: (0.46, 0.92),
            .rightAnkle: (0.58, rightKneeY + 0.1),
        ])
    }

    private static func armRaisePose(depth: Double, timestamp: TimeInterval) -> BodyPose {
        let wristY = 0.55 - 0.45 * depth
        return pose(timestamp: timestamp, points: [
            .nose: (0.5, 0.2),
            .leftShoulder: (0.44, 0.3),
            .rightShoulder: (0.56, 0.3),
            .leftElbow: (0.40, 0.3 + (0.15 - 0.2 * depth)),
            .rightElbow: (0.60, 0.3 + (0.15 - 0.2 * depth)),
            .leftWrist: (0.38, wristY),
            .rightWrist: (0.62, wristY),
            .leftHip: (0.46, 0.58),
            .rightHip: (0.54, 0.58),
            .leftKnee: (0.46, 0.78),
            .rightKnee: (0.54, 0.78),
            .leftAnkle: (0.46, 0.94),
            .rightAnkle: (0.54, 0.94),
        ])
    }

    private static func pose(
        timestamp: TimeInterval,
        points: [BodyLandmarkID: (Double, Double)]
    ) -> BodyPose {
        var lms: [BodyLandmarkID: BodyLandmark] = [:]
        for (id, p) in points {
            lms[id] = BodyLandmark(id: id, x: p.0, y: p.1, confidence: 0.9)
        }
        return BodyPose(timestamp: timestamp, landmarks: lms, overallConfidence: 0.9)
    }
}
