import UIKit

/// Decide cuándo pedir la valoración de App Store: una sola vez en la vida de la instalación,
/// cuando un deslizamiento en Revisar deja el total en 15 o más.
enum ReviewPrompt {
    static let key = "review.requested"
    static let minimumSwipes = 15

    static func shouldRequest(swipeCount: Int, defaults: UserDefaults = .standard) -> Bool {
        !defaults.bool(forKey: key) && swipeCount >= minimumSwipes
    }

    static func markRequested(defaults: UserDefaults = .standard) {
        defaults.set(true, forKey: key)
    }

    /// Hay una hoja, visor o diálogo abierto. Los globos de consejos (popover) no cuentan.
    static var isSheetOpen: Bool {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .contains { window in
                guard let presented = window.rootViewController?.presentedViewController else { return false }
                return presented.modalPresentationStyle != .popover
            }
    }
}
