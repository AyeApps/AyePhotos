import Observation
import Photos

/// Acceso a la fototeca (solo fotos, sin videos). Las pantallas trabajan con ids
/// (`PHAsset.localIdentifier`), nunca con `PHAsset` directo: así los previews funcionan sin fototeca.
@Observable
final class PhotoLibrary {
    enum Access: Equatable {
        case notDetermined
        case authorized
        /// La persona eligió "Seleccionar fotos": solo vemos algunas.
        case limited
        case denied
    }

    private(set) var access: Access
    /// Todas las fotos visibles, de la más nueva a la más vieja.
    private(set) var allIDs: [String] = []
    /// Sube cada vez que la fototeca cambia (también por fuera de la app).
    private(set) var revision = 0

    /// Lo llama la fototeca después de cada recarga, con los ids que existen.
    @ObservationIgnored var onReload: ((Set<String>) -> Void)?

    @ObservationIgnored private var assetsByID: [String: PHAsset] = [:]
    @ObservationIgnored private var observer: ChangeObserver?
    @ObservationIgnored private let isPreview: Bool

    init() {
        isPreview = false
        access = Self.map(PHPhotoLibrary.authorizationStatus(for: .readWrite))
        if canRead { start() }
    }

    var canRead: Bool { access == .authorized || access == .limited }

    func requestAccess() async {
        let status = await PHPhotoLibrary.requestAuthorization(for: .readWrite)
        access = Self.map(status)
        if canRead { start() }
    }

    func asset(for id: String) -> PHAsset? {
        assetsByID[id]
    }

    func creationDate(for id: String) -> Date? {
        assetsByID[id]?.creationDate
    }

    func isFavorite(_ id: String) -> Bool {
        assetsByID[id]?.isFavorite ?? false
    }

    func isScreenshot(_ id: String) -> Bool {
        assetsByID[id]?.mediaSubtypes.contains(.photoScreenshot) ?? false
    }

    /// Borra de la fototeca. iOS muestra su propia confirmación; si la persona dice que no,
    /// devuelve `false` y no se borra nada. Las fotos van a "Eliminado recientemente" (30 días).
    func delete(ids: [String]) async throws -> Bool {
        guard !ids.isEmpty, !isPreview else { return false }
        do {
            try await Self.performDelete(ids)
            return true
        } catch let error as PHPhotosError where error.code == .userCancelled {
            return false
        } catch let error as NSError where error.domain == PHPhotosErrorDomain
            && error.code == PHPhotosError.Code.userCancelled.rawValue {
            return false
        }
    }

    // MARK: Privado

    private func start() {
        if observer == nil {
            let observer = ChangeObserver { [weak self] in
                Task { @MainActor in self?.reload() }
            }
            PHPhotoLibrary.shared().register(observer)
            self.observer = observer
        }
        reload()
    }

    func reload() {
        guard !isPreview else { return }
        access = Self.map(PHPhotoLibrary.authorizationStatus(for: .readWrite))
        guard canRead else {
            allIDs = []
            assetsByID = [:]
            return
        }
        let options = PHFetchOptions()
        options.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
        let result = PHAsset.fetchAssets(with: .image, options: options)
        var ids: [String] = []
        var map: [String: PHAsset] = [:]
        ids.reserveCapacity(result.count)
        map.reserveCapacity(result.count)
        for index in 0..<result.count {
            let asset = result.object(at: index)
            ids.append(asset.localIdentifier)
            map[asset.localIdentifier] = asset
        }
        assetsByID = map
        allIDs = ids
        revision += 1
        onReload?(Set(ids))
    }

    private nonisolated static func performDelete(_ ids: [String]) async throws {
        try await PHPhotoLibrary.shared().performChanges {
            PHAssetChangeRequest.deleteAssets(PHAsset.fetchAssets(withLocalIdentifiers: ids, options: nil))
        }
    }

    private static func map(_ status: PHAuthorizationStatus) -> Access {
        switch status {
        case .authorized: .authorized
        case .limited: .limited
        case .notDetermined: .notDetermined
        default: .denied
        }
    }

    private nonisolated final class ChangeObserver: NSObject, PHPhotoLibraryChangeObserver, Sendable {
        let onChange: @Sendable () -> Void

        init(onChange: @escaping @Sendable () -> Void) {
            self.onChange = onChange
        }

        func photoLibraryDidChange(_ changeInstance: PHChange) {
            onChange()
        }
    }

    #if DEBUG
    /// Sin fototeca: ids inventados que `AssetImage` dibuja como recuadros de color.
    init(previewIDs: [String], access: Access = .authorized) {
        isPreview = true
        self.access = access
        allIDs = previewIDs
    }
    #endif
}
