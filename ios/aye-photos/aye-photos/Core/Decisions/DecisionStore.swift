import Foundation
import Observation

/// Lo que se decidió de una foto. Una foto sin decisión está pendiente (sale en Revisar).
nonisolated enum Decision: String, Codable, Sendable, CaseIterable {
    /// Deslizar a la derecha.
    case kept
    /// Deslizar a la izquierda. Nada se borra hasta "Borrar todas" en Por borrar.
    case flagged
}

nonisolated struct DecisionEntry: Codable, Sendable, Equatable {
    var decision: Decision
    var decidedAt: Date
}

/// Contadores de toda la vida de la app. No bajan al mover fotos entre listas,
/// salvo `undoLastSwipe`, que deshace el swipe como si no hubiera pasado.
nonisolated struct LifetimeStats: Codable, Sendable, Equatable {
    var swipeCount = 0
    var keptSwipes = 0
    var flaggedSwipes = 0
    /// Fotos que pasaron de Por borrar a Se queda: falsos positivos que se salvaron.
    var rescuedCount = 0
    var deletedCount = 0
    var deletedBytes: Int64 = 0
    /// Veces que se usó "Borrar todas" con éxito.
    var cleanupCount = 0
    var biggestCleanupBytes: Int64 = 0
    var firstSwipeAt: Date?
    /// Swipes por día, con la llave "aaaa-MM-dd" en la zona horaria del teléfono.
    var swipesByDay: [String: Int] = [:]
}

/// Decisiones y estadísticas, guardadas en un JSON en Application Support.
/// Todo se identifica por `PHAsset.localIdentifier`.
@Observable
final class DecisionStore {
    private(set) var entries: [String: DecisionEntry] = [:] {
        didSet { listCache = [:] }
    }
    private(set) var stats = LifetimeStats()
    /// Ids que se deslizaron en Revisar, el último al final. No se guarda en disco.
    private(set) var undoStack: [String] = []

    @ObservationIgnored private let fileURL: URL?
    /// Las listas ya ordenadas: las pantallas las piden en cada redibujado.
    @ObservationIgnored private var listCache: [Decision: [String]] = [:]
    @ObservationIgnored private var saveTask: Task<Void, Never>?
    @ObservationIgnored private var hasUnsavedChanges = false

    /// `fileURL` nil = solo en memoria (previews).
    init(fileURL: URL? = DecisionStore.defaultFileURL) {
        self.fileURL = fileURL
        load()
    }

    static var defaultFileURL: URL {
        URL.applicationSupportDirectory.appending(path: "decisions.json")
    }

    // MARK: Lectura

    func decision(for id: String) -> Decision? {
        entries[id]?.decision
    }

    /// Ids con esa decisión, del más reciente al más viejo.
    func ids(_ decision: Decision) -> [String] {
        // Leer `entries` antes del caché mantiene a la pantalla observando los cambios.
        let entries = self.entries
        if let cached = listCache[decision] { return cached }
        let list = entries
            .filter { $0.value.decision == decision }
            .sorted { $0.value.decidedAt > $1.value.decidedAt }
            .map(\.key)
        listCache[decision] = list
        return list
    }

    func count(_ decision: Decision) -> Int {
        ids(decision).count
    }

    var canUndo: Bool { !undoStack.isEmpty }

    /// Swipes de hoy.
    var swipesToday: Int {
        stats.swipesByDay[Self.dayKey(.now)] ?? 0
    }

