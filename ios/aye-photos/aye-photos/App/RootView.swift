import SwiftUI

/// Orden de arranque: splash (cada vez que se abre la app) → tutorial (solo la primera vez,
/// termina pidiendo el permiso) → pantalla de permiso si no hay acceso → pestañas.
struct RootView: View {
    @Environment(PhotoLibrary.self) private var library
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false
    @State private var showsSplash = true

    var body: some View {
        ZStack {
            Group {
                if !hasSeenOnboarding {
                    OnboardingView {
                        withAnimation(.smooth) { hasSeenOnboarding = true }
                    }
                } else if library.canRead {
                    MainTabView()
                } else {
                    AccessView()
                }
            }

            if showsSplash {
                SplashView {
                    withAnimation(.smooth(duration: 0.45)) { showsSplash = false }
                }
                .transition(.opacity)
                .zIndex(1)
            }
        }
        .onChange(of: scenePhase) { _, phase in
            // Al volver de Ajustes el permiso pudo cambiar.
            if phase == .active { library.reload() }
        }
    }
}
