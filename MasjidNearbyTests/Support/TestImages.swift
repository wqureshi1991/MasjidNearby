import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

/// Generated images for photo tests.
enum TestImages {
    /// A solid-color PNG of the given size.
    static func png(width: Int, height: Int) -> Data {
        let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                                space: CGColorSpaceCreateDeviceRGB(),
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
        context?.setFillColor(CGColor(red: 0.12, green: 0.44, blue: 0.36, alpha: 1))
        context?.fill(CGRect(x: 0, y: 0, width: width, height: height))
        let output = NSMutableData()
        guard let image = context?.makeImage(),
              let destination = CGImageDestinationCreateWithData(output as CFMutableData,
                                                                 UTType.png.identifier as CFString, 1, nil)
        else { return Data() }
        CGImageDestinationAddImage(destination, image, nil)
        CGImageDestinationFinalize(destination)
        return output as Data
    }

    /// The pixel size and type of encoded image data.
    static func info(of data: Data) -> (width: Int, height: Int, type: String)? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let width = properties[kCGImagePropertyPixelWidth] as? Int,
              let height = properties[kCGImagePropertyPixelHeight] as? Int,
              let type = CGImageSourceGetType(source) as String?
        else { return nil }
        return (width, height, type)
    }
}
