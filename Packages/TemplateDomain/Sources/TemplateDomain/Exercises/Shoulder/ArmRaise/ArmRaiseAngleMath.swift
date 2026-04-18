import Foundation

enum ArmRaiseAngleMath {
    /// Average shoulder flexion across both sides — the interior angle at
    /// shoulder formed by hip->shoulder and shoulder->wrist. Arms overhead
    /// produces a large angle, arms by sides a small angle.
    static func averageShoulderFlexion(from pose: BodyPose) -> Double? {
        let left = sideFlexion(
            hip: .leftHip, shoulder: .leftShoulder, wrist: .leftWrist, in: pose
        )
        let right = sideFlexion(
            hip: .rightHip, shoulder: .rightShoulder, wrist: .rightWrist, in: pose
        )
        switch (left, right) {
        case let (l?, r?): return (l + r) / 2
        case let (l?, nil): return l
        case let (nil, r?): return r
        default: return nil
        }
    }

    static func sideFlexion(
        hip: BodyLandmarkID,
        shoulder: BodyLandmarkID,
        wrist: BodyLandmarkID,
        in pose: BodyPose
    ) -> Double? {
        guard
            let h = LandmarkUtils.vector(hip, in: pose),
            let s = LandmarkUtils.vector(shoulder, in: pose),
            let w = LandmarkUtils.vector(wrist, in: pose)
        else { return nil }
        return AngleMath.angleDegrees(a: h, b: s, c: w)
    }

    static func armAsymmetry(from pose: BodyPose) -> Double? {
        guard
            let left = sideFlexion(hip: .leftHip, shoulder: .leftShoulder, wrist: .leftWrist, in: pose),
            let right = sideFlexion(hip: .rightHip, shoulder: .rightShoulder, wrist: .rightWrist, in: pose)
        else { return nil }
        return abs(left - right)
    }
}
