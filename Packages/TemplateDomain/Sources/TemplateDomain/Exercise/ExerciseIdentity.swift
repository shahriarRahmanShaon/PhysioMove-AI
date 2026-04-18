import Foundation

/// Body regions the catalog is grouped by. Matches the on-screen region grid.
public enum BodyRegion: String, CaseIterable, Sendable, Hashable, Codable, Identifiable {
    case neck
    case shoulder
    case posture
    case lowerBack
    case hipKnee
    case ankle
    case balance
    case breathing

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .neck: return "Neck"
        case .shoulder: return "Shoulder"
        case .posture: return "Posture"
        case .lowerBack: return "Lower Back"
        case .hipKnee: return "Hip & Knee"
        case .ankle: return "Ankle"
        case .balance: return "Balance"
        case .breathing: return "Breathing"
        }
    }

    public var symbolName: String {
        switch self {
        case .neck: return "figure.mind.and.body"
        case .shoulder: return "figure.arms.open"
        case .posture: return "figure.stand"
        case .lowerBack: return "figure.core.training"
        case .hipKnee: return "figure.strengthtraining.functional"
        case .ankle: return "figure.walk"
        case .balance: return "figure.yoga"
        case .breathing: return "wind"
        }
    }
}

/// Stable identifier for an exercise, namespaced by region.
///
/// Example: `hipKnee.squat`, `posture.forward_bend`.
public struct ExerciseID: Hashable, Sendable, Codable, RawRepresentable {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public init(region: BodyRegion, slug: String) {
        self.rawValue = "\(region.rawValue).\(slug)"
    }
}

/// Preferred camera orientation/mode per exercise.
public enum CameraPreference: String, Sendable, Codable {
    case frontSelf
    case backRear
    case side
}

/// Static metadata about an exercise — title, tutorial media, reps, etc.
public struct ExerciseMetadata: Hashable, Sendable, Codable, Identifiable {
    public let id: ExerciseID
    public let region: BodyRegion
    public let title: String
    public let shortSummary: String
    public let longDescription: String
    public let targetReps: Int
    public let tutorialVideoName: String?
    public let tutorialGIFName: String?
    public let camera: CameraPreference
    public let contraindications: [String]
    public let symbolName: String

    public init(
        id: ExerciseID,
        region: BodyRegion,
        title: String,
        shortSummary: String,
        longDescription: String,
        targetReps: Int,
        tutorialVideoName: String? = nil,
        tutorialGIFName: String? = nil,
        camera: CameraPreference = .frontSelf,
        contraindications: [String] = [],
        symbolName: String = "figure.walk"
    ) {
        self.id = id
        self.region = region
        self.title = title
        self.shortSummary = shortSummary
        self.longDescription = longDescription
        self.targetReps = targetReps
        self.tutorialVideoName = tutorialVideoName
        self.tutorialGIFName = tutorialGIFName
        self.camera = camera
        self.contraindications = contraindications
        self.symbolName = symbolName
    }
}
