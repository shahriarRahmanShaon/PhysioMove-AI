import Foundation

public enum LegRaiseConfig {
    public static let exerciseID = ExerciseID(region: .hipKnee, slug: "leg_raise")

    public static let metadata = ExerciseMetadata(
        id: exerciseID,
        region: .hipKnee,
        title: "Straight Leg Raise",
        shortSummary: "Hip flexion strength and ROM.",
        longDescription: """
        Stand tall, hold a chair or wall for balance if needed. Lift one leg \
        forward with the knee straight, then lower under control.
        """,
        targetReps: 5,
        tutorialVideoName: nil,
        tutorialGIFName: "leg_raise_tutorial",
        camera: .frontSelf,
        contraindications: [
            "Reduce height if you feel back pain.",
        ],
        symbolName: "figure.stair.stepper"
    )

    public static let thresholds = RepThresholds(
        topAngleDegrees: 170,
        bottomAngleDegrees: 110,
        minDwellSeconds: 0.15,
        minRepSeconds: 0.8,
        maxRepSeconds: 6.0
    )
}
