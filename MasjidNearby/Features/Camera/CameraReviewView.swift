import SwiftUI

/// The captured photo, with Retake and Use Photo.
struct CameraReviewView: View {
    let viewModel: CameraViewModel

    var body: some View {
        VStack {
            if let preview = viewModel.capturedPreview {
                Image(decorative: preview, scale: 1)
                    .resizable()
                    .scaledToFit()
                    .accessibilityLabel("The photo you took")
            }
            HStack {
                Button("Retake") {
                    viewModel.retake()
                }
                .buttonStyle(.bordered)
                Spacer()
                Button("Use Photo") {
                    Task { await viewModel.usePhoto() }
                }
                .buttonStyle(.borderedProminent)
            }
            .controlSize(.large)
            .padding()
        }
    }
}
