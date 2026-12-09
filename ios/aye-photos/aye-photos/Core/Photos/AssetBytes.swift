import Photos
import Synchronization

/// Cuánto ocupan las fotos. Suma todos los recursos de cada foto (original, edición, video de
/// la Live Photo), que es lo que se libera al borrarla. Lee la clave "fileSize" de
/// `PHAssetResource`, que Apple no documenta: si algún día falta, cuenta 0 para esa foto.
enum AssetBytes {
    /// Bytes de cada foto. Se corre fuera del hilo principal; con miles de fotos tarda segundos.
    /// Lo ya medido se guarda en Caches: la fototeca completa se mide una sola vez, no en
    /// cada arranque.
    @concurrent
    nonisolated static func sizes(of ids: [String]) async -> [String: Int64] {
        var sizes: [String: Int64] = [:]
        sizes.reserveCapacity(ids.count)
        var missing: [String] = []
        cache.withLock { cache in
            for id in ids {
                if let known = cache[id] { sizes[id] = known } else { missing.append(id) }
            }
        }
        var measured: [String: Int64] = [:]
        for chunk in stride(from: 0, to: missing.count, by: 500).map({ Array(missing[$0..<min($0 + 500, missing.count)]) }) {
            if Task.isCancelled { break }
            let result = PHAsset.fetchAssets(withLocalIdentifiers: chunk, options: nil)
            for index in 0..<result.count {
                autoreleasepool {
                    let asset = result.object(at: index)
                    measured[asset.localIdentifier] = bytes(of: asset)
                }
            }
            await Task.yield()
        }
        if !measured.isEmpty {
            cache.withLock { cache in
                cache.merge(measured) { _, new in new }
                try? JSONEncoder().encode(cache).write(to: cacheURL, options: .atomic)
            }
        }
        sizes.merge(measured) { _, new in new }
        return sizes
    }

    private nonisolated static let cacheURL = URL.cachesDirectory.appending(path: "asset-sizes.json")

    private nonisolated static let cache = Mutex<[String: Int64]>(savedSizes())

    private nonisolated static func savedSizes() -> [String: Int64] {
        guard let data = try? Data(contentsOf: cacheURL) else { return [:] }
        return (try? JSONDecoder().decode([String: Int64].self, from: data)) ?? [:]
    }

    /// Total de varias fotos.
    nonisolated static func total(of ids: [String]) async -> Int64 {
        await sizes(of: ids).values.reduce(0, +)
    }

    private nonisolated static func bytes(of asset: PHAsset) -> Int64 {
        PHAssetResource.assetResources(for: asset).reduce(0) { sum, resource in
            sum + ((resource.value(forKey: "fileSize") as? NSNumber)?.int64Value ?? 0)
        }
    }
}
