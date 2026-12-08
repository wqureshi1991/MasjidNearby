import Foundation

/// Stores each masjid's photo. Implementations throw `RepositoryError`.
protocol MasjidPhotoStore: Sendable {
    /// Saves `jpegData` as the masjid's photo, replacing any earlier one, and returns the URL
    /// to show it from. Each upload returns a new URL, so cached copies of the old photo aren't reused.
    func uploadPhoto(_ jpegData: Data, masjidID: String) async throws -> URL
    /// Removes the masjid's photo. Succeeds if there is none.
    func deletePhoto(masjidID: String) async throws
}
