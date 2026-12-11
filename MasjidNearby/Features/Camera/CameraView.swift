import SwiftUI

/// A full-screen camera: live preview, shutter, then Retake or Use Photo.
struct CameraView: View {
    @State private var viewModel: CameraViewModel

    init(viewModel: CameraViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        VStack {
            HStack {
                Button("Cancel") {
                    Task { await viewModel.cancel() }
                }
                Spacer()
            }
            .padding()

            Spacer()
            switch viewModel.state {
            case .starting:
                ProgressView()
            case .denied:
                CameraMessageView(
                    title: "Camera Access Is Off",
                    message: "Allow camera access for Masjid Nearby in Settings › Privacy & Security › Camera, or choose a photo from your library instead."
                )
            case .unavailable:
                CameraMessageView(
                    title: "No Camera",
                    message: "This device doesn't have a camera. Choose a photo from your library instead."
                )
            case .failed(let message):
                CameraMessageView(title: "Couldn't Take the Photo", message: message)
                Button("Try Again") {
                    viewModel.retake()
                }
                .buttonStyle(.borderedProminent)
            case .live:
                CameraLiveView(viewModel: viewModel)
            case .captured:
                CameraReviewView(viewModel: viewModel)
            }
            Spacer()
        }
        .foregroundStyle(.white)
        .background(.black)
        .task {
            await viewModel.start()
        }
        .onDisappear {
            Task { await viewModel.stop() }
        }
    }
}
