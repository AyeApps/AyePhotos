import Foundation

/// Espacio del teléfono.
nonisolated struct DeviceStorage: Sendable, Equatable {
    /// Lo libre que iOS considera usable (incluye lo que puede purgar por su cuenta).
    let availableBytes: Int64
    let totalBytes: Int64

    var usedBytes: Int64 { max(0, totalBytes - availableBytes) }
    /// 0…1
    var usedFraction: Double { totalBytes > 0 ? Double(usedBytes) / Double(totalBytes) : 0 }

    static func current() -> DeviceStorage? {
        let url = URL(fileURLWithPath: NSHomeDirectory())
        guard let values = try? url.resourceValues(forKeys: [
            .volumeAvailableCapacityForImportantUsageKey, .volumeTotalCapacityKey,
        ]),
            let available = values.volumeAvailableCapacityForImportantUsage,
            let total = values.volumeTotalCapacity else { return nil }
        return DeviceStorage(availableBytes: available, totalBytes: Int64(total))
    }
}

/// Tamaños en palabras: "1.8 GB", "640 MB". Siempre con esto, nunca a mano.
enum Bytes {
    static func format(_ bytes: Int64) -> String {
        bytes.formatted(.byteCount(style: .file))
    }

    /// Comparaciones divertidas para Estadísticas, con tamaños aproximados.
    enum Equivalent: CaseIterable {
        /// Canción de 3 minutos en buena calidad, ~4 MB.
        case songs
        /// Video de un minuto en 4K desde el iPhone, ~400 MB.
        case videoMinutes4K
        /// App mediana, ~150 MB.
        case apps

        var unitBytes: Int64 {
            switch self {
            case .songs: 4_000_000
            case .videoMinutes4K: 400_000_000
            case .apps: 150_000_000
            }
        }

        /// Cuántas caben en `bytes`, redondeado hacia abajo.
        func count(in bytes: Int64) -> Int {
            Int(bytes / unitBytes)
        }
    }
}
