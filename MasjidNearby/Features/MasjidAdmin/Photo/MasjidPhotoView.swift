import PhotosUI
import SwiftUI

struct MasjidPhotoView: View {
    @State private var viewModel: MasjidPhotoViewModel
    @State private var photo: PhotosPickerItem?
    @State private var isConfirmingRemoval = false
    @State private var isShowingCamera = false

    init(viewModel: MasjidPhotoViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        // PhotosPicker's label closure is @Sendable, so it gets a plain value, not the view model.
        let pickerTitle = viewModel.pickerTitle
        Form {
            Section {
                if let url = viewModel.masjid.photoURL {
                    MasjidPhoto(url: url, masjidName: viewModel.masjid.name)
                } else {
                    ContentUnavailableView("No Photo Yet", systemImage: "photo",
                                           description: Text("Add a photo of your masjid. It shows at the top of your masjid's page."))
                }
            }

            Section {
                Button("Take Photo", systemImage: "camera") {
                    isShowingCamera = true
                }
                PhotosPicker(selection: $photo, matching: .images) {
                    Label(pickerTitle, systemImage: "photo.on.rectangle")
                }
                if viewModel.hasPhoto {
                    Button("Remove Photo", systemImage: "trash", role: .destructive) {
                        isConfirmingRemoval = true
                    }
                }
                if viewModel.state.isLoading {
                    HStack {
                        ProgressView()
                        Text("Saving…")
                            .foregroundStyle(.secondary)
                    }
                } else if let status = viewModel.statusText {
                    Label(status, systemImage: "checkmark.circle")
                        .foregroundStyle(.green)
                }
                if let error = viewModel.state.error {
                    Label(error.localizedDescription, systemImage: "exclamationmark.triangle")
                        .foregroundStyle(.red)
                }
            } footer: {
                Text("A clear photo of the building from outside works best. Photos are resized before upload, and the location they were taken at is removed.")
            }
            .disabled(viewModel.state.isLoading)
        }
        .navigationTitle("Masjid Photo")
        .onChange(of: photo) { _, item in
            guard let item else { return }
            Task { await upload(item) }
        }
        .fullScreenCover(isPresented: $isShowingCamera) {
            CameraView(viewModel: viewModel.makeCameraViewModel(onDismiss: { isShowingCamera = false }))
        }
        .confirmationDialog("Remove this photo?", isPresented: $isConfirmingRemoval, titleVisibility: .visible) {
            Button("Remove Photo", role: .destructive) {
                Task { await viewModel.removePhoto() }
            }
        } message: {
            Text("Your masjid's page will show without a photo.")
        }
    }

    private func upload(_ item: PhotosPickerItem) async {
        do {
            if let data = try await item.loadTransferable(type: Data.self) {
                await viewModel.upload(imageData: data)
            } else {
                viewModel.photoUnavailable()
            }
        } catch {
            viewModel.photoUnavailable()
        }
        photo = nil
    }
}
