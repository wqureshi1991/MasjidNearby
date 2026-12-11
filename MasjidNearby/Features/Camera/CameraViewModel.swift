import Foundation
import ImageIO
import Observation

/// The camera screen: asks for access, shows the live preview, takes a photo, and lets the
/// admin retake it or use it.
@MainActor
@Observable
final class CameraViewModel {
    enum Mode: Sendable {
        /// A printed monthly timetable, framed by a guide.
        case timetable
        /// A photo of the masjid itself.
        case masjidPhoto
    }

    enum State: Equatable {
        case starting
        case denied
        case unavailable
        case live
        case captured(Data)
        case failed(String)
    }

    let mode: Mode
    private(set) var state: State = .starting
    /// The newest preview frame while live.
    private(set) var frame: CGImage?
    /// A small, upright copy of the captured photo to review.
    private(set) var capturedPreview: CGImage?
    private(set) var isCapturing = false

    @ObservationIgnored var onUsePhoto: (@MainActor (Data) -> Void)?
    @ObservationIgnored var onCancel: (@MainActor () -> Void)?

    private let camera: any CameraCapturing
    @ObservationIgnored private var frameTask: Task<Void, Never>?

    init(mode: Mode, camera: any CameraCapturing) {
        self.mode = mode
        self.camera = camera
    }

    var guideText: String? {
        switch mode {
        case .timetable: "Fit the whole timetable inside the frame"
        case .masjidPhoto: nil
        }
    }

    /// Checks for a camera and access, asking the first time, then starts the preview.
    func start() async {
        guard state == .starting else { return }
        guard await camera.isAvailable() else {
            state = .unavailable
            return
        }
        if await camera.authorization() == .notDetermined {
            _ = await camera.requestAccess()
        }
        guard await camera.authorization() == .authorized else {
            state = .denied
            return
        }
        do {
            let frames = try await camera.start()
            state = .live
            frameTask = Task { [weak self] in
                for await frame in frames {
                    self?.frame = frame.image
                }
            }
        } catch {
            state = .failed(error.localizedDescription)
        }
    }

    func capture() async {
        guard state == .live, !isCapturing else { return }
        isCapturing = true
        defer { isCapturing = false }
        do {
            let data = try await camera.capturePhoto()
            capturedPreview = Self.preview(of: data)
            state = .captured(data)
        } catch {
            state = .failed(error.localizedDescription)
        }
    }

    /// Back to the live preview, from a captured photo or a failed capture.
    func retake() {
        switch state {
        case .captured, .failed:
            capturedPreview = nil
            state = .live
        case .starting, .denied, .unavailable, .live:
            break
        }
    }

    func usePhoto() async {
        guard case .captured(let data) = state else { return }
        await stop()
        onUsePhoto?(data)
    }

    func cancel() async {
        await stop()
        onCancel?()
    }

    func stop() async {
        frameTask?.cancel()
        frameTask = nil
        await camera.stop()
    }

    private static func preview(of data: Data) -> CGImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: 1_200,
        ]
        return CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
    }
}
