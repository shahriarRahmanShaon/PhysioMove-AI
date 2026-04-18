import Foundation
import TemplateDomain

/// Top-level composition root for data-layer services.
///
/// Owns the registry and exposes factories for per-session engines. Kept a
/// class (not actor) so it can be held inside SwiftUI observable objects.
@MainActor
public final class TemplateDataServices {
    public let configuration: TemplateDataConfiguration
    public let registry: ExerciseRegistry
    public let assessmentEngine: AssessmentEngine

    public init(
        configuration: TemplateDataConfiguration = TemplateDataConfiguration(),
        registry: ExerciseRegistry = .shared,
        assessmentEngine: AssessmentEngine = RuleBasedAssessmentEngine(),
        autoRegisterCatalog: Bool = true
    ) {
        self.configuration = configuration
        self.registry = registry
        self.assessmentEngine = assessmentEngine
        if autoRegisterCatalog {
            ExerciseCatalog.registerAll(in: registry)
        }
    }

    /// Build a ready-to-run session engine for the given exercise.
    public func makeSessionEngine(for id: ExerciseID) -> ExerciseSessionEngine? {
        guard let analyzer = registry.makeAnalyzer(for: id),
              let metadata = registry.metadata(for: id)
        else { return nil }
        let provider = PoseProviderFactory.make(configuration: configuration, exerciseHint: id)
        return ExerciseSessionEngine(
            metadata: metadata,
            analyzer: analyzer,
            provider: provider,
            assessment: assessmentEngine
        )
    }
}
