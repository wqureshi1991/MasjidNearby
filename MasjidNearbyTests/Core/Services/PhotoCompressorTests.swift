import Foundation
import Testing
import UniformTypeIdentifiers
@testable import MasjidNearby

struct PhotoCompressorTests {
    @Test func largePhotosAreScaledDownToJPEG() throws {
        let jpeg = try PhotoCompressor.jpegData(from: TestImages.png(width: 4000, height: 2000))
        let info = try #require(TestImages.info(of: jpeg))

        #expect(info.width == PhotoCompressor.maxPixelSize)
        #expect(info.height == PhotoCompressor.maxPixelSize / 2)
        #expect(info.type == UTType.jpeg.identifier)
    }

    @Test func smallPhotosKeepTheirSize() throws {
        let info = try #require(TestImages.info(of: PhotoCompressor.jpegData(from: TestImages.png(width: 800, height: 600))))
        #expect(info.width == 800)
        #expect(info.height == 600)
    }

    @Test func dataThatIsntAnImageIsRejected() {
        #expect(throws: MasjidPhotoError.self) {
            try PhotoCompressor.jpegData(from: Data("not an image".utf8))
        }
    }
}
