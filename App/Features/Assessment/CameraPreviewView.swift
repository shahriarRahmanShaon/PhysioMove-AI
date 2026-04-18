import SwiftUI

#if canImport(AVFoundation)
import AVFoundation
#endif

#if canImport(AppKit)
import AppKit
#endif

#if canImport(UIKit)
import UIKit
#endif

#if canImport(AVFoundation) && (os(iOS) || os(visionOS))

/// iOS / visionOS live camera preview backed by `AVCaptureVideoPreviewLayer`.
struct CameraPreviewView: UIViewRepresentable {
    let session: AVCaptureSession

    func makeUIView(context: Context) -> PreviewContainer {
        let view = PreviewContainer()
        view.videoPreviewLayer.session = session
        view.videoPreviewLayer.videoGravity = .resizeAspectFill
        return view
    }

    func updateUIView(_ uiView: PreviewContainer, context: Context) {
        if uiView.videoPreviewLayer.session !== session {
            uiView.videoPreviewLayer.session = session
        }
    }

    final class PreviewContainer: UIView {
        override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
        var videoPreviewLayer: AVCaptureVideoPreviewLayer {
            layer as! AVCaptureVideoPreviewLayer
        }
    }
}

#elseif canImport(AVFoundation) && os(macOS)

/// macOS live camera preview backed by `AVCaptureVideoPreviewLayer` hosted
/// inside a layer-backed NSView.
struct CameraPreviewView: NSViewRepresentable {
    let session: AVCaptureSession

    func makeNSView(context: Context) -> PreviewContainer {
        let view = PreviewContainer()
        view.wantsLayer = true
        let previewLayer = AVCaptureVideoPreviewLayer(session: session)
        previewLayer.videoGravity = .resizeAspectFill
        view.previewLayer = previewLayer
        view.layer = previewLayer
        return view
    }

    func updateNSView(_ nsView: PreviewContainer, context: Context) {
        nsView.previewLayer?.session = session
    }

    final class PreviewContainer: NSView {
        var previewLayer: AVCaptureVideoPreviewLayer?

        override func layout() {
            super.layout()
            previewLayer?.frame = bounds
        }
    }
}

#else

struct CameraPreviewView: View {
    let session: Any?
    var body: some View {
        Color.black
    }
}

#endif
