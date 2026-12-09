import Foundation

/// Arma el correo a soporte con datos de diagnóstico. Solo números y versiones: nunca
/// identificadores ni datos de las fotos.
enum SupportMail {
    static let address = "soporte@ayeapps.com"
    static let subject = "Soporte AyePhotos"

    /// Datos que la pantalla lee del entorno y de la fototeca.
    struct Diagnostics {
        var themeChosen: String
        var themeEffective: String
        var textSize: String
        var photoAccess: String
        var visibleCount: Int
        var keptCount: Int
        var flaggedCount: Int
        var deletedCount: Int
    }

    static func url(_ diagnostics: Diagnostics, now: Date = .now) -> URL? {
        var components = URLComponents()
        components.scheme = "mailto"
        components.path = address
        components.queryItems = [
            URLQueryItem(name: "subject", value: subject),
            URLQueryItem(name: "body", value: body(diagnostics, now: now))
        ]
        // URLComponents deja el "+" sin codificar y algunos clientes lo leen como espacio.
        if let query = components.percentEncodedQuery {
            components.percentEncodedQuery = query.replacingOccurrences(of: "+", with: "%2B")
        }
        return components.url
    }

    static func body(_ diagnostics: Diagnostics, now: Date = .now) -> String {
        let system = ProcessInfo.processInfo.operatingSystemVersion
        let locale = Locale.current
        let language = locale.language.languageCode?.identifier ?? "?"
        let region = locale.region?.identifier ?? "?"

        let lines = [
            "Escribir el problema arriba de esta línea.",
            "",
            "----- Datos de diagnóstico -----",
            "App: \(AppInfo.version) (\(AppInfo.build))",
            "iOS: \(system.majorVersion).\(system.minorVersion).\(system.patchVersion)",
            "Modelo: \(modelIdentifier())",
            "Idioma y región: \(language)_\(region)",
            "Tema elegido: \(diagnostics.themeChosen)",
            "Tema efectivo: \(diagnostics.themeEffective)",
            "Tamaño de texto: \(diagnostics.textSize)",
            "Acceso a Fotos: \(diagnostics.photoAccess)",
            "Fotos visibles: \(diagnostics.visibleCount)",
            "Se quedan: \(diagnostics.keptCount)",
            "Por borrar: \(diagnostics.flaggedCount)",
            "Borradas: \(diagnostics.deletedCount)",
            "Generado: \(ISO8601DateFormatter().string(from: now))",
            ""
        ]
        return lines.joined(separator: "\n")
    }

    /// Identificador de modelo (por ejemplo iPhone16,2), tal como lo da `uname`.
    private static func modelIdentifier() -> String {
        var system = utsname()
        uname(&system)
        return withUnsafeBytes(of: &system.machine) { buffer in
            String(decoding: buffer.prefix { $0 != 0 }, as: UTF8.self)
        }
    }
}
