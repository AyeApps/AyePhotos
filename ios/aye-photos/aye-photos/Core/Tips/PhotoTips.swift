import SwiftUI
import TipKit

/// Consejos en contexto (TipKit). Textos aprobados por el usuario (2026-12-09).
/// Hay uno por pantalla; cada pantalla coloca el suyo y lo invalida cuando la acción ya se usó.
/// Un consejo cerrado no vuelve a salir.
enum PhotoTips {
    private static let resetKey = "PhotoTips.resetOnNextLaunch"

    /// Llamar una sola vez al arrancar la app (`AyePhotosApp`).
    static func configure() {
        if UserDefaults.standard.bool(forKey: resetKey) {
            try? Tips.resetDatastore()
            UserDefaults.standard.set(false, forKey: resetKey)
        }
        try? Tips.configure([
            .displayFrequency(.immediate),
            .datastoreLocation(.applicationDefault),
        ])
    }

    /// "Volver a ver los consejos" (Ajustes). TipKit solo se puede reiniciar antes de configurarse,
    /// así que se aplica la próxima vez que se abre la app.
    static func requestResetOnNextLaunch() {
        UserDefaults.standard.set(true, forKey: resetKey)
    }
}

/// Revisar, globo sobre "Deshacer".
struct UndoTip: Tip {
    /// Revisar lo prende cuando ya hubo al menos un deslizamiento y hay algo que deshacer.
    @Parameter static var canUndoSwipe: Bool = false

    var title: Text { Text("Deshacer") }
    var message: Text? { Text("El último deslizamiento se puede revertir aquí.") }
    var image: Image? { Image(systemName: "arrow.uturn.backward") }
    var rules: [Rule] {
        #Rule(Self.$canUndoSwipe) { $0 == true }
    }
}

/// Se quedan, en línea, cuando hay fotos.
struct KeptOptionsTip: Tip {
    var title: Text { Text("Más opciones") }
    var message: Text? { Text("Al mantener presionada una foto, se puede mover sin abrirla.") }
    var image: Image? { Image(systemName: "hand.tap") }
}

/// Por borrar, en línea, cuando hay fotos.
struct FlaggedLastLookTip: Tip {
    var title: Text { Text("Última revisión") }
    var message: Text? { Text("Al tocar una foto se ve en grande, antes de borrarla.") }
    var image: Image? { Image(systemName: "eye") }
}
