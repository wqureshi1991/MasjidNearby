import AVFoundation
import Foundation

/// The back camera, for SwiftUI: preview frames as images, and full-quality photos.
///
/// AVFoundation calls its delegates on a dispatch queue, so this actor runs on one serial queue
/// that is also its executor: setup, frames and photos never race, and nothing blocks the main
/// actor. This is a documented exception to AGENTS.md's no-GCD rule, and the pattern Apple's
/// own camera sample uses.
actor CameraService: CameraCapturing {
    private let queue = DispatchSerialQueue(label: "com.waqarqureshi.MasjidNearby.camera")
    nonisolated var unownedExecutor: UnownedSerialExecutor {
        queue.asUnownedSerialExecutor()
    }

    private let session = AVCaptureSession()
    private let photoOutput = AVCapturePhotoOutput()
    private let videoOutput = AVCaptureVideoDataOutput()
    private let frameDelegate = CameraFrameDelegate()
    /// Kept alive until its photo arrives: the photo output doesn't retain it.
    private var photoDelegate: CameraPhotoDelegate?
    private var isConfigured = false

    nonisolated func isAvailable() -> Bool {
        Self.backCamera() != nil
    }

    nonisolated func authorization() -> CameraAuthorization {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized: .authorized
        case .notDetermined: .notDetermined
        case .denied, .restricted: .denied
        @unknown default: .denied
        }
    }

    nonisolated func requestAccess() async -> Bool {
        await AVCaptureDevice.requestAccess(for: .video)
    }

    func start() throws -> AsyncStream<CameraFrame> {
        try configure()
        // Only the newest frame matters for a preview; older ones are dropped.
        let (stream, continuation) = AsyncStream.makeStream(of: CameraFrame.self, bufferingPolicy: .bufferingNewest(1))
        frameDelegate.continuation?.finish()
        frameDelegate.continuation = continuation
        if !session.isRunning {
            session.startRunning()
        }
        return stream
    }

    func stop() {
        frameDelegate.continuation?.finish()
        frameDelegate.continuation = nil
        if session.isRunning {
            session.stopRunning()
        }
    }

    func capturePhoto() async throws -> Data {
        guard session.isRunning, photoDelegate == nil else { throw CameraError.notRunning }
        defer { photoDelegate = nil }
        return try await withCheckedThrowingContinuation { continuation in
            let delegate = CameraPhotoDelegate(continuation: continuation)
            photoDelegate = delegate
            photoOutput.capturePhoto(with: AVCapturePhotoSettings(), delegate: delegate)
        }
    }

    // MARK: - Private

    private func configure() throws {
        guard !isConfigured else { return }
        guard let device = Self.backCamera() else { throw CameraError.unavailable }
        let input = try AVCaptureDeviceInput(device: device)

        session.beginConfiguration()
        defer { session.commitConfiguration() }
        session.sessionPreset = .photo
        guard session.canAddInput(input), session.canAddOutput(photoOutput), session.canAddOutput(videoOutput) else {
            throw CameraError.unavailable
        }
        session.addInput(input)
        session.addOutput(photoOutput)
        session.addOutput(videoOutput)
        videoOutput.alwaysDiscardsLateVideoFrames = true
        videoOutput.setSampleBufferDelegate(frameDelegate, queue: queue)

        // The sensor is landscape; the app is portrait only, so turn both preview and photo upright.
        for connection in [videoOutput.connection(with: .video), photoOutput.connection(with: .video)] {
            if let connection, connection.isVideoRotationAngleSupported(90) {
                connection.videoRotationAngle = 90
            }
        }
        isConfigured = true
    }

    private static func backCamera() -> AVCaptureDevice? {
        AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back)
    }
}
