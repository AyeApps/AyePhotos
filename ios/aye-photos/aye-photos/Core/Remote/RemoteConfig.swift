import Foundation

// Formato de la respuesta del servidor de configuración. Tolerante: ignora campos desconocidos y un
// aviso mal formado se descarta solo.

/// Texto por idioma. Si falta el idioma pedido se usa `es`, y si tampoco hay, cualquier otro.
typealias LocalizedText = [String: String]

nonisolated extension Dictionary where Key == String, Value == String {
    func resolved(language: String) -> String? {
        if let value = self[language.lowercased()], !value.isEmpty { return value }
        if let value = self["es"], !value.isEmpty { return value }
        return sorted { $0.key < $1.key }.first { !$0.value.isEmpty }?.value
    }
}

/// Tipo de aviso. Abierto para tolerar tipos futuros.
nonisolated struct RemoteMessageType: RawRepresentable, Codable, Sendable, Hashable {
    let rawValue: String
    init(rawValue: String) { self.rawValue = rawValue }
    static let info = RemoteMessageType(rawValue: "info")
    static let promo = RemoteMessageType(rawValue: "promo")
    static let update = RemoteMessageType(rawValue: "update")
    static let maintenance = RemoteMessageType(rawValue: "maintenance")
    static let critical = RemoteMessageType(rawValue: "critical")
}

/// Tipo de destino del botón. Abierto.
nonisolated struct RemoteCTAKind: RawRepresentable, Codable, Sendable, Hashable {
    let rawValue: String
    init(rawValue: String) { self.rawValue = rawValue }
    static let url = RemoteCTAKind(rawValue: "url")
    static let store = RemoteCTAKind(rawValue: "store")
    static let route = RemoteCTAKind(rawValue: "route")
}

nonisolated struct RemoteCTA: Codable, Sendable, Hashable {
    var label: LocalizedText
    var kind: RemoteCTAKind
    var value: String?
}

nonisolated struct RemoteChannels: Codable, Sendable, Hashable {
    var card: Bool
    var sheet: Bool
    var push: Bool

    init(card: Bool = false, sheet: Bool = false, push: Bool = false) {
        self.card = card
        self.sheet = sheet
        self.push = push
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Keys.self)
        card = try container.decodeIfPresent(Bool.self, forKey: .card) ?? false
        sheet = try container.decodeIfPresent(Bool.self, forKey: .sheet) ?? false
        push = try container.decodeIfPresent(Bool.self, forKey: .push) ?? false
    }

    private nonisolated enum Keys: String, CodingKey { case card, sheet, push }
}

nonisolated struct RemoteFrequency: Codable, Sendable, Hashable {
    nonisolated enum Mode: String, Codable, Sendable, Hashable {
        case once
        case everyDays = "every_days"
        case everyLaunch = "every_launch"
    }

    var mode: Mode
    var days: Int?

    init(mode: Mode, days: Int? = nil) {
        self.mode = mode
        self.days = days
    }
}

nonisolated struct RemoteMessage: Codable, Sendable, Hashable, Identifiable {
    var id: String
    var type: RemoteMessageType
    var title: LocalizedText
    var body: LocalizedText
    var cta: RemoteCTA?
    var channels: RemoteChannels
    var startsAt: Date?
    var endsAt: Date?
    var minAppVersion: String?
    var maxAppVersion: String?
    var languages: [String]
    var priority: Int
    var dismissible: Bool
    var frequency: RemoteFrequency

    init(
        id: String, type: RemoteMessageType = .info, title: LocalizedText, body: LocalizedText = [:],
        cta: RemoteCTA? = nil, channels: RemoteChannels = RemoteChannels(card: true),
        startsAt: Date? = nil, endsAt: Date? = nil, minAppVersion: String? = nil, maxAppVersion: String? = nil,
        languages: [String] = [], priority: Int = 0, dismissible: Bool = true,
        frequency: RemoteFrequency = RemoteFrequency(mode: .once)
    ) {
        self.id = id
        self.type = type
        self.title = title
        self.body = body
        self.cta = cta
        self.channels = channels
        self.startsAt = startsAt
        self.endsAt = endsAt
        self.minAppVersion = minAppVersion
        self.maxAppVersion = maxAppVersion
        self.languages = languages
        self.priority = priority
        self.dismissible = dismissible
        self.frequency = frequency
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: Keys.self)
        id = try c.decode(String.self, forKey: .id)
        type = try c.decodeIfPresent(RemoteMessageType.self, forKey: .type) ?? .info
        title = try c.decodeIfPresent(LocalizedText.self, forKey: .title) ?? [:]
        body = try c.decodeIfPresent(LocalizedText.self, forKey: .body) ?? [:]
        cta = try c.decodeIfPresent(RemoteCTA.self, forKey: .cta)
        channels = try c.decodeIfPresent(RemoteChannels.self, forKey: .channels) ?? RemoteChannels()
        startsAt = try c.decodeIfPresent(Date.self, forKey: .startsAt)
        endsAt = try c.decodeIfPresent(Date.self, forKey: .endsAt)
        minAppVersion = try c.decodeIfPresent(String.self, forKey: .minAppVersion)
        maxAppVersion = try c.decodeIfPresent(String.self, forKey: .maxAppVersion)
        languages = try c.decodeIfPresent([String].self, forKey: .languages) ?? []
        priority = try c.decodeIfPresent(Int.self, forKey: .priority) ?? 0
        dismissible = try c.decodeIfPresent(Bool.self, forKey: .dismissible) ?? true
        // Una frecuencia que esta versión no entiende cuenta como "una vez".
        frequency = (try? c.decodeIfPresent(RemoteFrequency.self, forKey: .frequency)) ?? RemoteFrequency(mode: .once)
    }

    private nonisolated enum Keys: String, CodingKey {
        case id, type, title, body, cta, channels, startsAt, endsAt, minAppVersion, maxAppVersion
        case languages, priority, dismissible, frequency
    }
}

