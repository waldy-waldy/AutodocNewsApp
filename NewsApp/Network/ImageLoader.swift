//
//  ImageLoader.swift
//  NewsApp
//
//  Created by neoviso on 24.08.26.
//

import UIKit
import ImageIO

final class ImageLoader {
    static let shared = ImageLoader()

    private let cache = NSCache<NSURL, UIImage>()

    private init() {
        cache.countLimit = 150
    }

    func image(from url: URL, targetSize: CGSize) async throws -> UIImage {
        if let cached = cache.object(forKey: url as NSURL) {
            return cached
        }

        let (data, _) = try await URLSession.shared.data(from: url)
        guard !Task.isCancelled else { throw CancellationError() }

        guard let image = downsampledImage(from: data, to: targetSize) else {
            throw URLError(.cannotDecodeContentData)
        }

        cache.setObject(image, forKey: url as NSURL)
        return image
    }

    private func downsampledImage(from data: Data, to pointSize: CGSize) -> UIImage? {
        let maxPixel = max(pointSize.width, pointSize.height) * UIScreen.main.scale
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixel
        ]
        guard
            let source = CGImageSourceCreateWithData(data as CFData, nil),
            let cgImage = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
        else { return nil }
        return UIImage(cgImage: cgImage)
    }
}
