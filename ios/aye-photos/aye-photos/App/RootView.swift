import SwiftUI

/// Orden de arranque: splash (cada vez que se abre la app) → tutorial (solo la primera vez,
/// termina pidiendo el permiso) → pantalla de permiso si no hay acceso → pestañas.
/// Ya en las pestañas, después de actualizar sale una vez la hoja de Novedades.
struct RootView: View {
    @Environment(PhotoLibrary.self) private var library
    @Environment(DecisionStore.self) private var decisions
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false
    @AppStorage(AppTheme.storageKey) private var themeRaw = AppTheme.system.rawValue
    @State private var showsSplash = true
    @State private var whatsNewEntry: WhatsNewEntry?

    /// Las pestañas están a la vista: sin splash, tutorial ni pantalla de permiso.
    private var isInsideApp: Bool {
        !showsSplash && hasSeenOnboarding && library.canRead && library.isLoaded
    }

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
                    withAnimation(.smooth(duration: 0.2)) { showsSplash = false }
                }
                .transition(.opacity)
                .zIndex(1)
            }
        }
        .onAppear {
            AppInfo.recordLaunch()
            WhatsNewStore.shared.prepareAtLaunch(hasSeenOnboarding: hasSeenOnboarding)
            AppTheme.apply(AppTheme(storedValue: themeRaw), animated: false)
        }
        .onChange(of: themeRaw) { _, raw in
            AppTheme.apply(AppTheme(storedValue: raw), animated: true)
        }
        .onChange(of: isInsideApp) { _, isInside in
            guard isInside, let entry = WhatsNewStore.shared.entryToShowOnLaunch() else { return }
            // Se marca como vista al presentarla: cerrarla arrastrando no la repite.
            WhatsNewStore.shared.markSeen()
            whatsNewEntry = entry
        }
        .sheet(item: $whatsNewEntry) { entry in
            WhatsNewView(entries: [entry]) {
                whatsNewEntry = nil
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
