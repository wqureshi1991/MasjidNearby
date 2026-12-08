import Foundation
import ImageIO
import UniformTypeIdentifiers

/// Prepares a picked photo for upload: scaled down, turned upright, and re-encoded as JPEG.
/// Re-encoding also drops the original's metadata, including where it was taken.
enum PhotoCompressor {
    /// The longer side, in pixels. Sharp on any iPhone at the masjid page's width.
    static let maxPixelSize = 1600
    static let quality = 0.8

    /// `data` is any format ImageIO reads, such as HEIC or JPEG from Photos. Smaller images
    /// keep their size.
    static func jpegData(from data: Data, maxPixelSize: Int = maxPixelSize, quality: Double = quality) throws -> Data {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else {
            throw MasjidPhotoError.unreadableImage
        }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixelSize,
        ]
        guard let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else {
            throw MasjidPhotoError.unreadableImage
        }
        let output = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(output as CFMutableData,
                                                                 UTType.jpeg.identifier as CFString, 1, nil) else {
            throw MasjidPhotoError.encodingFailed
        }
        CGImageDestinationAddImage(destination, image,
                                   [kCGImageDestinationLossyCompressionQuality: quality] as CFDictionary)
        guard CGImageDestinationFinalize(destination) else {
            throw MasjidPhotoError.encodingFailed
        }
        return output as Data
    }
}
