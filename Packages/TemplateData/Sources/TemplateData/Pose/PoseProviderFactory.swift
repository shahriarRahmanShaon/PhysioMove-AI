import Foundation
import TemplateDomain

/// Centralized selector that picks the best available pose backend.
///
/// Real-device rule: prefer Vision (or MediaPipe once wired in), which owns
/// the camera. If the device/permission denies the camera at runtime, the
/// provider itself falls back to a simulated stream and sets
/// `didFallback = true` so the UI can tell the user.
///
/// Simulator rule: simulators have no camera, so go straight to the
/// simulated provider. This keeps previews and UI testing useful.
public enum PoseProviderFactory {
    public static func make(
        configuration: TemplateDataConfiguration,
        exerciseHint: ExerciseID? = nil
    ) -> PoseProvider {
        let simulatedMode = simulatedMode(for: exerciseHint)

#if targetEnvironment(simulator)
        return SimulatedPoseProvider(mode: simulatedMode)
#else
        switch configuration.preferredPoseProvider {
        case .mediaPipe where configuration.enableMediaPipe:
            // Future: return MediaPipePoseProvider() once wired in.
            return VisionPoseProvider(camera: configuration.defaultCamera, fallbackMode: simulatedMode)
        case .mediaPipe, .vision:
            return VisionPoseProvider(camera: configuration.defaultCamera, fallbackMode: simulatedMode)
        }
#endif
    }

    private static func simulatedMode(for id: ExerciseID?) -> SimulatedPoseProvider.Mode {
        guard let id else { return .squat }
        switch id.rawValue {
        case ForwardBendConfig.exerciseID.rawValue: return .forwardBend
        case LegRaiseConfig.exerciseID.rawValue: return .legRaise
        case ArmRaiseConfig.exerciseID.rawValue: return .armRaise
        default: return .squat
        }
    }
}
