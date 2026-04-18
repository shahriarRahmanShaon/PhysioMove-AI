import XCTest
@testable import TemplateDomain

final class AngleMathTests: XCTestCase {
    func test_rightAngle_is90Degrees() {
        let a = Vector2D(x: 0, y: 0)
        let b = Vector2D(x: 1, y: 0)
        let c = Vector2D(x: 1, y: 1)
        let angle = AngleMath.angleDegrees(a: a, b: b, c: c)
        XCTAssertEqual(angle, 90, accuracy: 0.01)
    }

    func test_straightLine_is180Degrees() {
        let a = Vector2D(x: 0, y: 0)
        let b = Vector2D(x: 1, y: 0)
        let c = Vector2D(x: 2, y: 0)
        let angle = AngleMath.angleDegrees(a: a, b: b, c: c)
        XCTAssertEqual(angle, 180, accuracy: 0.01)
    }

    func test_angleFromVertical_uprightIsZero() {
        let hips = Vector2D(x: 0.5, y: 0.6)
        let shoulders = Vector2D(x: 0.5, y: 0.3)
        let angle = AngleMath.angleFromVerticalDegrees(from: hips, to: shoulders)
        XCTAssertEqual(angle, 0, accuracy: 0.5)
    }

    func test_angleFromVertical_horizontalIs90() {
        let hips = Vector2D(x: 0.5, y: 0.6)
        let shoulders = Vector2D(x: 0.9, y: 0.6)
        let angle = AngleMath.angleFromVerticalDegrees(from: hips, to: shoulders)
        XCTAssertEqual(angle, 90, accuracy: 0.5)
    }

    func test_angleFromVertical_forwardBend() {
        let hips = Vector2D(x: 0.5, y: 0.6)
        let shoulders = Vector2D(x: 0.7, y: 0.4)
        let angle = AngleMath.angleFromVerticalDegrees(from: hips, to: shoulders)
        XCTAssertEqual(angle, 45, accuracy: 0.5)
    }
}
