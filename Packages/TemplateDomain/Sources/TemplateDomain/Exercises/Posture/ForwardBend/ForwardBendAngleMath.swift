import Foundation

enum ForwardBendAngleMath {
    /// Trunk flex angle from vertical (0° = upright, 90° = horizontal).
    static func trunkFlexion(from pose: BodyPose) -> Double? {
        guard
            let shoulders = LandmarkUtils.midpoint(.leftShoulder, .rightShoulder, in: pose),
            let hips = LandmarkUtils.midpoint(.leftHip, .rightHip, in: pose)
        else { return nil }
        return AngleMath.angleFromVerticalDegrees(from: hips, to: shoulders)
    }
}
