import Foundation
import Observation

/// Cliente de la configuración remota (avisos, versiones e interruptores).
///
/// - Sin dirección o sin llaves públicas (`AppConfig.isRemoteEnabled`) no hace ninguna petición
///   ni lee la copia guardada.
/// - Al crearse carga la copia guardada; `refresh()` pide la nueva. Nunca bloquea el arranque ni
///   muestra errores.
/// - Solo manda versión, compilación e idioma. Sin cookies ni identificadores.
/// - Respuesta o copia sin firma válida: se descarta.
///
/// Pruebas sin servidor (solo DEBUG): la preferencia `debug.remoteFixture` en verdadero (por ejemplo
/// con el argumento de arranque `-debug.remoteFixture YES`) carga una configuración de ejemplo.
@Observable
final class AppConfigService {
    static let shared = AppConfigService()

    /// La última configuración verificada, de la red o de la copia guardada.
    private(set) var config: RemoteConfig?
    /// Sube cada vez que cambia la configuración, para volver a evaluar las hojas.
    private(set) var revision = 0
    /// Hay de dónde leer configuración (servidor o ejemplo de depuración).
    private(set) var isActive = false

    private static let refreshInterval: TimeInterval = 15 * 60
    private static let timeout: TimeInterval = 5
    private static let lastAttemptKey = "remoteConfig.lastAttemptAt"
    private static let lastCheckedKey = "remoteConfig.lastCheckedAt"

    @ObservationIgnored private var didRefreshThisLaunch = false
    @ObservationIgnored private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        #if DEBUG
        if defaults.bool(forKey: "debug.remoteFixture") {
            isActive = true
            apply(Self.fixture, checkedAt: .now)
            return
        }
        #endif
        guard AppConfig.isRemoteEnabled else { return }
        isActive = true
        loadCached()
    }

    // MARK: - Versión e idioma

    static var currentVersion: AppVersion {
        AppVersion(AppInfo.version) ?? AppVersion("0.0")!
    }

    /// "es" o "en" según el idioma del teléfono.
    static var language: String {
        Locale.current.language.languageCode?.identifier == "en" ? "en" : "es"
    }

    // MARK: - Red

    /// Pide la configuración nueva. Una vez por apertura y como máximo cada 15 minutos.
    func refresh() async {
        #if DEBUG
        if defaults.bool(forKey: "debug.remoteFixture") { return }
        #endif
        guard AppConfig.isRemoteEnabled, let base = AppConfig.remoteConfigBaseURL, !didRefreshThisLaunch else { return }
        if let last = defaults.object(forKey: Self.lastAttemptKey) as? Date,
           Date.now.timeIntervalSince(last) < Self.refreshInterval { return }
        didRefreshThisLaunch = true
        defaults.set(Date.now, forKey: Self.lastAttemptKey)

        do {
            try await fetch(base: base)
        } catch {
            // Sin conexión o error del servidor: se queda la copia guardada, sin avisar.
        }
    }

    private func fetch(base: URL) async throws {
        var components = URLComponents(
            url: base.appendingPathComponent("v1/apps/\(AppConfig.remoteAppId)/config"),
            resolvingAgainstBaseURL: false)
        components?.queryItems = [
            URLQueryItem(name: "v", value: AppInfo.version),
            URLQueryItem(name: "b", value: AppInfo.build),
            URLQueryItem(name: "lang", value: Self.language)
        ]
        guard let url = components?.url else { return }

        var request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: Self.timeout)
        request.httpShouldHandleCookies = false
        // El ETag solo sirve si la copia guardada se pudo usar.
        if config != nil, let etag = storedETag() {
            request.setValue(etag, forHTTPHeaderField: "If-None-Match")
        }

        let session = URLSession(configuration: .ephemeral)
        defer { session.finishTasksAndInvalidate() }
        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else { return }

        switch http.statusCode {
        case 304:
            if let config {
                UpdateAvailability.shared.apply(config: config, checkedAt: recordCheck())
            }
        case 200:
            guard let decoded = verified(data) else { return }
            save(raw: data, etag: http.value(forHTTPHeaderField: "ETag"))
            apply(decoded, checkedAt: recordCheck())
        default:
            return
        }
    }

    /// Nula si la firma no es válida, el formato no se entiende o es de otra app.
    private func verified(_ data: Data) -> RemoteConfig? {
        guard ConfigSignature.isValid(json: data, publicKeys: AppConfig.remotePublicKeys),
              let decoded = try? RemoteConfig.decode(from: data),
              decoded.appId == AppConfig.remoteAppId else { return nil }
        return decoded
    }

    private func recordCheck() -> Date {
        let now = Date.now
        defaults.set(now, forKey: Self.lastCheckedKey)
        return now
    }

    // MARK: - Copia guardada

    private var cacheFolder: URL? {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first
    }

    private var rawURL: URL? { cacheFolder?.appendingPathComponent("remote-config.json") }
    private var etagURL: URL? { cacheFolder?.appendingPathComponent("remote-config.etag") }

    private func storedETag() -> String? {
        etagURL.flatMap { try? String(contentsOf: $0, encoding: .utf8) }
    }

    private func save(raw: Data, etag: String?) {
        if let rawURL { try? raw.write(to: rawURL, options: .atomic) }
        if let etagURL {
            if let etag {
                try? etag.write(to: etagURL, atomically: true, encoding: .utf8)
            } else {
                try? FileManager.default.removeItem(at: etagURL)
            }
        }
    }

    private func loadCached() {
        guard let rawURL, let raw = try? Data(contentsOf: rawURL), let decoded = verified(raw) else { return }
        apply(decoded, checkedAt: defaults.object(forKey: Self.lastCheckedKey) as? Date)
    }

    private func apply(_ newConfig: RemoteConfig, checkedAt: Date?) {
        config = newConfig
        UpdateAvailability.shared.apply(config: newConfig, checkedAt: checkedAt)
        MessageStore.shared.plan(config: newConfig)
        revision += 1
    }

    // MARK: - Configuración de ejemplo (DEBUG)

    #if DEBUG
    private static var fixture: RemoteConfig {
        RemoteConfig(
            appId: AppConfig.remoteAppId,
            latestVersion: "99.0",
            recommendedVersion: "99.0",
            minimumVersion: "1.0",
            // Enlace inventado: la app todavía no está en la tienda.
            storeUrl: "https://apps.apple.com/mx/app/id0000000000",
            blocking: RemoteBlocking(
                enabled: false,
                title: ["es": "Actualización necesaria"],
                body: ["es": "Esta versión ya no se puede usar. Las decisiones guardadas se conservan."]),
            messages: [
                RemoteMessage(
                    id: "fixture-info",
                    title: ["es": "Revisar un poco cada día"],
                    body: ["es": "Unos minutos bastan para mantener la fototeca en orden."],
                    cta: RemoteCTA(label: ["es": "Ver estadísticas"], kind: .route, value: "stats"),
                    channels: RemoteChannels(card: true),
                    priority: 1,
                    frequency: RemoteFrequency(mode: .everyLaunch)),
                RemoteMessage(
                    id: "fixture-promo",
                    type: .promo,
                    title: ["es": "Conocer las novedades"],
                    body: ["es": "Un repaso de lo que se puede hacer en AyePhotos."],
                    cta: RemoteCTA(label: ["es": "Ver novedades"], kind: .route, value: "whats-new"),
                    channels: RemoteChannels(sheet: true),
                    frequency: RemoteFrequency(mode: .everyLaunch))
            ])
    }
    #endif
}
