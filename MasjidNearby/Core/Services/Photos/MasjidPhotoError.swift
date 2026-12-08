import Foundation

enum MasjidPhotoError: LocalizedError, Sendable {
    case unreadableImage
    case encodingFailed

    var errorDescription: String? {
        switch self {
        case .unreadableImage: "That photo couldn't be opened. Try another one."
        case .encodingFailed: "That photo couldn't be prepared for upload. Try another one."
        }
    }
}
