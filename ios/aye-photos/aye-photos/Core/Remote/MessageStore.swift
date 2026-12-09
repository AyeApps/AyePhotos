import Foundation
import Observation

/// Historial de cada aviso (cuándo se mostró, cuántas veces y si se cerró) y los elegidos para esta apertura.
@Observable
final class MessageStore {
    static let shared = MessageStore()

    private static let statesKey = "remoteMessages.states"

    /// Tarjetas elegidas para Revisar en esta apertura (máximo dos; se ve una a la vez).
    private(set) var sessionCards: [PlannedMessage] = []
    /// Aviso elegido para la hoja en esta apertura, si hay.
    private(set) var sessionSheet: PlannedMessage?

    @ObservationIgnored private var states: [String: MessageDisplayState]
    /// Historial como estaba al abrir: así una tarjeta de "una sola vez" no desaparece en cuanto se
    /// registra como mostrada, aunque llegue una configuración nueva.
    @ObservationIgnored private let statesAtLaunch: [String: MessageDisplayState]
    @ObservationIgnored private var dismissedThisLaunch: Set<String> = []
    @ObservationIgnored private var shownThisLaunch: Set<String> = []
    @ObservationIgnored private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let stored = defaults.data(forKey: Self.statesKey)
            .flatMap { try? JSONDecoder().decode([String: MessageDisplayState].self, from: $0) } ?? [:]
        states = stored
        statesAtLaunch = stored
    }

    /// Elige tarjetas y hoja con la configuración actual.
    func plan(config: RemoteConfig, now: Date = .now) {
        var remaining = config
        remaining.messages.removeAll { dismissedThisLaunch.contains($0.id) }
        // Lo cerrado en aperturas anteriores ya viene en `statesAtLaunch`.
        func plan(_ surface: MessageSurface) -> [PlannedMessage] {
            MessagePlanner.plan(
                config: remaining, now: now, appVersion: AppConfigService.currentVersion,
                language: AppConfigService.language, states: statesAtLaunch, surface: surface)
        }
        sessionCards = plan(.card)
        sessionSheet = plan(.sheet).first
    }

    /// Cuenta una vez por apertura, aunque la vista aparezca varias veces.
    func markShown(_ id: String, now: Date = .now) {
        guard shownThisLaunch.insert(id).inserted else { return }
        var state = states[id] ?? MessageDisplayState()
        state.lastShownAt = now
        state.timesShown += 1
        states[id] = state
        persist()
    }

    func markDismissed(_ id: String) {
        var state = states[id] ?? MessageDisplayState()
        state.dismissed = true
        states[id] = state
        dismissedThisLaunch.insert(id)
        sessionCards.removeAll { $0.id == id }
        if sessionSheet?.id == id { sessionSheet = nil }
        persist()
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(states) {
            defaults.set(data, forKey: Self.statesKey)
        }
    }
}

/// Ruta interna que pidió el botón de un aviso. `MainTabView` atiende las pestañas y `RootView`
/// las hojas ("settings" y "whats-new").
@Observable
final class RemoteRoutes {
    static let shared = RemoteRoutes()
    var pending: String?
    private init() {}
}
