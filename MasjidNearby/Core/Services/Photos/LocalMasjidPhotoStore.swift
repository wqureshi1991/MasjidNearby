import Foundation

/// Keeps masjid photos as files on the device. Used by tests, and by the app when Firebase
/// isn't configured, so the photo flow can be tried in the simulator.
actor LocalMasjidPhotoStore: MasjidPhotoStore {
    private let directory: URL
    private var files: [String: URL] = [:]

    init(directory: URL = .temporaryDirectory.appending(path: "MasjidPhotos", directoryHint: .isDirectory)) {
        self.directory = directory
    }

    func uploadPhoto(_ jpegData: Data, masjidID: String) throws -> URL {
        do {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            // A new name each time, like a fresh download URL, so views don't show a cached copy.
            let file = directory.appending(path: "\(masjidID)-\(UUID().uuidString).jpg")
            try jpegData.write(to: file, options: .atomic)
            if let previous = files[masjidID] {
                try? FileManager.default.removeItem(at: previous)
            }
            files[masjidID] = file
            return file
        } catch {
            throw RepositoryError.unknown(error.localizedDescription)
        }
    }

    func deletePhoto(masjidID: String) {
        if let file = files.removeValue(forKey: masjidID) {
            try? FileManager.default.removeItem(at: file)
        }
    }

    /// The saved photo's bytes, for tests.
    func photoData(masjidID: String) -> Data? {
        files[masjidID].flatMap { try? Data(contentsOf: $0) }
    }
}
