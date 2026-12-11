import AVFoundation

/// Receives one captured photo and hands its data back to the waiting caller.
final class CameraPhotoDelegate: NSObject, AVCapturePhotoCaptureDelegate, @unchecked Sendable {
    // @unchecked: AVFoundation calls these in order for one capture; `continuation` is
    // resumed at most once and cleared under `lock`.
    private let lock = NSLock()
    private var continuation: CheckedContinuation<Data, any Error>?

    init(continuation: CheckedContinuation<Data, any Error>) {
        self.continuation = continuation
    }

    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto,
                     error: (any Error)?) {
        if let error {
            finish(.failure(CameraError.captureFailed(error.localizedDescription)))
        } else if let data = photo.fileDataRepresentation() {
            finish(.success(data))
        } else {
            finish(.failure(CameraError.captureFailed("no image data")))
        }
    }

    func photoOutput(_ output: AVCapturePhotoOutput, didFinishCaptureFor resolvedSettings: AVCaptureResolvedPhotoSettings,
                     error: (any Error)?) {
        // Normally the photo has been delivered by now; this catches a capture that failed early.
        finish(.failure(CameraError.captureFailed(error?.localizedDescription ?? "the capture ended without a photo")))
    }

    private func finish(_ result: Result<Data, any Error>) {
        let pending = lock.withLock {
            let taken = continuation
            continuation = nil
            return taken
        }
        pending?.resume(with: result)
    }
}
