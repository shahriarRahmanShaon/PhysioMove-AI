import XCTest
@testable import TemplateDomain

final class RepStateMachineTests: XCTestCase {
    func test_decreasingSignal_countsReps() {
        // Squat: signal starts near top (170°), drops to bottom (90°), returns.
        let thresholds = RepThresholds(
            topAngleDegrees: 165,
            bottomAngleDegrees: 100,
            minDwellSeconds: 0.01,
            minRepSeconds: 0.05,
            maxRepSeconds: 10
        )
        let machine = RepStateMachine(thresholds: thresholds)

        var t: TimeInterval = 0
        func tick(_ angle: Double) -> RepStateMachine.Output {
            let out = machine.process(angle: angle, timestamp: t, qualityIssues: [], qualityScore: 1)
            t += 0.1
            return out
        }

        _ = tick(170) // start at top
        _ = tick(160)
        _ = tick(140)
        _ = tick(120)
        _ = tick(95)  // bottom reached
        _ = tick(100)
        _ = tick(130)
        let mid = tick(170) // back to top should close rep
        XCTAssertEqual(machine.repCount, 1)
        XCTAssertNotNil(mid.completedRep)
    }

    func test_increasingSignal_countsReps() {
        // Forward bend: signal starts near top (5°), grows to bottom (80°), returns.
        let thresholds = RepThresholds(
            topAngleDegrees: 10,
            bottomAngleDegrees: 70,
            minDwellSeconds: 0.01,
            minRepSeconds: 0.05,
            maxRepSeconds: 10
        )
        let machine = RepStateMachine(thresholds: thresholds)

        var t: TimeInterval = 0
        func tick(_ angle: Double) -> RepStateMachine.Output {
            let out = machine.process(angle: angle, timestamp: t, qualityIssues: [], qualityScore: 1)
            t += 0.1
            return out
        }

        _ = tick(5)
        _ = tick(20)
        _ = tick(45)
        _ = tick(75)
        _ = tick(70)
        _ = tick(40)
        _ = tick(8)
        XCTAssertEqual(machine.repCount, 1)
    }

    func test_multipleReps_accumulate() {
        let thresholds = RepThresholds(
            topAngleDegrees: 165,
            bottomAngleDegrees: 100,
            minDwellSeconds: 0.01,
            minRepSeconds: 0.05,
            maxRepSeconds: 10
        )
        let machine = RepStateMachine(thresholds: thresholds)

        var t: TimeInterval = 0
        let angles: [Double] = [
            170, 140, 100, 95, 130, 170,
            170, 135, 95, 90, 120, 170,
            170, 150, 110, 95, 130, 170,
        ]
        for angle in angles {
            _ = machine.process(angle: angle, timestamp: t, qualityIssues: [], qualityScore: 1)
            t += 0.1
        }
        XCTAssertEqual(machine.repCount, 3)
    }
}
