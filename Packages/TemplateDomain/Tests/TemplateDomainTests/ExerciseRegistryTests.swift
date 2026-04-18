import XCTest
@testable import TemplateDomain

final class ExerciseRegistryTests: XCTestCase {
    func test_catalog_registersAllMVPExercises() {
        let registry = ExerciseRegistry()
        ExerciseCatalog.registerAll(in: registry)

        XCTAssertNotNil(registry.metadata(for: SquatConfig.exerciseID))
        XCTAssertNotNil(registry.metadata(for: ForwardBendConfig.exerciseID))
        XCTAssertNotNil(registry.metadata(for: LegRaiseConfig.exerciseID))
        XCTAssertNotNil(registry.metadata(for: ArmRaiseConfig.exerciseID))
    }

    func test_registry_resolvesAnalyzerByID() {
        let registry = ExerciseRegistry()
        ExerciseCatalog.registerAll(in: registry)

        let analyzer = registry.makeAnalyzer(for: SquatConfig.exerciseID)
        XCTAssertNotNil(analyzer)
        XCTAssertEqual(analyzer?.exerciseID, SquatConfig.exerciseID)
    }

    func test_registry_groupsByRegion() {
        let registry = ExerciseRegistry()
        ExerciseCatalog.registerAll(in: registry)

        let hipKneeExercises = registry.metadata(in: .hipKnee)
        XCTAssertEqual(hipKneeExercises.count, 2)
        let titles = Set(hipKneeExercises.map(\.title))
        XCTAssertTrue(titles.contains("Bodyweight Squat"))
        XCTAssertTrue(titles.contains("Straight Leg Raise"))
    }

    func test_defaultBackend_isRuleBased() {
        let registry = ExerciseRegistry()
        ExerciseCatalog.registerAll(in: registry)

        XCTAssertEqual(registry.backend(for: SquatConfig.exerciseID), .ruleBased)
    }
}
