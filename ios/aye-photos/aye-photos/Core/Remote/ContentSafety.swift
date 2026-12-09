import Foundation

/// Lo que llega de fuera no es confiable: aquí se limpia y se limita.
nonisolated enum ContentSafety {
    static let maxTitleLength = 80
    static let maxBodyLength = 400

    /// Solo https hacia los dominios permitidos, sin usuario, contraseña ni puerto.
    static func isAllowedURL(_ text: String) -> Bool {
        guard let components = URLComponents(string: text),
              components.scheme?.lowercased() == "https",
              components.user == nil, components.password == nil, components.port == nil,
              let host = components.host?.lowercased() else { return false }
        return AppConfig.allowedHosts.contains(host)
    }

    static func isAllowedRoute(_ value: String) -> Bool { AppConfig.allowedRoutes.contains(value) }

    /// Quita caracteres de control (saltos y tabuladores pasan a espacio), recorta y corta a `maxLength`.
    static func clean(_ text: String, maxLength: Int) -> String {
        var scalars = String.UnicodeScalarView()
        for scalar in text.unicodeScalars {
            if scalar == "\n" || scalar == "\r" || scalar == "\t" {
                scalars.append(" ")
            } else if scalar.properties.generalCategory != .control {
                scalars.append(scalar)
            }
        }
        let trimmed = String(scalars).trimmingCharacters(in: .whitespacesAndNewlines)
        return String(trimmed.prefix(maxLength)).trimmingCharacters(in: .whitespaces)
    }
}

nonisolated extension RemoteMessage {
    /// El aviso con textos limpios, o nulo si se debe descartar (sin título o destino no permitido).
    func sanitized() -> RemoteMessage? {
        func cleanMap(_ map: LocalizedText, max: Int) -> LocalizedText {
            var out: LocalizedText = [:]
            for (key, value) in map {
                let cleaned = ContentSafety.clean(value, maxLength: max)
                if !cleaned.isEmpty { out[key.lowercased()] = cleaned }
            }
            return out
        }
        var copy = self
        copy.title = cleanMap(title, max: ContentSafety.maxTitleLength)
        copy.body = cleanMap(body, max: ContentSafety.maxBodyLength)
        guard !copy.title.isEmpty, !id.isEmpty else { return nil }

        if var cta = copy.cta {
            switch cta.kind {
            case .url:
                guard let value = cta.value, ContentSafety.isAllowedURL(value) else { return nil }
            case .route:
                guard let value = cta.value, ContentSafety.isAllowedRoute(value) else { return nil }
            case .store:
                cta.value = nil
            default:
                copy.cta = nil // tipo futuro que esta versión no entiende: sin botón
                return copy
            }
            cta.label = cleanMap(cta.label, max: ContentSafety.maxTitleLength)
            copy.cta = cta.label.isEmpty ? nil : cta
        }
        return copy
    }
}
