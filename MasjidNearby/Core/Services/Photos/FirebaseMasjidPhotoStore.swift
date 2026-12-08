import FirebaseStorage
import Foundation

/// Masjid photos in Cloud Storage for Firebase, at `masjids/{id}/photo.jpg`.
/// The only type that talks to FirebaseStorage; `storage.rules` limits writes to the masjid's admins.
struct FirebaseMasjidPhotoStore: MasjidPhotoStore {
    static func path(for masjidID: String) -> String {
        "masjids/\(masjidID)/photo.jpg"
    }

    func uploadPhoto(_ jpegData: Data, masjidID: String) async throws -> URL {
        let reference = Storage.storage().reference(withPath: Self.path(for: masjidID))
        let metadata = StorageMetadata()
        metadata.contentType = "image/jpeg"
        do {
            _ = try await reference.putDataAsync(jpegData, metadata: metadata)
            // The download URL carries a new token after each upload.
            return try await reference.downloadURL()
        } catch {
            throw RepositoryError.unknown(error.localizedDescription)
        }
    }

    func deletePhoto(masjidID: String) async throws {
        let reference = Storage.storage().reference(withPath: Self.path(for: masjidID))
        do {
            try await reference.delete()
        } catch let error as NSError where error.code == StorageErrorCode.objectNotFound.rawValue {
            return
        } catch {
            throw RepositoryError.unknown(error.localizedDescription)
        }
    }
}
