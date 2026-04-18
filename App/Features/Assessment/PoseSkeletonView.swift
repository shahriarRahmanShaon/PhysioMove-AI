import SwiftUI
import TemplateDomain

/// Minimal stick-figure renderer for a `BodyPose`. Works across all Apple
/// platforms without AVFoundation/UIKit so previews stay cheap.
struct PoseSkeletonView: View {
    let pose: BodyPose
    let highlightTint: Color

    private static let connections: [(BodyLandmarkID, BodyLandmarkID)] = [
        (.leftShoulder, .rightShoulder),
        (.leftShoulder, .leftElbow),
        (.leftElbow, .leftWrist),
        (.rightShoulder, .rightElbow),
        (.rightElbow, .rightWrist),
        (.leftShoulder, .leftHip),
        (.rightShoulder, .rightHip),
        (.leftHip, .rightHip),
        (.leftHip, .leftKnee),
        (.leftKnee, .leftAnkle),
        (.rightHip, .rightKnee),
        (.rightKnee, .rightAnkle),
    ]

    var body: some View {
        GeometryReader { geometry in
            Canvas { context, size in
                drawBones(context: context, size: size)
                drawJoints(context: context, size: size)
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
    }

    private func drawBones(context: GraphicsContext, size: CGSize) {
        for (a, b) in Self.connections {
            guard
                let pa = pose[a], pa.confidence > 0.2,
                let pb = pose[b], pb.confidence > 0.2
            else { continue }
            var path = Path()
            path.move(to: CGPoint(x: pa.x * size.width, y: pa.y * size.height))
            path.addLine(to: CGPoint(x: pb.x * size.width, y: pb.y * size.height))
            context.stroke(path, with: .color(highlightTint.opacity(0.85)), lineWidth: 4)
        }
    }

    private func drawJoints(context: GraphicsContext, size: CGSize) {
        for (_, lm) in pose.landmarks where lm.confidence > 0.2 {
            let rect = CGRect(
                x: lm.x * size.width - 5,
                y: lm.y * size.height - 5,
                width: 10,
                height: 10
            )
            context.fill(Path(ellipseIn: rect), with: .color(.white))
            context.stroke(Path(ellipseIn: rect), with: .color(highlightTint), lineWidth: 2)
        }
    }
}