    /// Días seguidos con al menos un swipe, contando hasta hoy (o hasta ayer si hoy aún no hay).
    var streakDays: Int {
        let calendar = Calendar.current
        var day = calendar.startOfDay(for: .now)
        if (stats.swipesByDay[Self.dayKey(day)] ?? 0) == 0 {
            guard let yesterday = calendar.date(byAdding: .day, value: -1, to: day) else { return 0 }
            day = yesterday
        }
        var streak = 0
        while (stats.swipesByDay[Self.dayKey(day)] ?? 0) > 0 {
            streak += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: day) else { break }
            day = previous
        }
        return streak
    }

    // MARK: Escritura

    /// Un swipe en Revisar. Cuenta en las estadísticas y se puede deshacer.
    func swipe(_ id: String, as decision: Decision) {
        entries[id] = DecisionEntry(decision: decision, decidedAt: .now)
        stats.swipeCount += 1
        switch decision {
        case .kept: stats.keptSwipes += 1
        case .flagged: stats.flaggedSwipes += 1
        }
        if stats.firstSwipeAt == nil { stats.firstSwipeAt = .now }
        stats.swipesByDay[Self.dayKey(.now), default: 0] += 1
        undoStack.append(id)
        if undoStack.count > 50 { undoStack.removeFirst() }
        save()
    }

    /// Deshace el último swipe: la foto vuelve a pendiente y los contadores regresan.
    /// Devuelve el id para que Revisar la vuelva a poner arriba.
    @discardableResult
    func undoLastSwipe() -> String? {
        guard let id = undoStack.popLast() else { return nil }
        if let entry = entries.removeValue(forKey: id) {
            stats.swipeCount = max(0, stats.swipeCount - 1)
            switch entry.decision {
            case .kept: stats.keptSwipes = max(0, stats.keptSwipes - 1)
            case .flagged: stats.flaggedSwipes = max(0, stats.flaggedSwipes - 1)
            }
            let key = Self.dayKey(entry.decidedAt)
            if let n = stats.swipesByDay[key] {
                stats.swipesByDay[key] = n > 1 ? n - 1 : nil
            }
        }
        save()
        return id
    }

    /// Mover una foto entre listas desde Se queda / Por borrar. No es un swipe.
    func move(_ id: String, to decision: Decision) {
        let previous = entries[id]?.decision
        guard previous != decision else { return }
        if previous == .flagged, decision == .kept { stats.rescuedCount += 1 }
        entries[id] = DecisionEntry(decision: decision, decidedAt: .now)
        undoStack.removeAll { $0 == id }
        save()
    }

    /// La foto vuelve a estar pendiente y sale otra vez en Revisar.
    func sendBackToReview(_ id: String) {
        guard entries.removeValue(forKey: id) != nil else { return }
        undoStack.removeAll { $0 == id }
        save()
    }

    /// Lo llama `AppModel` después de que iOS confirmó el borrado.
    func recordDeletion(ids: [String], bytes: Int64) {
        guard !ids.isEmpty else { return }
        for id in ids { entries.removeValue(forKey: id) }
        let deleted = Set(ids)
        undoStack.removeAll { deleted.contains($0) }
        stats.deletedCount += ids.count
        stats.deletedBytes += bytes
        stats.cleanupCount += 1
        stats.biggestCleanupBytes = max(stats.biggestCleanupBytes, bytes)
        save()
        flush()
    }

    /// Quita decisiones de fotos que ya no existen (se borraron fuera de la app).
    func prune(keeping existing: Set<String>) {
        let missing = entries.keys.filter { !existing.contains($0) }
        guard !missing.isEmpty else { return }
        for id in missing { entries.removeValue(forKey: id) }
        undoStack.removeAll { !existing.contains($0) }
        save()
    }

    // MARK: Disco

    private nonisolated struct Snapshot: Codable {
        var entries: [String: DecisionEntry]
        var stats: LifetimeStats
    }

    private func load() {
        guard let fileURL, let data = try? Data(contentsOf: fileURL),
              let snapshot = try? JSONDecoder().decode(Snapshot.self, from: data) else { return }
        entries = snapshot.entries
        stats = snapshot.stats
    }

    /// Junta los cambios de un segundo y los escribe fuera del hilo principal, para que
    /// deslizar no se trabe cuando ya hay miles de decisiones.
    private func save() {
        guard fileURL != nil else { return }
        hasUnsavedChanges = true
        guard saveTask == nil else { return }
        saveTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(1))
            guard !Task.isCancelled else { return }
            self?.writePending()
        }
    }

    private func writePending() {
        saveTask = nil
        guard hasUnsavedChanges, let fileURL else { return }
        hasUnsavedChanges = false
        let snapshot = Snapshot(entries: entries, stats: stats)
        Self.writer.async { Self.write(snapshot, to: fileURL) }
    }

    /// Escribe ya lo pendiente y espera. Se llama al salir de la app y después de borrar.
    func flush() {
        saveTask?.cancel()
        writePending()
        Self.writer.sync {}
    }

    private nonisolated static let writer = DispatchQueue(label: "com.ayeapps.ayephotos.decisions", qos: .utility)

    private nonisolated static func write(_ snapshot: Snapshot, to fileURL: URL) {
        do {
            let data = try JSONEncoder().encode(snapshot)
            try FileManager.default.createDirectory(
                at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
            try data.write(to: fileURL, options: .atomic)
        } catch {
            assertionFailure("No se pudieron guardar las decisiones: \(error)")
        }
    }

    static func dayKey(_ date: Date) -> String {
        let c = Calendar.current.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }
}

extension DecisionStore {
    /// Solo en memoria, con decisiones y estadísticas de ejemplo para previews.
    static func preview(kept: [String] = [], flagged: [String] = [], stats: LifetimeStats = .preview) -> DecisionStore {
        let store = DecisionStore(fileURL: nil)
        var date = Date.now
        for id in kept { store.entries[id] = DecisionEntry(decision: .kept, decidedAt: date); date -= 60 }
        for id in flagged { store.entries[id] = DecisionEntry(decision: .flagged, decidedAt: date); date -= 60 }
        store.stats = stats
        return store
    }
}

extension LifetimeStats {
    static var preview: LifetimeStats {
        var s = LifetimeStats()
        s.swipeCount = 842
        s.keptSwipes = 511
        s.flaggedSwipes = 331
        s.rescuedCount = 12
        s.deletedCount = 297
        s.deletedBytes = 1_840_000_000
        s.cleanupCount = 3
        s.biggestCleanupBytes = 1_020_000_000
        s.firstSwipeAt = Calendar.current.date(byAdding: .day, value: -9, to: .now)
        for offset in 0..<4 {
            if let d = Calendar.current.date(byAdding: .day, value: -offset, to: .now) {
                s.swipesByDay[DecisionStore.dayKey(d)] = 40 + offset * 7
            }
        }
        return s
    }
}
