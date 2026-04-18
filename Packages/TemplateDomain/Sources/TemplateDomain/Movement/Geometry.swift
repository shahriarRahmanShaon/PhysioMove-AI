import Foundation

public struct Vector2D: Hashable, Sendable {
    public let x: Double
    public let y: Double

    public init(x: Double, y: Double) {
        self.x = x
        self.y = y
    }

    public static func - (lhs: Vector2D, rhs: Vector2D) -> Vector2D {
        Vector2D(x: lhs.x - rhs.x, y: lhs.y - rhs.y)
    }

    public var magnitude: Double { (x * x + y * y).squareRoot() }

    public func dot(_ other: Vector2D) -> Double { x * other.x + y * other.y }
}

public enum AngleMath {
    /// Interior angle at vertex `b` formed by segments a-b and c-b in degrees (0...180).
    public static func angleDegrees(a: Vector2D, b: Vector2D, c: Vector2D) -> Double {
        let ab = a - b
        let cb = c - b
        let magProduct = ab.magnitude * cb.magnitude
        guard magProduct > 1e-6 else { return .nan }
        let cosine = max(-1, min(1, ab.dot(cb) / magProduct))
        return acos(cosine) * 180.0 / .pi
    }

    /// Signed angle of segment a->b relative to horizontal (positive x) in degrees.
    public static func segmentAngleDegrees(from a: Vector2D, to b: Vector2D) -> Double {
        let delta = b - a
        return atan2(delta.y, delta.x) * 180.0 / .pi
    }

    /// Angle of segment a->b relative to vertical axis in degrees, always 0...180.
    /// Useful for trunk lean / forward bend flexion heuristics.
    public static func angleFromVerticalDegrees(from a: Vector2D, to b: Vector2D) -> Double {
        let delta = b - a
        return abs(atan2(delta.x, -delta.y) * 180.0 / .pi)
    }
}
