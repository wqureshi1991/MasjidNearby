import SwiftUI

/// Why the camera can't be shown, on the camera screen's dark background.
struct CameraMessageView: View {
    let title: String
    let message: String

    var body: some View {
        ContentUnavailableView {
            Label(title, systemImage: "camera")
        } description: {
            Text(message)
        }
    }
}
