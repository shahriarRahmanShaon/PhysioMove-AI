import Foundation
import TemplateData
import TemplateDomain

struct AppConfiguration: Sendable {
    var preferredPoseProvider: PoseProviderKind
    var enableMediaPipe: Bool
    var defaultCamera: CameraPreference

    static let `default` = AppConfiguration(
        preferredPoseProvider: .vision,
        enableMediaPipe: false,
        defaultCamera: .frontSelf
    )

    var templateDataConfiguration: TemplateDataConfiguration {
        TemplateDataConfiguration(
            preferredPoseProvider: preferredPoseProvider,
            enableMediaPipe: enableMediaPipe,
            defaultCamera: defaultCamera
        )
    }
}
