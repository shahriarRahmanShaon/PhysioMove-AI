import Foundation
import TemplateDomain

public struct TemplateDataConfiguration: Sendable {
    public var preferredPoseProvider: PoseProviderKind
    public var enableMediaPipe: Bool
    public var defaultCamera: CameraPreference

    public init(
        preferredPoseProvider: PoseProviderKind = .vision,
        enableMediaPipe: Bool = false,
        defaultCamera: CameraPreference = .frontSelf
    ) {
        self.preferredPoseProvider = preferredPoseProvider
        self.enableMediaPipe = enableMediaPipe
        self.defaultCamera = defaultCamera
    }
}
