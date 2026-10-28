import Photos
import SwiftUI
import UIKit

/// Carga imágenes de la fototeca. Primero llega una versión borrosa y luego la buena;
/// si la foto está en iCloud se descarga.
enum ImageLoader {
    nonisolated static let manager = PHCachingImageManager()

    /// Tamaño en píxeles para un tamaño en puntos.
    static func pixelSize(for points: CGSize, scale: CGFloat) -> CGSize {
        CGSize(width: points.width * scale, height: points.height * scale)
    }

    /// Imágenes sucesivas (borrosa → final) de una foto.
    nonisolated static func images(for asset: PHAsset, targetSize: CGSize, contentMode: PHImageContentMode) -> AsyncStream<UIImage> {
        AsyncStream { continuation in
            let options = PHImageRequestOptions()
            options.deliveryMode = .opportunistic
            options.isNetworkAccessAllowed = true
            options.resizeMode = .fast
            let requestID = manager.requestImage(
                for: asset, targetSize: targetSize, contentMode: contentMode, options: options
            ) { image, info in
                if let image { continuation.yield(image) }
                let degraded = (info?[PHImageResultIsDegradedKey] as? Bool) ?? false
                let failed = info?[PHImageErrorKey] != nil || (info?[PHImageCancelledKey] as? Bool) == true
                if !degraded || failed { continuation.finish() }
            }
            continuation.onTermination = { _ in manager.cancelImageRequest(requestID) }
        }
    }

    /// Precarga las siguientes fotos de Revisar para que el swipe no espere.
    static func prefetch(_ assets: [PHAsset], targetSize: CGSize) {
        guard !assets.isEmpty else { return }
        let options = PHImageRequestOptions()
        options.isNetworkAccessAllowed = true
        manager.startCachingImages(for: assets, targetSize: targetSize, contentMode: .aspectFill, options: options)
    }

    static func stopPrefetching(_ assets: [PHAsset], targetSize: CGSize) {
        guard !assets.isEmpty else { return }
        manager.stopCachingImages(for: assets, targetSize: targetSize, contentMode: .aspectFill, options: nil)
    }
}

/// Una foto de la fototeca por id. Llena el espacio que le den (`.fill`) o cabe completa (`.fit`).
/// En previews, o si la foto ya no existe, dibuja un recuadro de color con un ícono.
struct AssetImage: View {
    enum Mode { case fill, fit }

    let id: String
    var mode: Mode = .fill

    @Environment(PhotoLibrary.self) private var library
    @Environment(\.displayScale) private var displayScale
    @State private var image: UIImage?

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                if let image {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: mode == .fill ? .fill : .fit)
                        .frame(width: proxy.size.width, height: proxy.size.height)
                } else {
                    placeholder
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .clipped()
            .task(id: TaskKey(id: id, size: proxy.size, revision: library.revision)) {
                await load(size: proxy.size)
            }
        }
        .accessibilityHidden(true)
    }

    private var placeholder: some View {
        Rectangle()
            .fill(Self.placeholderColors[abs(id.hashValue) % Self.placeholderColors.count])
            .overlay {
                Image(systemName: "photo")
                    .font(.title)
                    .foregroundStyle(.inkMuted)
            }
    }

    private func load(size: CGSize) async {
        guard size.width > 0, size.height > 0, let asset = library.asset(for: id) else { return }
        let target = ImageLoader.pixelSize(for: size, scale: displayScale)
        for await next in ImageLoader.images(for: asset, targetSize: target, contentMode: mode == .fill ? .aspectFill : .aspectFit) {
            image = next
        }
    }

    private struct TaskKey: Equatable {
        let id: String
        let size: CGSize
        let revision: Int
    }

    private static let placeholderColors: [Color] = [.accentSoft, .accentSoftStrong, .successSoft, .warningSoft, .neutralSoft]
}
