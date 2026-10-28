import Observation

/// Une la fototeca con las decisiones. Es el único lugar donde se borran fotos.
@Observable
final class AppModel {
    let library: PhotoLibrary
    let decisions: DecisionStore

    init(library: PhotoLibrary = PhotoLibrary(), decisions: DecisionStore = DecisionStore()) {
        self.library = library
        self.decisions = decisions
        library.onReload = { [weak self] existing in
            guard let self else { return }
            // Con acceso limitado solo vemos algunas fotos: no se olvidan las decisiones de las demás.
            if self.library.access == .authorized {
                self.decisions.prune(keeping: existing)
            }
        }
        if library.access == .authorized {
            decisions.prune(keeping: Set(library.allIDs))
        }
    }

    /// Fotos sin decisión, en el orden de Revisar (la más nueva primero).
    func pendingIDs(limit: Int) -> [String] {
        Array(library.allIDs.lazy.filter { self.decisions.decision(for: $0) == nil }.prefix(limit))
    }

    /// Se lee en cada cuadro del swipe: se recuerda mientras no cambien la fototeca ni el número
    /// de decisiones (mover entre listas no cambia cuántas fotos faltan).
    var pendingCount: Int {
        let key = PendingKey(revision: library.revision, decided: decisions.entries.count, total: library.allIDs.count)
        if let pendingCache, pendingCache.key == key { return pendingCache.value }
        let value = library.allIDs.reduce(0) { $0 + (decisions.decision(for: $1) == nil ? 1 : 0) }
        pendingCache = (key, value)
        return value
    }

    private struct PendingKey: Equatable {
        let revision: Int
        let decided: Int
        let total: Int
    }

    @ObservationIgnored private var pendingCache: (key: PendingKey, value: Int)?

    var reviewedFraction: Double {
        let total = library.allIDs.count
        return total > 0 ? Double(total - pendingCount) / Double(total) : 0
    }

    enum DeletionOutcome: Equatable {
        case deleted(count: Int, bytes: Int64)
        /// La persona dijo que no en la confirmación de iOS. No se borró nada.
        case cancelled
    }

    /// Borra de la fototeca las fotos de Por borrar (todas, o solo `ids` si se pasa, que deben
    /// estar en Por borrar). Mide su tamaño antes de borrar y lo suma a las estadísticas.
    func deleteFlagged(_ ids: [String]? = nil) async throws -> DeletionOutcome {
        let flagged = Set(decisions.ids(.flagged))
        let targets = (ids ?? Array(flagged)).filter { flagged.contains($0) }
        guard !targets.isEmpty else { return .deleted(count: 0, bytes: 0) }
        let bytes = await AssetBytes.total(of: targets)
        guard try await library.delete(ids: targets) else { return .cancelled }
        decisions.recordDeletion(ids: targets, bytes: bytes)
        library.reload()
        return .deleted(count: targets.count, bytes: bytes)
    }
}

#if DEBUG
extension AppModel {
    /// Para previews: 40 fotos inventadas, 8 en Se queda y 6 en Por borrar.
    static func preview(pending: Int = 26, kept: Int = 8, flagged: Int = 6, stats: LifetimeStats = .preview) -> AppModel {
        let keptIDs = (0..<kept).map { "kept-\($0)" }
        let flaggedIDs = (0..<flagged).map { "flagged-\($0)" }
        let pendingIDs = (0..<pending).map { "pending-\($0)" }
        return AppModel(
            library: PhotoLibrary(previewIDs: pendingIDs + keptIDs + flaggedIDs),
            decisions: .preview(kept: keptIDs, flagged: flaggedIDs, stats: stats)
        )
    }
}
#endif
