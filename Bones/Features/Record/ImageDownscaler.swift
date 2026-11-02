import UIKit
import ImageIO

/// Reduce las fotos antes de guardarlas: la cámara produce imágenes mucho más
/// grandes de lo que hace falta para leer una receta o mostrar un avatar.
///
/// Trabaja fuera del hilo principal y con ImageIO, que genera la miniatura sin
/// decodificar la foto completa en memoria.
nonisolated enum ImageDownscaler {
    @concurrent
    static func jpegData(from data: Data, maxDimension: Double, quality: Double = 0.8) async -> Data? {
        thumbnail(from: data, maxPixelSize: maxDimension)?.jpegData(compressionQuality: quality)
    }

    @concurrent
    static func jpegData(from image: UIImage, maxDimension: Double, quality: Double = 0.8) async -> Data? {
        let longest = max(image.size.width, image.size.height)
        guard longest > maxDimension else { return image.jpegData(compressionQuality: quality) }
        let factor = maxDimension / longest
        let target = CGSize(width: image.size.width * factor, height: image.size.height * factor)
        return (image.preparingThumbnail(of: target) ?? image).jpegData(compressionQuality: quality)
    }

    /// Una imagen cuyo lado más largo mide como mucho `maxPixelSize` píxeles,
    /// ya girada según su orientación EXIF.
    static func thumbnail(from data: Data, maxPixelSize: Double) -> UIImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixelSize
        ]
        guard let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else { return nil }
        return UIImage(cgImage: image)
    }
}
