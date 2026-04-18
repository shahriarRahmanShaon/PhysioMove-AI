import Foundation

/// Canonical joint identifiers normalized across pose backends.
///
/// These map 1:1 onto a subset of MediaPipe's 33-point model and a super-set
/// of Apple Vision's body joints. Implementations are responsible for
/// translating backend-specific landmarks into this shared vocabulary.
public enum BodyLandmarkID: String, CaseIterable, Sendable, Hashable, Codable {
    case nose
    case leftEye
    case rightEye
    case leftEar
    case rightEar

    case leftShoulder
    case rightShoulder
    case leftElbow
    case rightElbow
    case leftWrist
    case rightWrist

    case leftHip
    case rightHip
    case leftKnee
    case rightKnee
    case leftAnkle
    case rightAnkle

    case leftHeel
    case rightHeel
    case leftFootIndex
    case rightFootIndex
}

/// A single normalized landmark in image-space (0...1 on x/y axes).
public struct BodyLandmark: Hashable, Sendable, Codable {
    public let id: BodyLandmarkID
    public let x: Double
    public let y: Double
    /// Optional depth (z) if the provider supplies it. Normalized around 0.
    public let z: Double?
    /// 0...1 provider confidence for the landmark.
    public let confidence: Double

    public init(id: BodyLandmarkID, x: Double, y: Double, z: Double? = nil, confidence: Double) {
        self.id = id
        self.x = x
        self.y = y
        self.z = z
        self.confidence = confidence
    }
}

/// Immutable snapshot of a detected body pose at a given instant.
public struct BodyPose: Sendable, Codable {
    public let timestamp: TimeInterval
    public let landmarks: [BodyLandmarkID: BodyLandmark]
    /// Overall detection confidence, distinct from per-landmark confidences.
    public let overallConfidence: Double

    public init(
        timestamp: TimeInterval,
        landmarks: [BodyLandmarkID: BodyLandmark],
        overallConfidence: Double
    ) {
        self.timestamp = timestamp
        self.landmarks = landmarks
        self.overallConfidence = overallConfidence
    }

    public subscript(id: BodyLandmarkID) -> BodyLandmark? {
        landmarks[id]
    }

    public var isEmpty: Bool { landmarks.isEmpty }
}
