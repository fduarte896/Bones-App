import UIKit
import ImageIO

/// Decodifica las fotos de las mascotas una sola vez y a tamaño de avatar,
/// en lugar de decodificar la foto completa cada vez que se dibuja una vista.
final class AvatarThumbnailer {
    static let shared = AvatarThumbnailer()

    private let cache = NSCache<NSString, UIImage>()

    func thumbnail(for data: Data, key: String, pointSize: Double, scale: Double) async -> UIImage? {
        let cacheKey = "\(key)-\(data.count)-\(Int(pointSize))" as NSString
        if let cached = cache.object(forKey: cacheKey) { return cached }

        guard let thumbnail = await Self.decode(data, side: pointSize * scale) else { return nil }
        cache.setObject(thumbnail, forKey: cacheKey)
        return thumbnail
    }

    /// El avatar se recorta en círculo, así que su lado *corto* debe cubrir `side`.
    @concurrent
    nonisolated private static func decode(_ data: Data, side: Double) async -> UIImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let width = properties[kCGImagePropertyPixelWidth] as? Double,
              let height = properties[kCGImagePropertyPixelHeight] as? Double,
              min(width, height) > 0 else {
            return nil
        }
        let longestNeeded = side * max(width, height) / min(width, height)
        return ImageDownscaler.thumbnail(from: data, maxPixelSize: longestNeeded)
    }
}
