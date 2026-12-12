import SwiftUI
import UIKit

@MainActor
final class CaseImageCache {
    static let shared = CaseImageCache()

    private let cache = NSCache<NSString, UIImage>()

    private init() {
        cache.countLimit = 100
    }

    func image<Content: View>(
        for mixtape: Mixtape,
        width: CGFloat,
        height: CGFloat,
        scale: CGFloat,
        @ViewBuilder content: () -> Content
    ) -> UIImage? {
        let key = "\(mixtape.id)-\(mixtape.title.hashValue)-\(Int(width))x\(Int(height))" as NSString
        if let cached = cache.object(forKey: key) {
            return cached
        }

        let renderer = ImageRenderer(content: content().frame(width: width, height: height))
        renderer.scale = scale
        guard let image = renderer.uiImage else {
            return nil
        }

        cache.setObject(image, forKey: key)
        return image
    }
}
