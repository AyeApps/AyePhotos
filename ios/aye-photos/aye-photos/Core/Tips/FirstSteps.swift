import Foundation

/// "Primeros pasos" de Estadísticas. Cada paso se marca solo con los contadores de `DecisionStore`.
/// Textos aprobados por el usuario (2026-12-09).
enum FirstSteps {
    struct Step: Identifiable, Hashable {
        let id: String
        let title: String
        let isDone: Bool
        /// Ruta de `RemoteRoutes` a la que lleva al tocarlo.
        let route: String
    }

    /// Llave de "la tarjeta se cerró".
    static let dismissedKey = "FirstSteps.dismissed"

    static func steps(for stats: LifetimeStats) -> [Step] {
        [
            Step(id: "review", title: "Revisar 10 fotos", isDone: stats.swipeCount >= 10, route: "review"),
            Step(id: "flag", title: "Marcar una foto para borrar", isDone: stats.flaggedSwipes >= 1, route: "review"),
            Step(id: "cleanup", title: "Hacer la primera limpieza", isDone: stats.cleanupCount >= 1, route: "flagged"),
        ]
    }
}
