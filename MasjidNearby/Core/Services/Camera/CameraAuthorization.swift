import Foundation

/// Whether the app may use the camera.
enum CameraAuthorization: Sendable, Equatable {
    case notDetermined
    case denied
    case authorized
}
