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
    /// `false` mientras llega la primera lectura de la fototeca.
    private(set) var isLoaded = false
    /// Sube cada vez que entran o salen fotos (también por fuera de la app).
    private(set) var revision = 0

    /// Lo llama la fototeca después de cada recarga, con los ids que existen.
    @ObservationIgnored var onReload: ((Set<String>) -> Void)?

    @ObservationIgnored private var snapshot: Snapshot?
    @ObservationIgnored private var loadTask: Task<Void, Never>?
    @ObservationIgnored private var needsAnotherLoad = false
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

    /// Los `PHAsset` se piden uno por uno cuando hacen falta; no se retiene toda la fototeca.
    func asset(for id: String) -> PHAsset? {
        guard let snapshot, let index = snapshot.positions[id] else { return nil }
        return snapshot.result.object(at: index)
    }

    func creationDate(for id: String) -> Date? {
        asset(for: id)?.creationDate
    }

    func isFavorite(_ id: String) -> Bool {
        asset(for: id)?.isFavorite ?? false
    }

    func isScreenshot(_ id: String) -> Bool {
        asset(for: id)?.mediaSubtypes.contains(.photoScreenshot) ?? false
    }

    /// Quita de inmediato fotos que se acaban de borrar, sin esperar a la siguiente lectura.
    func forget(_ ids: [String]) {
        guard !isPreview, !ids.isEmpty else { return }
        let gone = Set(ids)
        for id in gone { snapshot?.positions[id] = nil }
        allIDs.removeAll { gone.contains($0) }
        revision += 1
    }

    /// Al volver a la app: solo relee si el permiso cambió. Los cambios en las fotos ya
    /// llegan por el observador.
    func refreshAccess() {
        guard !isPreview else { return }
        let current = Self.map(PHPhotoLibrary.authorizationStatus(for: .readWrite))
        guard current != access else { return }
        access = current
        if canRead { start() } else { reload() }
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
        guard observer == nil else {
            reload()
            return
        }
        let observer = ChangeObserver { [weak self] in
            Task { @MainActor in self?.reload() }
        }
        PHPhotoLibrary.shared().register(observer)
        self.observer = observer
        reload()
    }

    /// Relee la fototeca fuera del hilo principal. Si llegan varios avisos mientras lee,
    /// se juntan en una sola lectura más.
    func reload() {
        guard !isPreview else { return }
        access = Self.map(PHPhotoLibrary.authorizationStatus(for: .readWrite))
        guard canRead else {
            snapshot = nil
            allIDs = []
            isLoaded = false
            return
        }
        guard loadTask == nil else {
            needsAnotherLoad = true
            return
        }
        loadTask = Task {
            repeat {
                needsAnotherLoad = false
                apply(await Self.fetchSnapshot())
            } while needsAnotherLoad
            loadTask = nil
        }
    }

    private func apply(_ fresh: Snapshot) {
        guard canRead else { return }
        snapshot = fresh
        // Cambios de iCloud o de metadatos no mueven la lista: no se redibuja nada.
        guard !isLoaded || fresh.ids != allIDs else { return }
        allIDs = fresh.ids
        isLoaded = true
        revision += 1
        onReload?(Set(fresh.ids))
    }

    private nonisolated struct Snapshot: @unchecked Sendable {
        let result: PHFetchResult<PHAsset>
        let ids: [String]
        var positions: [String: Int]
    }

    @concurrent
    private nonisolated static func fetchSnapshot() async -> Snapshot {
        let options = PHFetchOptions()
        options.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
        let result = PHAsset.fetchAssets(with: .image, options: options)
        var ids: [String] = []
        var positions: [String: Int] = [:]
        ids.reserveCapacity(result.count)
        positions.reserveCapacity(result.count)
        for index in 0..<result.count {
            autoreleasepool {
                let id = result.object(at: index).localIdentifier
                ids.append(id)
                positions[id] = index
            }
        }
        return Snapshot(result: result, ids: ids, positions: positions)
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

    /// Sin fototeca: ids inventados que `AssetImage` dibuja como recuadros de color.
    init(previewIDs: [String], access: Access = .authorized) {
        isPreview = true
        self.access = access
        allIDs = previewIDs
        isLoaded = true
    }
}
