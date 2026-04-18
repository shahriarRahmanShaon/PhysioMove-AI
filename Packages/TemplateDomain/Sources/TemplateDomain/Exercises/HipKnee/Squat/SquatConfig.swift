import Foundation

public enum SquatConfig {
    public static let exerciseID = ExerciseID(region: .hipKnee, slug: "squat")

    public static let metadata = ExerciseMetadata(
        id: exerciseID,
        region: .hipKnee,
        title: "Bodyweight Squat",
        shortSummary: "Hip and knee mobility with strength signal.",
        longDescription: """
        Stand with feet shoulder-width apart and lower down as if sitting into \
        a chair, keeping your chest tall. Go as deep as feels comfortable.
        """,
        targetReps: 5,
        tutorialVideoName: nil,
        tutorialGIFName: "squat_tutorial",
        camera: .frontSelf,
        contraindications: [
            "Skip if you have sharp knee or hip pain.",
            "Reduce depth if you feel instability.",
        ],
        symbolName: "figure.strengthtraining.functional"
    )

    public static let thresholds = RepThresholds(
        topAngleDegrees: 165,
        bottomAngleDegrees: 100,
        minDwellSeconds: 0.15,
        minRepSeconds: 1.0,
        maxRepSeconds: 8.0
    )
}
