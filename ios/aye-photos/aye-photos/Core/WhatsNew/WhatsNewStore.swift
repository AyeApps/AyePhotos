import Foundation

nonisolated struct WhatsNewItem: Decodable, Hashable, Identifiable, Sendable {
    let icon: String
    let title: String
    let body: String
    var id: String { title }
}

nonisolated struct WhatsNewEntry: Decodable, Hashable, Identifiable, Sendable {
    let version: String
    let date: String
    let title: String
    let showOnUpdate: Bool
    let items: [WhatsNewItem]
    var id: String { version }

    /// La fecha del JSON ("2026-12-09") lista para mostrar.
    @MainActor var displayDate: String? {
        let parser = DateFormatter()
        parser.locale = Locale(identifier: "en_US_POSIX")
        parser.dateFormat = "yyyy-MM-dd"
        guard let parsed = parser.date(from: date) else { return nil }
        return AppInfo.format(date: parsed)
    }
}

/// Novedades incluidas en la app (funcionan sin internet) y control de cuándo mostrarlas.
final class WhatsNewStore {
    static let shared = WhatsNewStore()
    private static let lastSeenKey = "whatsNew.lastSeenVersion"

    /// Más nueva primero. Si el archivo falla, queda vacío y no se rompe nada.
    let entries: [WhatsNewEntry]
    private let defaults: UserDefaults
    private let currentVersion: String

    init(
        entries: [WhatsNewEntry]? = nil,
        defaults: UserDefaults = .standard,
        currentVersion: String = AppInfo.version
    ) {
        self.entries = entries ?? Self.loadBundled()
        self.defaults = defaults
        self.currentVersion = currentVersion
    }

    private static func loadBundled() -> [WhatsNewEntry] {
        guard let url = Bundle.main.url(forResource: "WhatsNew", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode([WhatsNewEntry].self, from: data) else { return [] }
        return decoded
    }

    /// "1.0" y "1.0.0" son la misma versión: se quitan los ceros del final.
    private static func normalized(_ version: String) -> String {
        var parts = version.split(separator: ".").map { Int($0) ?? 0 }
        while parts.last == 0 { parts.removeLast() }
        return parts.map(String.init).joined(separator: ".")
    }

    private var lastSeenVersion: String? { defaults.string(forKey: Self.lastSeenKey) }

    /// Entrada de la versión que está instalada, si trae novedades.
    private var currentEntry: WhatsNewEntry? {
        entries.first { Self.normalized($0.version) == Self.normalized(currentVersion) }
    }

    /// Instalación nueva (sin versión vista y sin tutorial visto): se marca como vista sin mostrar nada.
    func prepareAtLaunch(hasSeenOnboarding: Bool) {
        if lastSeenVersion == nil, !hasSeenOnboarding {
            markSeen()
        }
    }

    /// La entrada que toca mostrar sola al abrir: la de la versión actual, con `showOnUpdate` y sin ver.
    func entryToShowOnLaunch() -> WhatsNewEntry? {
        guard let entry = currentEntry, entry.showOnUpdate else { return nil }
        if let lastSeenVersion, Self.normalized(lastSeenVersion) == Self.normalized(currentVersion) {
            return nil
        }
        return entry
    }

    func markSeen() {
        defaults.set(currentVersion, forKey: Self.lastSeenKey)
    }
}
