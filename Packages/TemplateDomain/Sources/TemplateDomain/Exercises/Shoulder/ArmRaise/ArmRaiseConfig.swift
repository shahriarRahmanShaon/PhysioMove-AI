import Foundation

public enum ArmRaiseConfig {
    public static let exerciseID = ExerciseID(region: .shoulder, slug: "arm_raise")

    public static let metadata = ExerciseMetadata(
        id: exerciseID,
        region: .shoulder,
        title: "Arm Raise",
        shortSummary: "Shoulder flexion range of motion.",
        longDescription: """
        Stand tall with arms by your sides. Raise both arms straight forward \
        and up overhead, keeping elbows extended. Lower slowly.
        """,
        targetReps: 5,
        tutorialVideoName: nil,
        tutorialGIFName: "arm_raise_tutorial",
        camera: .frontSelf,
        contraindications: [
            "Skip if you have acute shoulder pain.",
            "Stay in a pain-free range.",
        ],
        symbolName: "figure.arms.open"
    )

    public static let thresholds = RepThresholds(
        topAngleDegrees: 20,
        bottomAngleDegrees: 150,
        minDwellSeconds: 0.15,
        minRepSeconds: 0.9,
        maxRepSeconds: 6.0
    )
}
