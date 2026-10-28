import Foundation
import Observation
import Photos

/// Modelo de la pantalla Revisar. Mantiene la pila de fotos pendientes y el prefetch.
@Observable
@MainActor
final class ReviewModel {
    private(set) var cardIDs: [String] = []
    var isAnimatingExit: Bool = false

    @ObservationIgnored private weak var appModel: AppModel?
    @ObservationIgnored private var prefetchedIDs: Set<String> = []
    @ObservationIgnored private var prefetchSize: CGSize = CGSize(width: 800, height: 1200)

    func bind(_ model: AppModel) {
        self.appModel = model
        if cardIDs.isEmpty {
            refresh()
        }
    }

    func updateCardSize(_ size: CGSize, scale: CGFloat) {
        guard size.width > 0, size.height > 0 else { return }
        let pixelSize = ImageLoader.pixelSize(for: size, scale: scale)
        if pixelSize != prefetchSize {
            prefetchSize = pixelSize
            syncPrefetch()
        }
    }

    /// Recalcula la pila pidiendo los siguientes ids pendientes a AppModel.
    func refresh() {
        guard let appModel else { return }
        cardIDs = appModel.pendingIDs(limit: 12)
        syncPrefetch()
    }

    /// Registra una decisión por swipe o botón y avanza la pila.
    func decide(_ id: String, as decision: Decision) {
        guard let appModel else { return }
        appModel.decisions.swipe(id, as: decision)
        cardIDs.removeAll(where: { $0 == id })
        if cardIDs.count < 4 {
            cardIDs = appModel.pendingIDs(limit: 12)
        }
        syncPrefetch()
    }

    /// Inserta de nuevo al inicio de la pila una foto deshecha.
    func restoreUndone(id: String) {
        guard appModel != nil else { return }
        if !cardIDs.contains(id) {
            cardIDs.insert(id, at: 0)
        }
        if cardIDs.count > 12 {
            cardIDs = Array(cardIDs.prefix(12))
        }
        syncPrefetch()
    }

    func stopPrefetch() {
        guard let appModel, !prefetchedIDs.isEmpty else { return }
        let stopAssets = prefetchedIDs.compactMap { appModel.library.asset(for: $0) }
        ImageLoader.stopPrefetching(stopAssets, targetSize: prefetchSize)
        prefetchedIDs.removeAll()
    }

    private func syncPrefetch() {
        guard let appModel else { return }
        let nextIDs = Set(cardIDs.prefix(6))
        let toStop = prefetchedIDs.subtracting(nextIDs)
        let toStart = nextIDs.subtracting(prefetchedIDs)

        if !toStop.isEmpty {
            let stopAssets = toStop.compactMap { appModel.library.asset(for: $0) }
            ImageLoader.stopPrefetching(stopAssets, targetSize: prefetchSize)
        }
        if !toStart.isEmpty {
            let startAssets = toStart.compactMap { appModel.library.asset(for: $0) }
            ImageLoader.prefetch(startAssets, targetSize: prefetchSize)
        }
        prefetchedIDs = nextIDs
    }
}
