import AVFoundation
import CoreImage

/// Turns the camera's video frames into images for the SwiftUI preview.
final class CameraFrameDelegate: NSObject, AVCaptureVideoDataOutputSampleBufferDelegate, @unchecked Sendable {
    // @unchecked: `continuation` is only touched on the camera's serial queue, which is both
    // `CameraService`'s executor and the queue AVFoundation calls this delegate on.
    var continuation: AsyncStream<CameraFrame>.Continuation?
    private let context = CIContext()

    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer,
                       from connection: AVCaptureConnection) {
        guard let continuation, let pixelBuffer = sampleBuffer.imageBuffer else { return }
        let image = CIImage(cvPixelBuffer: pixelBuffer)
        guard let cgImage = context.createCGImage(image, from: image.extent) else { return }
        continuation.yield(CameraFrame(image: cgImage))
    }
}
