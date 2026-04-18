import Foundation

/// Single entry-point the app calls at boot to populate the registry.
///
/// Adding a new exercise is a three-step change:
///   1. Create `Exercises/<Domain>/<Exercise>/` with Config/AngleMath/Analyzer.
///   2. Add its factory to `allFactories` below.
///   3. Ship it — no other module needs to change.
public enum ExerciseCatalog {
    public static func allFactories() -> [ExerciseAnalyzerFactory] {
        [
            SquatAnalyzerFactory(),
            ForwardBendAnalyzerFactory(),
            LegRaiseAnalyzerFactory(),
            ArmRaiseAnalyzerFactory(),
        ]
    }

    public static func registerAll(in registry: ExerciseRegistry = .shared) {
        registry.registerAll(allFactories())
    }
}
