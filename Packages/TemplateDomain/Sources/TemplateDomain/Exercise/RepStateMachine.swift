import Foundation

/// Thresholds that drive a generic two-phase rep detector.
///
/// The primary signal is a single angle (degrees). "Bottom" means the rep is
/// at its maximum flexion/depth/reach; "top" is the resting/neutral pose. The
/// direction is encoded by the relative values of `topAngleDegrees` and
/// `bottomAngleDegrees`.
public struct RepThresholds: Sendable, Hashable {
    public var topAngleDegrees: Double
    public var bottomAngleDegrees: Double
    public var minDwellSeconds: Double
    public var minRepSeconds: Double
    public var maxRepSeconds: Double

    public init(
        topAngleDegrees: Double,
        bottomAngleDegrees: Double,
        minDwellSeconds: Double = 0.1,
        minRepSeconds: Double = 0.6,
        maxRepSeconds: Double = 8.0
    ) {
        self.topAngleDegrees = topAngleDegrees
        self.bottomAngleDegrees = bottomAngleDegrees
        self.minDwellSeconds = minDwellSeconds
        self.minRepSeconds = minRepSeconds
        self.maxRepSeconds = maxRepSeconds
    }

    /// `true` when the rep's primary angle increases as it approaches the
    /// target (e.g. forward bend: trunk tilts from ~10° up to ~80°).
    public var isIncreasing: Bool { bottomAngleDegrees > topAngleDegrees }

    /// Normalized progress 0...1 indicating how close we are to the bottom pose.
    public func depthFraction(forAngle angle: Double) -> Double {
        let span = bottomAngleDegrees - topAngleDegrees
        guard abs(span) > 1e-3 else { return 0 }
        let raw = (angle - topAngleDegrees) / span
        return max(0, min(1, raw))
    }
}

/// Generic rep state machine that maps a smoothed angle signal into rep
/// events. Exercise-specific code is responsible for computing `angle` and
/// deciding which quality issues to flag — the machine itself is pure.
public final class RepStateMachine {
    public private(set) var phase: RepPhase = .idle
    public private(set) var repCount: Int = 0
    public private(set) var minAngleSeen: Double = .infinity
    public private(set) var maxAngleSeen: Double = -.infinity

    private let thresholds: RepThresholds
    private var currentRepStart: TimeInterval?
    private var currentRepPeak: Double = 0
    private var lastPhaseChange: TimeInterval = 0

    public init(thresholds: RepThresholds) {
        self.thresholds = thresholds
    }

    public func reset() {
        phase = .idle
        repCount = 0
        minAngleSeen = .infinity
        maxAngleSeen = -.infinity
        currentRepStart = nil
        currentRepPeak = 0
        lastPhaseChange = 0
    }

    public struct Output {
        public let phase: RepPhase
        public let completedRep: RepEvent?
        public let depthFraction: Double
    }

    public func process(
        angle: Double,
        timestamp: TimeInterval,
        qualityIssues: [QualityIssue],
        qualityScore: Double
    ) -> Output {
        minAngleSeen = min(minAngleSeen, angle)
        maxAngleSeen = max(maxAngleSeen, angle)

        let top = thresholds.topAngleDegrees
        let bottom = thresholds.bottomAngleDegrees
        let increasing = thresholds.isIncreasing

        let nearTop = increasing ? (angle <= top + 5) : (angle >= top - 5)
        let pastBottom = increasing ? (angle >= bottom) : (angle <= bottom)

        var completed: RepEvent?

        switch phase {
        case .idle, .top:
            if phase == .idle, nearTop {
                transition(to: .top, at: timestamp)
            } else if !nearTop, !pastBottom {
                transition(to: .descending, at: timestamp)
                currentRepStart = timestamp
                currentRepPeak = angle
            } else if pastBottom {
                transition(to: .descending, at: timestamp)
                currentRepStart = timestamp
                currentRepPeak = angle
            }

        case .preparing:
            transition(to: .descending, at: timestamp)
            currentRepStart = timestamp
            currentRepPeak = angle

        case .descending:
            if increasing ? (angle > currentRepPeak) : (angle < currentRepPeak) {
                currentRepPeak = angle
            }
            if pastBottom {
                transition(to: .bottom, at: timestamp)
            }

        case .bottom:
            if timestamp - lastPhaseChange >= thresholds.minDwellSeconds, !pastBottom {
                transition(to: .ascending, at: timestamp)
            }

        case .ascending:
            if nearTop {
                let start = currentRepStart ?? timestamp
                let duration = timestamp - start
                var issues = qualityIssues
                if duration < thresholds.minRepSeconds { issues.append(.tooFast) }
                if duration > thresholds.maxRepSeconds { issues.append(.tooSlow) }

                repCount += 1
                completed = RepEvent(
                    index: repCount,
                    startTimestamp: start,
                    endTimestamp: timestamp,
                    peakAngleDegrees: currentRepPeak,
                    qualityScore: qualityScore,
                    issues: issues
                )
                currentRepStart = nil
                currentRepPeak = 0
                transition(to: .top, at: timestamp)
            }
        }

        return Output(
            phase: phase,
            completedRep: completed,
            depthFraction: thresholds.depthFraction(forAngle: angle)
        )
    }

    private func transition(to newPhase: RepPhase, at timestamp: TimeInterval) {
        guard newPhase != phase else { return }
        phase = newPhase
        lastPhaseChange = timestamp
    }
}
