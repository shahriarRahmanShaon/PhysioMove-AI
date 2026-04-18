import Foundation

/// Strategy for building follow-up suggestions from an analysis + findings.
public protocol SuggestionEngine: Sendable {
    func suggest(
        for analysis: ExerciseAnalysisResult,
        metadata: ExerciseMetadata,
        findings: [LimitationFinding]
    ) -> [ExerciseSuggestion]
}

/// Rule-based mapping from findings to a safe, conservative recommendation set.
///
/// We intentionally keep suggestions generic and always include a gentle option
/// so the UI never dead-ends the user. A future `ModelBasedSuggestionEngine`
/// can replace this without touching the UI contracts.
public struct RuleBasedSuggestionEngine: SuggestionEngine {
    public init() {}

    public func suggest(
        for analysis: ExerciseAnalysisResult,
        metadata: ExerciseMetadata,
        findings: [LimitationFinding]
    ) -> [ExerciseSuggestion] {
        var suggestions: [ExerciseSuggestion] = []
        let severities = Set(findings.map(\.severity))

        if severities.contains(.high) || severities.contains(.moderate) {
            suggestions.append(
                ExerciseSuggestion(
                    exerciseID: ExerciseID(region: metadata.region, slug: "gentle_mobility"),
                    title: "Gentle mobility warm-up",
                    rationale: "Low-load movement to loosen the area before retrying.",
                    recommendedReps: 5
                )
            )
        }

        switch metadata.region {
        case .hipKnee:
            suggestions.append(contentsOf: [
                ExerciseSuggestion(
                    exerciseID: ExerciseID(region: .hipKnee, slug: "sit_to_stand"),
                    title: "Sit-to-stand",
                    rationale: "Builds quad and hip strength without deep squat loading.",
                    recommendedReps: 8
                ),
                ExerciseSuggestion(
                    exerciseID: ExerciseID(region: .balance, slug: "single_leg_hold"),
                    title: "Single-leg balance hold",
                    rationale: "Supports stability around the knee and hip.",
                    recommendedReps: 3
                ),
            ])
        case .lowerBack, .posture:
            suggestions.append(contentsOf: [
                ExerciseSuggestion(
                    exerciseID: ExerciseID(region: .lowerBack, slug: "cat_cow"),
                    title: "Cat-cow",
                    rationale: "Segmental spine mobility to reduce stiffness.",
                    recommendedReps: 6
                ),
                ExerciseSuggestion(
                    exerciseID: ExerciseID(region: .posture, slug: "wall_posture_check"),
                    title: "Wall posture check",
                    rationale: "Gentle alignment feedback, safe for most users.",
                    recommendedReps: 3
                ),
            ])
        case .shoulder:
            suggestions.append(
                ExerciseSuggestion(
                    exerciseID: ExerciseID(region: .shoulder, slug: "scap_setting"),
                    title: "Scapular setting",
                    rationale: "Activates stabilizers before larger shoulder motions.",
                    recommendedReps: 8
                )
            )
        case .neck:
            suggestions.append(
                ExerciseSuggestion(
                    exerciseID: ExerciseID(region: .neck, slug: "chin_tuck"),
                    title: "Chin tuck",
                    rationale: "Gentle deep-neck flexor activation.",
                    recommendedReps: 8
                )
            )
        case .ankle, .balance, .breathing:
            suggestions.append(
                ExerciseSuggestion(
                    exerciseID: ExerciseID(region: .breathing, slug: "diaphragm_breath"),
                    title: "Diaphragmatic breathing",
                    rationale: "A calm reset — always safe between sets.",
                    recommendedReps: 5
                )
            )
        }

        return suggestions
    }
}
