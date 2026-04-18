import Foundation

enum LegRaiseAngleMath {
    /// Returns the hip-flexion angle of whichever leg is more elevated
    /// (smaller angle = more flexion).
    static func activeLegHipAngle(from pose: BodyPose) -> Double? {
        let left = hipAngle(
            shoulder: .leftShoulder, hip: .leftHip, knee: .leftKnee, in: pose
        )
        let right = hipAngle(
            shoulder: .rightShoulder, hip: .rightHip, knee: .rightKnee, in: pose
        )
        switch (left, right) {
        case let (l?, r?): return min(l, r)
        case let (l?, nil): return l
        case let (nil, r?): return r
        default: return nil
        }
    }

    static func hipAngle(
        shoulder: BodyLandmarkID,
        hip: BodyLandmarkID,
        knee: BodyLandmarkID,
        in pose: BodyPose
    ) -> Double? {
        guard
            let s = LandmarkUtils.vector(shoulder, in: pose),
            let h = LandmarkUtils.vector(hip, in: pose),
            let k = LandmarkUtils.vector(knee, in: pose)
        else { return nil }
        return AngleMath.angleDegrees(a: s, b: h, c: k)
    }
}
