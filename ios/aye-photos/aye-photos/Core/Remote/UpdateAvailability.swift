import Foundation
import Observation

/// Estado de actualización de la app frente a lo que publica la configuración remota.
@Observable
final class UpdateAvailability {
    static let shared = UpdateAvailability()

    /// Días mínimos entre dos avisos de versión nueva para la misma versión.
    static let noticeIntervalDays = 3
    private static let noticedKey = "remoteUpdate.noticedAt"

    private(set) var status: UpdateStatus = .upToDate
    /// Enlace de la tienda que trae la configuración, ya validado.
    private(set) var storeURL: URL?
    private(set) var blockingTitle: String?
    private(set) var blockingBody: String?
    /// Fecha de la última consulta exitosa.
    private(set) var lastCheckedAt: Date?

    @ObservationIgnored private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    /// A dónde lleva "Actualizar". Sin enlace, el botón no aparece.
    var updateURL: URL? { storeURL ?? AppConfig.appStoreURL }

    /// La actualización obligatoria nunca se muestra sin un enlace para actualizar.
    var isBlocking: Bool { status == .blockRequired && updateURL != nil }

    func apply(config: RemoteConfig, checkedAt: Date?) {
        status = AppVersion.updateStatus(
            current: AppConfigService.currentVersion,
            latest: config.latestVersion.flatMap { AppVersion($0) },
            recommended: config.recommendedVersion.flatMap { AppVersion($0) },
            minimum: config.minimumVersion.flatMap { AppVersion($0) },
            blockingEnabled: config.blocking.enabled)
        storeURL = config.storeUrl
            .flatMap { ContentSafety.isAllowedURL($0) ? URL(string: $0) : nil }
        let language = AppConfigService.language
        blockingTitle = config.blocking.title.resolved(language: language)
            .map { ContentSafety.clean($0, maxLength: ContentSafety.maxTitleLength) }
        blockingBody = config.blocking.body.resolved(language: language)
            .map { ContentSafety.clean($0, maxLength: ContentSafety.maxBodyLength) }
        if let checkedAt { lastCheckedAt = checkedAt }
    }

    /// La versión de la que hay que avisar ahora, si no se avisó hace poco.
    func versionToAnnounce(now: Date = .now) -> AppVersion? {
        let version: AppVersion
        switch status {
        case .available(let new), .recommended(let new): version = new
        case .upToDate, .blockRequired: return nil
        }
        guard let last = noticedAt()[version.description] else { return version }
        return now.timeIntervalSince(last) >= TimeInterval(Self.noticeIntervalDays) * 86_400 ? version : nil
    }

    func markAnnounced(_ version: AppVersion, now: Date = .now) {
        var map = noticedAt()
        map[version.description] = now
        if let data = try? JSONEncoder().encode(map) {
            defaults.set(data, forKey: Self.noticedKey)
        }
    }

    private func noticedAt() -> [String: Date] {
        guard let data = defaults.data(forKey: Self.noticedKey),
              let map = try? JSONDecoder().decode([String: Date].self, from: data) else { return [:] }
        return map
    }
}
