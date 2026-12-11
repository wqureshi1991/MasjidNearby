import Foundation
import Observation

/// Adds, replaces or removes the masjid's photo. Each change is saved straight away.
@MainActor
@Observable
final class MasjidPhotoViewModel {
    private(set) var masjid: Masjid
    private(set) var state: LoadState<Void> = .idle

    @ObservationIgnored var onSaved: (@MainActor (Masjid) -> Void)?

    private let repository: any MasjidRepository
    private let photoStore: any MasjidPhotoStore
    private let camera: any CameraCapturing

    init(masjid: Masjid,
         repository: any MasjidRepository,
         photoStore: any MasjidPhotoStore,
         camera: any CameraCapturing = CameraService()) {
        self.masjid = masjid
        self.repository = repository
        self.photoStore = photoStore
        self.camera = camera
    }

    /// The camera screen for photographing the masjid. A photo taken there is uploaded
    /// like one chosen from the library.
    func makeCameraViewModel(onDismiss: @escaping @MainActor () -> Void) -> CameraViewModel {
        let cameraViewModel = CameraViewModel(mode: .masjidPhoto, camera: camera)
        cameraViewModel.onUsePhoto = { [weak self] data in
            onDismiss()
            Task { await self?.upload(imageData: data) }
        }
        cameraViewModel.onCancel = onDismiss
        return cameraViewModel
    }

    var hasPhoto: Bool { masjid.photoURL != nil }

    var pickerTitle: String {
        hasPhoto ? "Replace Photo" : "Choose Photo"
    }

    var statusText: String? {
        switch state {
        case .loading: "Saving…"
        case .loaded: hasPhoto ? "Saved. The photo now shows on your masjid's page." : "Photo removed."
        case .idle, .failed: nil
        }
    }

    /// Shrinks the picked photo, uploads it, and saves its link on the masjid.
    func upload(imageData: Data) async {
        guard !state.isLoading else { return }
        state = .loading
        do {
            let jpeg = try await Task.detached(priority: .userInitiated) {
                try PhotoCompressor.jpegData(from: imageData)
            }.value
            let url = try await photoStore.uploadPhoto(jpeg, masjidID: masjid.id)
            try await repository.setPhotoURL(url, masjidID: masjid.id)
            masjid.photoURL = url
            state = .loaded(())
            onSaved?(masjid)
        } catch {
            state = .failed(error)
        }
    }

    /// Clears the photo from the masjid first, so its page never links to a deleted file.
    func removePhoto() async {
        guard !state.isLoading, hasPhoto else { return }
        state = .loading
        do {
            try await repository.setPhotoURL(nil, masjidID: masjid.id)
            masjid.photoURL = nil
            // The page no longer shows it, so a leftover file is harmless if this fails.
            try? await photoStore.deletePhoto(masjidID: masjid.id)
            state = .loaded(())
            onSaved?(masjid)
        } catch {
            state = .failed(error)
        }
    }

    /// The view couldn't get image data out of the chosen photo.
    func photoUnavailable() {
        state = .failed(MasjidPhotoError.unreadableImage)
    }
}
