import Foundation

public enum PoseProviderKind: String, Sendable, Codable {
    case mediaPipe
    case vision
}

public enum PoseProviderError: Error, Sendable {
    case cameraUnavailable
    case permissionDenied
    case backendUnavailable(reason: String)
    case processingFailed(reason: String)
}

/// Abstract surface the engine talks to. Implementations live in `TemplateData`.
///
/// The protocol is intentionally small: start the stream, observe poses,
/// and stop. Camera ownership is an implementation detail.
public protocol PoseProvider: AnyObject, Sendable {
    var kind: PoseProviderKind { get }
    var isRunning: Bool { get }

    /// Async sequence of poses. Implementations should return a persistent
    /// stream that yields frames after `start()` is invoked. Subscribers may
    /// iterate it any time; it remains live for the life of the provider.
    var poseStream: AsyncStream<BodyPose> { get }

    func start() async throws
    func stop()
}
