import Foundation

enum SquatAngleMath {
    /// Average knee flexion angle (hip-knee-ankle interior angle).
    /// Lower values mean deeper squat.
    static func kneeAngle(from pose: BodyPose) -> Double? {
        let leftAngle = singleKneeAngle(
            hip: .leftHip, knee: .leftKnee, ankle: .leftAnkle, in: pose
        )
        let rightAngle = singleKneeAngle(
            hip: .rightHip, knee: .rightKnee, ankle: .rightAnkle, in: pose
        )
        switch (leftAngle, rightAngle) {
        case let (l?, r?): return (l + r) / 2
        case let (l?, nil): return l
        case let (nil, r?): return r
        default: return nil
        }
    }

    static func singleKneeAngle(
        hip: BodyLandmarkID,
        knee: BodyLandmarkID,
        ankle: BodyLandmarkID,
        in pose: BodyPose
    ) -> Double? {
        guard
            let h = LandmarkUtils.vector(hip, in: pose),
            let k = LandmarkUtils.vector(knee, in: pose),
            let a = LandmarkUtils.vector(ankle, in: pose)
        else { return nil }
        return AngleMath.angleDegrees(a: h, b: k, c: a)
    }

    /// Trunk lean angle from vertical (degrees). Elevated lean suggests
    /// compensation instead of clean hip hinging.
    static func trunkLean(from pose: BodyPose) -> Double? {
        guard
            let shoulders = LandmarkUtils.midpoint(.leftShoulder, .rightShoulder, in: pose),
            let hips = LandmarkUtils.midpoint(.leftHip, .rightHip, in: pose)
        else { return nil }
        return AngleMath.angleFromVerticalDegrees(from: hips, to: shoulders)
    }
}
