import XCTest
@testable import TemplateDomain

final class AssessmentEngineTests: XCTestCase {
    func test_lowCompletion_producesModerateFinding() {
        let engine = RuleBasedAssessmentEngine()
        let analysis = ExerciseAnalysisResult(
            exerciseID: SquatConfig.exerciseID,
            completedReps: 1,
            targetReps: 5,
            rom: .empty,
            reps: [],
            averageQualityScore: 0.5,
            dominantIssues: [],
            durationSeconds: 12
        )
        let result = engine.assess(analysis, metadata: SquatConfig.metadata)
        XCTAssertTrue(result.findings.contains { $0.severity == .moderate })
        XCTAssertEqual(result.overallSeverity, .moderate)
    }

    func test_fullCompletion_noFindings() {
        let engine = RuleBasedAssessmentEngine()
        let analysis = ExerciseAnalysisResult(
            exerciseID: SquatConfig.exerciseID,
            completedReps: 5,
            targetReps: 5,
            rom: .empty,
            reps: [],
            averageQualityScore: 1.0,
            dominantIssues: [],
            durationSeconds: 20
        )
        let result = engine.assess(analysis, metadata: SquatConfig.metadata)
        XCTAssertTrue(result.findings.isEmpty)
        XCTAssertEqual(result.overallSeverity, .none)
    }

    func test_suggestions_alwaysIncludeRegionGuidance() {
        let engine = RuleBasedSuggestionEngine()
        let analysis = ExerciseAnalysisResult(
            exerciseID: SquatConfig.exerciseID,
            completedReps: 5,
            targetReps: 5,
            rom: .empty,
            reps: [],
            averageQualityScore: 1.0,
            dominantIssues: [],
            durationSeconds: 20
        )
        let suggestions = engine.suggest(
            for: analysis,
            metadata: SquatConfig.metadata,
            findings: []
        )
        XCTAssertFalse(suggestions.isEmpty)
        XCTAssertTrue(suggestions.contains { $0.title == "Sit-to-stand" })
    }
}
