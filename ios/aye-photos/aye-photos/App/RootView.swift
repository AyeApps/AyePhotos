import SwiftUI

/// Sin permiso se pide acceso; con permiso, las pestañas.
struct RootView: View {
    @Environment(PhotoLibrary.self) private var library
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        Group {
            if library.canRead {
                MainTabView()
            } else {
                AccessView()
            }
        }
        .onChange(of: scenePhase) { _, phase in
            // Al volver de Ajustes el permiso pudo cambiar.
            if phase == .active { library.reload() }
        }
    }
}
