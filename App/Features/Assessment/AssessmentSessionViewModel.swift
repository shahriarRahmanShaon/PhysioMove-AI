import Combine
import Foundation
import SwiftUI
import TemplateData
import TemplateDomain

#if canImport(AVFoundation)
import AVFoundation
#endif

@MainActor
final class AssessmentSessionViewModel: ObservableObject {
    @Published var snapshot: SessionFrameSnapshot?
    @Published var completion: CompletionPayload?
    @Published var isUsingCamera: Bool = false
    @Published var isUsingFallback: Bool = false

    private weak var appController: AppController?
    private var metadata: ExerciseMetadata?
    private(set) var engine: ExerciseSessionEngine?
    private var cancellables: Set<AnyCancellable> = []

    struct CompletionPayload: Identifiable {
        let id = UUID()
        let result: AssessmentResult
    }

#if canImport(AVFoundation) && (os(iOS) || os(visionOS) || os(macOS))
    var captureSession: AVCaptureSession? {
        engine?.captureSessionForPreview
    }

    var previewIsMirrored: Bool {
        engine?.previewIsMirrored ?? false
    }
#endif

    func configure(appController: AppController, metadata: ExerciseMetadata) {
        self.appController = appController
        self.metadata = metadata
    }

    func start() async {
        stop()
        guard let appController, let metadata else { return }
        guard let engine = appController.makeSessionEngine(for: metadata.id) else { return }
        self.engine = engine

        engine.$snapshot
            .receive(on: RunLoop.main)
            .sink { [weak self] snapshot in
                self?.snapshot = snapshot
            }
            .store(in: &cancellables)

        engine.$finalResult
            .compactMap { $0 }
            .receive(on: RunLoop.main)
            .sink { [weak self] result in
                self?.completion = CompletionPayload(result: result)
            }
            .store(in: &cancellables)

        engine.$isUsingCamera
            .receive(on: RunLoop.main)
            .assign(to: &$isUsingCamera)

        engine.$isUsingFallback
            .receive(on: RunLoop.main)
            .assign(to: &$isUsingFallback)

        await engine.start()
    }

    func restart() async {
        stop()
        await start()
    }

    func stop() {
        engine?.stop()
        cancellables.removeAll()
        engine = nil
    }
}
