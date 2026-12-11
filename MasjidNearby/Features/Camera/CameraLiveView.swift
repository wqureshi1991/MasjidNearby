import SwiftUI

/// The live preview, with a guide frame for timetables, and the shutter button.
struct CameraLiveView: View {
    let viewModel: CameraViewModel

    var body: some View {
        VStack {
            ZStack {
                if let frame = viewModel.frame {
                    Image(decorative: frame, scale: 1)
                        .resizable()
                        .scaledToFit()
                } else {
                    ProgressView()
                }
                if let guide = viewModel.guideText {
                    VStack {
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(.white, style: StrokeStyle(lineWidth: 2, dash: [10, 6]))
                            .padding()
                        Text(guide)
                            .font(.callout.bold())
                            .padding(.bottom)
                    }
                    .accessibilityElement(children: .combine)
                }
            }

            Button("Take Photo", systemImage: "camera.circle.fill") {
                Task { await viewModel.capture() }
            }
            .labelStyle(.iconOnly)
            .font(.largeTitle)
            .imageScale(.large)
            .padding()
            .disabled(viewModel.isCapturing || viewModel.frame == nil)
        }
    }
}
