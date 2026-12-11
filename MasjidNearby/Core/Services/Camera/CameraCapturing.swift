import Foundation

/// A camera that previews as a stream of frames and takes full-quality photos.
protocol CameraCapturing: Sendable {
    /// Whether the device has a back camera. The simulator has none.
    func isAvailable() async -> Bool
    func authorization() async -> CameraAuthorization
    /// Shows the system prompt if the user hasn't been asked yet. Returns whether access is allowed.
    func requestAccess() async -> Bool
    /// Starts the camera. The stream yields preview frames, newest only, until `stop()`.
    func start() async throws -> AsyncStream<CameraFrame>
    func stop() async
    /// Takes a photo and returns it encoded (HEIC or JPEG), oriented for portrait.
    func capturePhoto() async throws -> Data
}
