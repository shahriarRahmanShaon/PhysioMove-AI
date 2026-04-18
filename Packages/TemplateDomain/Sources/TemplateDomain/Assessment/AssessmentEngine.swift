import Foundation

/// Strategy for turning a single analysis into an `AssessmentResult`.
///
/// The rule-based implementation is deliberately simple in the MVP. A
/// model-assisted variant can replace it later without touching the UI.
public protocol AssessmentEngine: Sendable {
    func assess(_ analysis: ExerciseAnalysisResult, metadata: ExerciseMetadata) -> AssessmentResult
}

/// Default rule-based assessment engine.
public struct RuleBasedAssessmentEngine: AssessmentEngine {
    private let suggestionEngine: SuggestionEngine

    public init(suggestionEngine: SuggestionEngine = RuleBasedSuggestionEngine()) {
        self.suggestionEngine = suggestionEngine
    }

    public func assess(
        _ analysis: ExerciseAnalysisResult,
        metadata: ExerciseMetadata
    ) -> AssessmentResult {
        let findings = buildFindings(analysis: analysis, metadata: metadata)
        let overall = findings.map(\.severity).max(by: severityOrder) ?? .none
        let suggestions = suggestionEngine.suggest(
            for: analysis,
            metadata: metadata,
            findings: findings
        )
        return AssessmentResult(
            exerciseID: metadata.id,
            analysis: analysis,
            findings: findings,
            overallSeverity: overall,
            suggestions: suggestions
        )
    }

    private func buildFindings(
        analysis: ExerciseAnalysisResult,
        metadata: ExerciseMetadata
    ) -> [LimitationFinding] {
        var findings: [LimitationFinding] = []

        let completionRatio: Double = analysis.targetReps == 0
            ? 1.0
            : Double(analysis.completedReps) / Double(analysis.targetReps)
        if completionRatio < 0.5 {
            findings.append(
                LimitationFinding(
                    region: metadata.region,
                    title: "Limited endurance",
                    detail: "Completed fewer than half of the target reps. This often suggests reduced endurance or discomfort through the movement.",
                    severity: .moderate
                )
            )
        } else if completionRatio < 1.0 {
            findings.append(
                LimitationFinding(
                    region: metadata.region,
                    title: "Reduced tolerance",
                    detail: "Stopped before the full rep target. Mild limitation is common when easing back into a movement.",
                    severity: .mild
                )
            )
        }

        let depthIssues = analysis.reps.flatMap(\.issues).filter { $0 == .insufficientDepth }
        if Double(depthIssues.count) >= Double(max(analysis.completedReps, 1)) * 0.5 {
            findings.append(
                LimitationFinding(
                    region: metadata.region,
                    title: "Reduced range of motion",
                    detail: "Several reps did not reach the expected movement depth. This is a common movement-awareness signal, not a diagnosis.",
                    severity: .moderate
                )
            )
        }

        if analysis.dominantIssues.contains(.excessiveLean) || analysis.dominantIssues.contains(.asymmetry) {
            findings.append(
                LimitationFinding(
                    region: metadata.region,
                    title: "Compensation pattern",
                    detail: "The engine noticed consistent lean or asymmetry. Slow, controlled reps usually improve this over time.",
                    severity: .mild
                )
            )
        }

        if analysis.dominantIssues.contains(.unstableBalance) {
            findings.append(
                LimitationFinding(
                    region: metadata.region,
                    title: "Balance variability",
                    detail: "Your balance varied noticeably during the movement. Gentle balance work can help build confidence.",
                    severity: .mild
                )
            )
        }

        return findings
    }

    private func severityOrder(_ lhs: SeverityBand, _ rhs: SeverityBand) -> Bool {
        func rank(_ s: SeverityBand) -> Int {
            switch s {
            case .none: return 0
            case .mild: return 1
            case .moderate: return 2
            case .high: return 3
            }
        }
        return rank(lhs) < rank(rhs)
    }
}
