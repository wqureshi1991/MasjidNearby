import CoreGraphics

/// One preview frame from the camera.
struct CameraFrame: @unchecked Sendable {
    // @unchecked: CGImage is immutable once created, so sharing it across actors is safe.
    let image: CGImage
}
