import Foundation

nonisolated enum MessageSurface: Sendable, Hashable {
    case card
    case sheet
}

/// Lo que la app recuerda de cada aviso.
nonisolated struct MessageDisplayState: Sendable, Hashable, Codable {
    var lastShownAt: Date?
    var timesShown = 0
    var dismissed = false
}

nonisolated struct PlannedMessage: Sendable, Hashable, Identifiable {
    var id: String
    var type: RemoteMessageType
    var title: String
    var body: String
    var ctaLabel: String?
    var ctaKind: RemoteCTAKind?
    var ctaValue: String?
    var dismissible: Bool
    var priority: Int
}

/// Función pura que elige qué avisos tocan: máximo 2 tarjetas y 1 hoja.
nonisolated enum MessagePlanner {
    static let maxCards = 2
    static let maxSheets = 1

    static func plan(
        config: RemoteConfig,
        now: Date,
        appVersion: AppVersion,
        language: String,
        states: [String: MessageDisplayState],
        surface: MessageSurface
    ) -> [PlannedMessage] {
        if config.isFeatureDisabled("remote_messages") { return [] }
        let lang = language.lowercased()

        let eligible = config.messages.filter { message in
            isEligible(message, now: now, appVersion: appVersion, language: lang,
                       state: states[message.id] ?? MessageDisplayState(), surface: surface)
        }
        let sorted = eligible.sorted { a, b in
            // Un crítico no cerrable siempre se muestra: ningún otro le quita el lugar.
            if isLocked(a) != isLocked(b) { return isLocked(a) }
            if a.priority != b.priority { return a.priority > b.priority }
            switch (a.startsAt, b.startsAt) {
            case let (x?, y?) where x != y: return x > y
            case (_?, nil): return true
            case (nil, _?): return false
            default: return a.id < b.id
            }
        }
        let limit = surface == .card ? maxCards : maxSheets
        return sorted.prefix(limit).map { message in
            PlannedMessage(
                id: message.id, type: message.type,
                title: message.title.resolved(language: lang) ?? "",
                body: message.body.resolved(language: lang) ?? "",
                ctaLabel: message.cta?.label.resolved(language: lang),
                ctaKind: message.cta?.kind, ctaValue: message.cta?.value,
                dismissible: message.dismissible, priority: message.priority)
        }
    }

    private static func isLocked(_ message: RemoteMessage) -> Bool {
        message.type == .critical && !message.dismissible
    }

    static func isEligible(
        _ message: RemoteMessage, now: Date, appVersion: AppVersion, language: String,
        state: MessageDisplayState, surface: MessageSurface
    ) -> Bool {
        switch surface {
        case .card: guard message.channels.card else { return false }
        case .sheet: guard message.channels.sheet else { return false }
        }
        if let start = message.startsAt, now < start { return false }
        if let end = message.endsAt, now > end { return false }
        if let text = message.minAppVersion {
            guard let minimum = AppVersion(text), appVersion >= minimum else { return false }
        }
        if let text = message.maxAppVersion {
            guard let maximum = AppVersion(text), appVersion <= maximum else { return false }
        }
        if !message.languages.isEmpty, !message.languages.map({ $0.lowercased() }).contains(language) { return false }

        // Crítico y no cerrable: siempre se muestra (dentro de fechas, versión, idioma y canal).
        if isLocked(message) { return true }

        switch message.frequency.mode {
        case .once:
            return state.timesShown == 0 && state.lastShownAt == nil && !state.dismissed
        case .everyDays:
            guard let last = state.lastShownAt else { return true }
            return now.timeIntervalSince(last) >= TimeInterval(max(message.frequency.days ?? 1, 0)) * 86_400
        case .everyLaunch:
            // Un aviso cerrado y cerrable no vuelve.
            return !(state.dismissed && message.dismissible)
        }
    }
}
