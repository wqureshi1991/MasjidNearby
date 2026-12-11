import Foundation

enum CameraError: LocalizedError, Sendable, Equatable {
    case unavailable
    case notRunning
    case captureFailed(String)

    var errorDescription: String? {
        switch self {
        case .unavailable: "The camera isn't available on this device."
        case .notRunning: "The camera isn't ready yet. Try again."
        case .captureFailed(let reason): "The photo couldn't be taken: \(reason)"
        }
    }
}
