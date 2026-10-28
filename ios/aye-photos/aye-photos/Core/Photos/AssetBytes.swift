import Photos
import Synchronization

/// Cuánto ocupan las fotos. Suma todos los recursos de cada foto (original, edición, video de
/// la Live Photo), que es lo que se libera al borrarla. Lee la clave "fileSize" de
/// `PHAssetResource`, que Apple no documenta: si algún día falta, cuenta 0 para esa foto.
enum AssetBytes {
    /// Bytes de cada foto. Se corre fuera del hilo principal; con miles de fotos tarda segundos.
    /// Lo ya medido se recuerda mientras la app está abierta: Estadísticas vuelve a pedir toda la fototeca
    /// cada vez que aparece.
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
                let asset = result.object(at: index)
                measured[asset.localIdentifier] = bytes(of: asset)
            }
        }
        cache.withLock { $0.merge(measured) { _, new in new } }
        sizes.merge(measured) { _, new in new }
        return sizes
    }

    private nonisolated static let cache = Mutex<[String: Int64]>([:])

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
