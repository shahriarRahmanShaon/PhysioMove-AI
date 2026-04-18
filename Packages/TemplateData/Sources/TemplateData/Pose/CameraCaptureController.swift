import Foundation
import TemplateDomain

#if canImport(AVFoundation)
import AVFoundation
#endif

#if canImport(CoreMedia)
import CoreMedia
#endif

#if canImport(CoreVideo)
import CoreVideo
#endif

#if canImport(AVFoundation) && (os(iOS) || os(visionOS) || os(macOS))

/// Thin wrapper around `AVCaptureSession` so the pose providers never touch
/// AVFoundation directly. Handles permission, device selection, and frame
/// delivery via an injected closure. Works on iOS, visionOS, and macOS.
final class CameraCaptureController: NSObject, @unchecked Sendable {
    let session = AVCaptureSession()
    private let queue = DispatchQueue(label: "com.physiomove.camera.queue")
    private let preferredCamera: CameraPreference
    private var frameHandler: ((CVPixelBuffer, CGImagePropertyOrientation) -> Void)?
    private var currentOrientation: CGImagePropertyOrientation = .up
    private var isMirrored: Bool = false

    init(preferredCamera: CameraPreference) {
        self.preferredCamera = preferredCamera
    }

    func start(_ handler: @escaping (CVPixelBuffer, CGImagePropertyOrientation) -> Void) async throws {
        self.frameHandler = handler
        try await requestAuthorization()
        try configureSession()
        await withCheckedContinuation { (cont: CheckedContinuation<Void, Never>) in
            queue.async { [weak self] in
                self?.session.startRunning()
                cont.resume()
            }
        }
    }

    func stop() {
        queue.async { [weak self] in
            self?.session.stopRunning()
        }
    }

    /// Expose whether the camera is mirrored so the UI preview can flip back.
    var previewIsMirrored: Bool { isMirrored }

    private func requestAuthorization() async throws {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized: return
        case .denied, .restricted: throw PoseProviderError.permissionDenied
        case .notDetermined:
            let granted = await AVCaptureDevice.requestAccess(for: .video)
            if !granted { throw PoseProviderError.permissionDenied }
        @unknown default: throw PoseProviderError.permissionDenied
        }
    }

    private func configureSession() throws {
        session.beginConfiguration()
        defer { session.commitConfiguration() }

#if os(iOS) || os(visionOS)
        if session.canSetSessionPreset(.hd1280x720) {
            session.sessionPreset = .hd1280x720
        }
#else
        if session.canSetSessionPreset(.high) {
            session.sessionPreset = .high
        }
#endif

        guard let device = chooseDevice() else {
            throw PoseProviderError.cameraUnavailable
        }
        let input: AVCaptureDeviceInput
        do {
            input = try AVCaptureDeviceInput(device: device)
        } catch {
            throw PoseProviderError.cameraUnavailable
        }
        session.inputs.forEach { session.removeInput($0) }
        if session.canAddInput(input) {
            session.addInput(input)
        }

        let output = AVCaptureVideoDataOutput()
        output.alwaysDiscardsLateVideoFrames = true
        output.videoSettings = [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
        ]
        output.setSampleBufferDelegate(self, queue: queue)
        session.outputs.forEach { session.removeOutput($0) }
        if session.canAddOutput(output) {
            session.addOutput(output)
        }

#if os(iOS) || os(visionOS)
        if let connection = output.connection(with: .video) {
            if connection.isVideoOrientationSupported {
                connection.videoOrientation = .portrait
            }
            if device.position == .front, connection.isVideoMirroringSupported {
                connection.automaticallyAdjustsVideoMirroring = false
                connection.isVideoMirrored = true
                self.isMirrored = true
            }
            currentOrientation = .up
        }
#else
        if let connection = output.connection(with: .video) {
            // On macOS built-in cameras are typically mirrored for the user.
            if device.position == .front, connection.isVideoMirroringSupported {
                connection.automaticallyAdjustsVideoMirroring = false
                connection.isVideoMirrored = true
                self.isMirrored = true
            }
            currentOrientation = .up
        }
#endif
    }

    private func chooseDevice() -> AVCaptureDevice? {
#if os(iOS) || os(visionOS)
        let position: AVCaptureDevice.Position
        switch preferredCamera {
        case .frontSelf: position = .front
        case .backRear, .side: position = .back
        }
        let discovery = AVCaptureDevice.DiscoverySession(
            deviceTypes: [.builtInWideAngleCamera],
            mediaType: .video,
            position: position
        )
        return discovery.devices.first ?? AVCaptureDevice.default(for: .video)
#else
        let types: [AVCaptureDevice.DeviceType] = {
            if #available(macOS 14.0, *) {
                return [.builtInWideAngleCamera, .external, .continuityCamera, .deskViewCamera]
            } else {
                return [.builtInWideAngleCamera, .external]
            }
        }()
        let discovery = AVCaptureDevice.DiscoverySession(
            deviceTypes: types,
            mediaType: .video,
            position: .unspecified
        )
        return discovery.devices.first(where: { $0.position == .front })
            ?? discovery.devices.first
            ?? AVCaptureDevice.default(for: .video)
#endif
    }
}

extension CameraCaptureController: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(
        _ output: AVCaptureOutput,
        didOutput sampleBuffer: CMSampleBuffer,
        from connection: AVCaptureConnection
    ) {
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        frameHandler?(pixelBuffer, currentOrientation)
    }
}

#endif
