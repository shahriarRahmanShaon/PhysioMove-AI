import Foundation

/// A range-of-motion snapshot for a single tracked joint/axis.
public struct ROMMetric: Hashable, Sendable, Codable {
    public let jointLabel: String
    public let minAngleDegrees: Double
    public let maxAngleDegrees: Double
    public let lastAngleDegrees: Double

    public init(
        jointLabel: String,
        minAngleDegrees: Double,
        maxAngleDegrees: Double,
        lastAngleDegrees: Double
    ) {
        self.jointLabel = jointLabel
        self.minAngleDegrees = minAngleDegrees
        self.maxAngleDegrees = maxAngleDegrees
        self.lastAngleDegrees = lastAngleDegrees
    }

    public var rangeDegrees: Double { maxAngleDegrees - minAngleDegrees }
}

/// Aggregated ROM summary for an entire exercise session.
public struct ROMSummary: Hashable, Sendable, Codable {
    public let metrics: [ROMMetric]

    public init(metrics: [ROMMetric]) {
        self.metrics = metrics
    }

    public static let empty = ROMSummary(metrics: [])
}