nonisolated struct RemoteBlocking: Codable, Sendable, Hashable {
    var enabled: Bool
    var title: LocalizedText
    var body: LocalizedText

    init(enabled: Bool = false, title: LocalizedText = [:], body: LocalizedText = [:]) {
        self.enabled = enabled
        self.title = title
        self.body = body
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: Keys.self)
        enabled = try c.decodeIfPresent(Bool.self, forKey: .enabled) ?? false
        title = try c.decodeIfPresent(LocalizedText.self, forKey: .title) ?? [:]
        body = try c.decodeIfPresent(LocalizedText.self, forKey: .body) ?? [:]
    }

    private nonisolated enum Keys: String, CodingKey { case enabled, title, body }
}

nonisolated struct RemoteConfig: Decodable, Sendable, Hashable {
    var schema: Int
    var appId: String
    var latestVersion: String?
    var recommendedVersion: String?
    var minimumVersion: String?
    var storeUrl: String?
    var blocking: RemoteBlocking
    var disabledFeatures: [String]
    /// Solo los avisos válidos (ya limpios); los mal formados se descartan al decodificar.
    var messages: [RemoteMessage]

    init(
        schema: Int = 1, appId: String, latestVersion: String? = nil, recommendedVersion: String? = nil,
        minimumVersion: String? = nil, storeUrl: String? = nil, blocking: RemoteBlocking = RemoteBlocking(),
        disabledFeatures: [String] = [], messages: [RemoteMessage] = []
    ) {
        self.schema = schema
        self.appId = appId
        self.latestVersion = latestVersion
        self.recommendedVersion = recommendedVersion
        self.minimumVersion = minimumVersion
        self.storeUrl = storeUrl
        self.blocking = blocking
        self.disabledFeatures = disabledFeatures
        self.messages = messages
    }

    private nonisolated struct Lossy<T: Decodable>: Decodable {
        let value: T?
        init(from decoder: Decoder) throws {
            value = try? T(from: decoder)
        }
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: Keys.self)
        schema = try c.decodeIfPresent(Int.self, forKey: .schema) ?? 1
        appId = try c.decode(String.self, forKey: .appId)
        latestVersion = try c.decodeIfPresent(String.self, forKey: .latestVersion)
        recommendedVersion = try c.decodeIfPresent(String.self, forKey: .recommendedVersion)
        minimumVersion = try c.decodeIfPresent(String.self, forKey: .minimumVersion)
        storeUrl = try c.decodeIfPresent(String.self, forKey: .storeUrl)
        blocking = (try? c.decodeIfPresent(RemoteBlocking.self, forKey: .blocking)) ?? RemoteBlocking()
        disabledFeatures = (try? c.decodeIfPresent([String].self, forKey: .disabledFeatures)) ?? []
        let raw = (try? c.decodeIfPresent([Lossy<RemoteMessage>].self, forKey: .messages)) ?? []
        messages = raw.compactMap { $0.value?.sanitized() }
    }

    private nonisolated enum Keys: String, CodingKey {
        case schema, appId, latestVersion, recommendedVersion, minimumVersion, storeUrl
        case blocking, disabledFeatures, messages
    }

    /// Claves en snake_case y fechas ISO 8601 (con o sin fracciones).
    static func decode(from data: Data) throws -> RemoteConfig {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        decoder.dateDecodingStrategy = .custom { dec in
            let text = try dec.singleValueContainer().decode(String.self)
            guard let date = RemoteConfig.parseDate(text) else {
                throw DecodingError.dataCorrupted(.init(codingPath: dec.codingPath, debugDescription: "Fecha inválida"))
            }
            return date
        }
        return try decoder.decode(RemoteConfig.self, from: data)
    }

    static func parseDate(_ text: String) -> Date? {
        let plain = ISO8601DateFormatter()
        plain.formatOptions = [.withInternetDateTime]
        if let date = plain.date(from: text) { return date }
        let fractional = ISO8601DateFormatter()
        fractional.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return fractional.date(from: text)
    }

    func isFeatureDisabled(_ flag: String) -> Bool { disabledFeatures.contains(flag) }
}
