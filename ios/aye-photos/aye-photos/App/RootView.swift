import SwiftUI

/// Orden de arranque: splash (cada vez que se abre la app) → tutorial (solo la primera vez,
/// termina pidiendo el permiso) → pantalla de permiso si no hay acceso → pestañas.
struct RootView: View {
    @Environment(PhotoLibrary.self) private var library
    @Environment(DecisionStore.self) private var decisions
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
                    if library.isLoaded {
                        MainTabView()
                    } else {
                        ProgressView()
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .background(.canvasBackground)
                    }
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
            // Al volver de Ajustes el permiso pudo cambiar. Al salir, se guarda lo pendiente.
            if phase == .active {
                library.refreshAccess()
            } else {
                decisions.flush()
            }
        }
    }
}
