import Foundation

/// Valores fijos de la app para los avisos remotos. Hoy todo está apagado: no hay servidor.
/// Antes de encenderlo, primero las llaves públicas y después la dirección.
nonisolated enum AppConfig {
    /// Identificador de la app en el servidor de configuración.
    static let remoteAppId = "aye-photos"
    /// Nula mientras el servidor no exista: con nula no se hace ninguna petición.
    static let remoteConfigBaseURL: URL? = nil
    /// Llaves públicas Ed25519 (32 bytes) por `key_id`. Sin llaves tampoco se hace ninguna petición.
    static let remotePublicKeys: [String: Data] = [:]
    /// Enlace de la app en la App Store. Todavía no existe.
    static let appStoreURL: URL? = nil

    /// Dominios a los que puede llevar un enlace recibido.
    static let allowedHosts: Set<String> = [
        "ayeapps.com", "www.ayeapps.com", "config.ayeapps.com", "apps.apple.com", "itunes.apple.com"
    ]
    /// Pantallas internas a las que puede llevar un aviso.
    static let allowedRoutes: Set<String> = ["review", "kept", "flagged", "stats", "settings", "whats-new"]

    /// Solo con dirección y llaves se usa la red o la copia guardada.
    static var isRemoteEnabled: Bool {
        remoteConfigBaseURL != nil && !remotePublicKeys.isEmpty
    }
}
