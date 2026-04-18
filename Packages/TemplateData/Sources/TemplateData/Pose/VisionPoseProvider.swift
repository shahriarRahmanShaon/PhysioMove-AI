import Foundation
import TemplateDomain

#if canImport(QuartzCore)
import QuartzCore
#endif

#if canImport(Vision)
import Vision
#endif

#if canImport(AVFoundation)
import AVFoundation
#endif

#if canImport(CoreMedia)
import CoreMedia
#endif

#if canImport(CoreVideo)
import CoreVideo
#endif

/// Apple Vision-backed pose provider. Works on iOS, visionOS, and macOS.
///
/// On platforms where no camera is accessible (or permission was denied),
/// the provider transparently falls back to a simulated stream and sets
/// `didFallback = true` so the UI can surface a warning.
public final class VisionPoseProvider: PoseProvider, @unchecked Sendable {
    public let kind: PoseProviderKind = .vision
    public private(set) var isRunning: Bool = false
    public private(set) var didFallback: Bool = false
    public let poseStream: AsyncStream<BodyPose>
    private let continuation: AsyncStream<BodyPose>.Continuation

    /// Published as frames arrive so the UI can decide whether to show a
    /// live camera preview (set when we have a real camera session).
    public private(set) var hasLiveCamera: Bool = false

    /// Latest pixel buffer from the camera, if any. The UI renders this as
    /// the live preview behind the skeleton overlay.
    public var latestFrameHandler: ((CVPixelBuffer, Bool) -> Void)?

    private let fallback: SimulatedPoseProvider
    private var fallbackTask: Task<Void, Never>?

#if canImport(AVFoundation) && (os(iOS) || os(visionOS) || os(macOS))
    private let capture: CameraCaptureController
#endif

    public init(
        camera: CameraPreference = .frontSelf,
        fallbackMode: SimulatedPoseProvider.Mode = .squat
    ) {
        var cont: AsyncStream<BodyPose>.Continuation!
        self.poseStream = AsyncStream { cont = $0 }
        self.continuation = cont
        self.fallback = SimulatedPoseProvider(mode: fallbackMode)
#if canImport(AVFoundation) && (os(iOS) || os(visionOS) || os(macOS))
        self.capture = CameraCaptureController(preferredCamera: camera)
#endif
    }

    public func start() async throws {
        guard !isRunning else { return }
        isRunning = true
        didFallback = false

#if canImport(AVFoundation) && canImport(Vision) && (os(iOS) || os(visionOS) || os(macOS))
        do {
            try await capture.start { [weak self] pixelBuffer, orientation in
                self?.handle(pixelBuffer: pixelBuffer, orientation: orientation)
            }
            hasLiveCamera = true
            return
        } catch {
            // Fall through to simulated stream on permission/device failure.
            didFallback = true
        }
#else
        didFallback = true
#endif

        try await fallback.start()
        fallbackTask = Task { [weak self] in
            guard let self else { return }
            for await pose in self.fallback.poseStream {
                self.continuation.yield(pose)
            }
        }
    }

    public func stop() {
        isRunning = false
        hasLiveCamera = false
        fallbackTask?.cancel()
        fallbackTask = nil
        fallback.stop()
#if canImport(AVFoundation) && (os(iOS) || os(visionOS) || os(macOS))
        capture.stop()
#endif
    }

#if canImport(AVFoundation) && (os(iOS) || os(visionOS) || os(macOS))
    /// Attach to the underlying capture session for preview rendering.
    public var captureSessionForPreview: AVCaptureSession? {
        hasLiveCamera ? capture.session : nil
    }

    public var previewIsMirrored: Bool {
        capture.previewIsMirrored
    }
#endif

    deinit {
        continuation.finish()
    }

#if canImport(AVFoundation) && canImport(Vision) && (os(iOS) || os(visionOS) || os(macOS))
    private func handle(pixelBuffer: CVPixelBuffer, orientation: CGImagePropertyOrientation) {
        latestFrameHandler?(pixelBuffer, capture.previewIsMirrored)

        let request = VNDetectHumanBodyPoseRequest()
        let handler = VNImageRequestHandler(
            cvPixelBuffer: pixelBuffer,
            orientation: orientation,
            options: [:]
        )
        do {
            try handler.perform([request])
            guard let observation = request.results?.first else { return }
            let pose = Self.convert(
                observation: observation,
                timestamp: CACurrentMediaTime(),
                mirrored: capture.previewIsMirrored
            )
            continuation.yield(pose)
        } catch {
            // Soft-fail: skip this frame.
        }
    }

    private static func convert(
        observation: VNHumanBodyPoseObservation,
        timestamp: TimeInterval,
        mirrored: Bool
    ) -> BodyPose {
        var map: [BodyLandmarkID: BodyLandmark] = [:]
        let recognized = (try? observation.recognizedPoints(.all)) ?? [:]
        for (key, point) in recognized {
            guard point.confidence > 0.1, let id = Self.mapping(for: key) else { continue }
            // Vision reports normalized points with origin at lower-left. Flip to top-left.
            let x = mirrored ? (1.0 - Double(point.location.x)) : Double(point.location.x)
            map[id] = BodyLandmark(
                id: id,
                x: x,
                y: Double(1.0 - point.location.y),
                confidence: Double(point.confidence)
            )
        }
        let overall = map.values.map(\.confidence).reduce(0, +) / Double(max(map.count, 1))
        return BodyPose(timestamp: timestamp, landmarks: map, overallConfidence: overall)
    }

    private static func mapping(for key: VNHumanBodyPoseObservation.JointName) -> BodyLandmarkID? {
        switch key {
        case .nose: return .nose
        case .leftShoulder: return .leftShoulder
        case .rightShoulder: return .rightShoulder
        case .leftElbow: return .leftElbow
        case .rightElbow: return .rightElbow
        case .leftWrist: return .leftWrist
        case .rightWrist: return .rightWrist
        case .leftHip: return .leftHip
        case .rightHip: return .rightHip
        case .leftKnee: return .leftKnee
        case .rightKnee: return .rightKnee
        case .leftAnkle: return .leftAnkle
        case .rightAnkle: return .rightAnkle
        case .leftEar: return .leftEar
        case .rightEar: return .rightEar
        default: return nil
        }
    }
#endif
}
