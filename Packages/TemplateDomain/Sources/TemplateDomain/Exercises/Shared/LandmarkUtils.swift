import Foundation

/// Shared helpers used by every exercise. Exercises MUST NOT import
/// each other — all cross-cutting helpers live here.
public enum LandmarkUtils {
    /// Project a landmark into a `Vector2D` in normalized image coords.
    public static func vector(_ landmark: BodyLandmark) -> Vector2D {
        Vector2D(x: landmark.x, y: landmark.y)
    }

    /// Returns a vector for the given landmark id, or `nil` if unavailable
    /// or below the confidence floor.
    public static func vector(
        _ id: BodyLandmarkID,
        in pose: BodyPose,
        minConfidence: Double = 0.25
    ) -> Vector2D? {
        guard let lm = pose[id], lm.confidence >= minConfidence else { return nil }
        return vector(lm)
    }

    /// Midpoint between two named landmarks.
    public static func midpoint(
        _ a: BodyLandmarkID,
        _ b: BodyLandmarkID,
        in pose: BodyPose,
        minConfidence: Double = 0.25
    ) -> Vector2D? {
        guard
            let va = vector(a, in: pose, minConfidence: minConfidence),
            let vb = vector(b, in: pose, minConfidence: minConfidence)
        else { return nil }
        return Vector2D(x: (va.x + vb.x) / 2, y: (va.y + vb.y) / 2)
    }

    /// Average of an arbitrary set of landmark confidences for an exercise.
    public static func averageConfidence(
        _ ids: [BodyLandmarkID],
        in pose: BodyPose
    ) -> Double {
        let values = ids.compactMap { pose[$0]?.confidence }
        guard !values.isEmpty else { return 0 }
        return values.reduce(0, +) / Double(values.count)
    }
}
