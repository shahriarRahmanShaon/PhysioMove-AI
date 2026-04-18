import Foundation

/// Exponential moving average smoother used to de-noise landmark-derived angles.
public struct AngleSmoother {
    public var alpha: Double
    private var value: Double?

    public init(alpha: Double = 0.35) {
        self.alpha = max(0.01, min(1, alpha))
    }

    public mutating func reset() { value = nil }

    public mutating func update(_ sample: Double) -> Double {
        guard !sample.isNaN else { return value ?? sample }
        if let v = value {
            let next = alpha * sample + (1 - alpha) * v
            value = next
            return next
        } else {
            value = sample
            return sample
        }
    }

    public var current: Double? { value }
}
