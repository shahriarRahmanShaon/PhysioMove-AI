import Foundation

public enum ForwardBendConfig {
    public static let exerciseID = ExerciseID(region: .posture, slug: "forward_bend")

    public static let metadata = ExerciseMetadata(
        id: exerciseID,
        region: .posture,
        title: "Standing Forward Bend",
        shortSummary: "Spine and hamstring flexion check.",
        longDescription: """
        Stand tall with feet hip-width apart. Slowly hinge forward from the hips, \
        letting your arms and head relax toward the floor. Only go as far as \
        comfortable — never bounce.
        """,
        targetReps: 5,
        tutorialVideoName: nil,
        tutorialGIFName: "forward_bend_tutorial",
        camera: .frontSelf,
        contraindications: [
            "Skip if you have recent lower-back injury.",
            "Stop if you feel dizziness.",
        ],
        symbolName: "figure.cooldown"
    )

    public static let thresholds = RepThresholds(
        topAngleDegrees: 10,
        bottomAngleDegrees: 70,
        minDwellSeconds: 0.2,
        minRepSeconds: 1.2,
        maxRepSeconds: 9.0
    )
}
