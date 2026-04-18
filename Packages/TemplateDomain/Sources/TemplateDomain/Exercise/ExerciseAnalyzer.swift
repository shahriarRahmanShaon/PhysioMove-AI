import Foundation

/// Lifecycle phase of a repetition inside an exercise.
public enum RepPhase: String, Sendable, Codable {
    case idle
    case preparing
    case descending
    case bottom
    case ascending
    case top
}

/// A single rep event produced when the state machine closes a repetition.
public struct RepEvent: Hashable, Sendable, Codable {
    public let index: Int
    public let startTimestamp: TimeInterval
    public let endTimestamp: TimeInterval
    public let peakAngleDegrees: Double
    public let qualityScore: Double
    public let issues: [QualityIssue]

    public init(
        index: Int,
        startTimestamp: TimeInterval,
        endTimestamp: TimeInterval,
        peakAngleDegrees: Double,
        qualityScore: Double,
        issues: [QualityIssue]
    ) {
        self.index = index
        self.startTimestamp = startTimestamp
        self.endTimestamp = endTimestamp
        self.peakAngleDegrees = peakAngleDegrees
        self.qualityScore = qualityScore
        self.issues = issues
    }
}

/// Coarse quality flags the engine can emit during a rep.
public enum QualityIssue: String, Sendable, Codable, Hashable {
    case insufficientDepth
    case excessiveLean
    case asymmetry
    case unstableBalance
    case tooFast
    case tooSlow
    case outOfFrame
    case lowConfidence
}

/// Stream output for each pose frame the analyzer consumes.
public struct ExerciseFrameResult: Sendable, Codable {
    public let phase: RepPhase
    public let primaryAngleDegrees: Double?
    public let repCount: Int
    public let completedRep: RepEvent?
    public let liveIssues: [QualityIssue]
    public let guidance: String?

    public init(
        phase: RepPhase,
        primaryAngleDegrees: Double?,
        repCount: Int,
        completedRep: RepEvent?,
        liveIssues: [QualityIssue],
        guidance: String?
    ) {
        self.phase = phase
        self.primaryAngleDegrees = primaryAngleDegrees
        self.repCount = repCount
        self.completedRep = completedRep
        self.liveIssues = liveIssues
        self.guidance = guidance
    }
}

/// Aggregated analysis result produced when a session ends.
public struct ExerciseAnalysisResult: Sendable, Codable {
    public let exerciseID: ExerciseID
    public let completedReps: Int
    public let targetReps: Int
    public let rom: ROMSummary
    public let reps: [RepEvent]
    public let averageQualityScore: Double
    public let dominantIssues: [QualityIssue]
    public let durationSeconds: Double

    public init(
        exerciseID: ExerciseID,
        completedReps: Int,
        targetReps: Int,
        rom: ROMSummary,
        reps: [RepEvent],
        averageQualityScore: Double,
        dominantIssues: [QualityIssue],
        durationSeconds: Double
    ) {
        self.exerciseID = exerciseID
        self.completedReps = completedReps
        self.targetReps = targetReps
        self.rom = rom
        self.reps = reps
        self.averageQualityScore = averageQualityScore
        self.dominantIssues = dominantIssues
        self.durationSeconds = durationSeconds
    }
}

/// Stable protocol all exercise analyzers implement. The backend (rule-based
/// math or ML) lives behind this, so the app layer never changes when a given
/// exercise migrates from rules to a model.
public protocol ExerciseAnalyzer: AnyObject {
    var exerciseID: ExerciseID { get }
    var metadata: ExerciseMetadata { get }

    /// Reset all in-memory state before a new session.
    func reset()

    /// Process one pose frame and return a frame-level result.
    func process(pose: BodyPose) -> ExerciseFrameResult

    /// Produce the final analysis for the current session (safe to call multiple times).
    func finalize() -> ExerciseAnalysisResult
}

/// Selector over the analysis backend per exercise. Exercises start as
/// `.ruleBased` in the MVP and can flip to `.modelBased` later without any
/// changes to the UI, registry, or orchestration layers.
public enum AnalyzerBackendKind: String, Sendable, Codable, Hashable {
    case ruleBased
    case modelBased
}

/// Factory contract the registry uses to instantiate a given exercise's analyzer.
public protocol ExerciseAnalyzerFactory: Sendable {
    var exerciseID: ExerciseID { get }
    var metadata: ExerciseMetadata { get }
    var supportedBackends: [AnalyzerBackendKind] { get }

    func makeAnalyzer(backend: AnalyzerBackendKind) -> ExerciseAnalyzer
}
