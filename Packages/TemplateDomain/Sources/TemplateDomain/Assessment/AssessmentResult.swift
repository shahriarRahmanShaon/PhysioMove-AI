import Foundation

/// Severity bands used across the app.
///
/// The product is explicitly non-diagnostic. These bands are descriptive
/// guidance levels only — they must never be surfaced as medical grading.
public enum SeverityBand: String, Sendable, Codable, Hashable, CaseIterable {
    case none
    case mild
    case moderate
    case high

    public var displayName: String {
        switch self {
        case .none: return "No limitation detected"
        case .mild: return "Mild limitation"
        case .moderate: return "Moderate limitation"
        case .high: return "Significant limitation"
        }
    }
}

/// Human-readable summary of what the engine observed, with severity.
public struct LimitationFinding: Hashable, Sendable, Codable, Identifiable {
    public var id: String { "\(region.rawValue).\(title)" }
    public let region: BodyRegion
    public let title: String
    public let detail: String
    public let severity: SeverityBand

    public init(region: BodyRegion, title: String, detail: String, severity: SeverityBand) {
        self.region = region
        self.title = title
        self.detail = detail
        self.severity = severity
    }
}

/// One recommended follow-up exercise with rationale.
public struct ExerciseSuggestion: Hashable, Sendable, Codable, Identifiable {
    public var id: String { exerciseID.rawValue }
    public let exerciseID: ExerciseID
    public let title: String
    public let rationale: String
    public let recommendedReps: Int

    public init(exerciseID: ExerciseID, title: String, rationale: String, recommendedReps: Int) {
        self.exerciseID = exerciseID
        self.title = title
        self.rationale = rationale
        self.recommendedReps = recommendedReps
    }
}

/// Final non-diagnostic assessment bundle returned from a session.
public struct AssessmentResult: Sendable, Codable {
    public let exerciseID: ExerciseID
    public let analysis: ExerciseAnalysisResult
    public let findings: [LimitationFinding]
    public let overallSeverity: SeverityBand
    public let suggestions: [ExerciseSuggestion]
    public let disclaimer: String

    public init(
        exerciseID: ExerciseID,
        analysis: ExerciseAnalysisResult,
        findings: [LimitationFinding],
        overallSeverity: SeverityBand,
        suggestions: [ExerciseSuggestion],
        disclaimer: String = AssessmentResult.defaultDisclaimer
    ) {
        self.exerciseID = exerciseID
        self.analysis = analysis
        self.findings = findings
        self.overallSeverity = overallSeverity
        self.suggestions = suggestions
        self.disclaimer = disclaimer
    }

    public static let defaultDisclaimer = """
    PhysioMove AI is for general movement awareness only and is not a medical \
    device. It does not diagnose, treat, or prescribe. If you have pain, \
    recent injury, or health conditions, consult a qualified professional.
    """
}
