import SwiftUI

/// The masjid's photo, edge to edge at the top of its page, in a 16:9 frame.
struct MasjidPhoto: View {
    let url: URL
    let masjidName: String

    var body: some View {
        Color.clear
            .aspectRatio(16 / 9, contentMode: .fit)
            .overlay {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    case .failure:
                        Image(systemName: "photo")
                            .font(.largeTitle)
                            .foregroundStyle(.secondary)
                    case .empty:
                        ProgressView()
                    @unknown default:
                        EmptyView()
                    }
                }
            }
            .clipped()
            .listRowInsets(EdgeInsets())
            .accessibilityElement()
            .accessibilityLabel("Photo of \(masjidName)")
            .accessibilityAddTraits(.isImage)
    }
}
