import SwiftUI
import UIKit

/// Hoja que RootView puede presentar (nunca dos a la vez).
private enum RootSheet: Identifiable {
    case message(PlannedMessage)
    case update(AppVersion)
    case whatsNew(entries: [WhatsNewEntry], closeTitle: String)
    case settings

    var id: String {
        switch self {
        case .message(let message): "message-\(message.id)"
        case .update(let version): "update-\(version.description)"
        case .whatsNew: "whats-new"
        case .settings: "settings"
        }
    }
}

/// Orden de arranque: splash (cada vez que se abre la app) → tutorial (solo la primera vez,
/// termina pidiendo el permiso) → pantalla de permiso si no hay acceso → pestañas.
/// Ya en las pestañas puede salir una hoja: un aviso, una versión nueva o las Novedades.
/// Una actualización obligatoria reemplaza toda la app.
struct RootView: View {
    @Environment(PhotoLibrary.self) private var library
    @Environment(DecisionStore.self) private var decisions
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.openURL) private var openURL
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false
    @AppStorage(AppTheme.storageKey) private var themeRaw = AppTheme.system.rawValue
    @State private var showsSplash = true
    @State private var activeSheet: RootSheet?
    /// Avisos que ya salieron como hoja en esta apertura.
    @State private var presentedMessageIDs: Set<String> = []
    @State private var didPresentUpdateNotice = false

    /// El servicio se crea antes de leer el estado, para que la copia guardada cuente desde el primer cuadro.
    private var updates: UpdateAvailability {
        _ = AppConfigService.shared
        return .shared
    }

    /// Las pestañas están a la vista: sin splash, tutorial ni pantalla de permiso.
    private var isInsideApp: Bool {
        !showsSplash && !updates.isBlocking && hasSeenOnboarding && library.canRead && library.isLoaded
    }

    var body: some View {
        ZStack {
            Group {
                if updates.isBlocking, let url = updates.updateURL {
                    UpdateRequiredView(title: updates.blockingTitle, message: updates.blockingBody) {
                        openURL(url)
                    }
                } else if !hasSeenOnboarding {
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
        .task { await AppConfigService.shared.refresh() }
        .onChange(of: isInsideApp) { evaluateSheet() }
        .onChange(of: AppConfigService.shared.revision) { evaluateSheet() }
        .onChange(of: RemoteRoutes.shared.pending) { evaluateSheet() }
        .onChange(of: updates.isBlocking) { _, isBlocking in
            if isBlocking { activeSheet = nil }
        }
        // La siguiente hoja se decide cuando la anterior ya terminó de cerrarse.
        .sheet(item: $activeSheet, onDismiss: { evaluateSheet() }) { sheet in
            sheetContent(sheet)
        }
        .onChange(of: scenePhase) { _, phase in
            // Al volver de Ajustes el permiso pudo cambiar. Al salir, se guarda lo pendiente.
            if phase == .active {
                library.refreshAccess()
                evaluateSheet()
            } else {
                decisions.flush()
            }
        }
    }

    // MARK: - Hojas

    /// Único lugar que decide qué hoja sale. Solo con las pestañas a la vista y sin otra hoja abierta.
    /// Prioridad: aviso crítico, versión nueva, Novedades, aviso normal.
    private func evaluateSheet() {
        guard isInsideApp, activeSheet == nil, !isPresentingAnything else { return }

        // Lo que se pidió con el botón de un aviso va primero. Las pestañas las atiende MainTabView.
        switch RemoteRoutes.shared.pending {
        case "settings":
            RemoteRoutes.shared.pending = nil
            activeSheet = .settings
            return
        case "whats-new":
            RemoteRoutes.shared.pending = nil
            let entries = WhatsNewStore.shared.entries
            if !entries.isEmpty {
                activeSheet = .whatsNew(entries: entries, closeTitle: "Listo")
                return
            }
        default:
            break
        }

        let message = MessageStore.shared.sessionSheet
        if let message, message.type == .critical, !presentedMessageIDs.contains(message.id) {
            present(message)
        } else if !didPresentUpdateNotice, let version = updates.versionToAnnounce() {
            didPresentUpdateNotice = true
            updates.markAnnounced(version)
            activeSheet = .update(version)
        } else if let entry = WhatsNewStore.shared.entryToShowOnLaunch() {
            // Se marca como vista al presentarla: cerrarla arrastrando no la repite.
            WhatsNewStore.shared.markSeen()
            activeSheet = .whatsNew(entries: [entry], closeTitle: "Entendido")
        } else if let message, presentedMessageIDs.isEmpty {
            // Un aviso normal por apertura.
            present(message)
        }
    }

    private func present(_ message: PlannedMessage) {
        presentedMessageIDs.insert(message.id)
        MessageStore.shared.markShown(message.id)
        activeSheet = .message(message)
    }

    /// Hay una hoja, visor o diálogo abierto por alguna pantalla (por ejemplo, Ajustes).
    private var isPresentingAnything: Bool {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .contains { $0.rootViewController?.presentedViewController != nil }
    }

    @ViewBuilder
    private func sheetContent(_ sheet: RootSheet) -> some View {
        switch sheet {
        case .message(let message):
            RemoteMessageSheet(
                message: message,
                onAction: { RemoteActions.perform(message, openURL: openURL) },
                onClose: {
                    if message.dismissible { MessageStore.shared.markDismissed(message.id) }
                    activeSheet = nil
                })
        case .update(let version):
            UpdateNoticeSheet(
                version: version.description,
                onUpdate: updates.updateURL.map { url in
                    {
                        openURL(url)
                        activeSheet = nil
                    }
                },
                onLater: { activeSheet = nil })
        case .whatsNew(let entries, let closeTitle):
            WhatsNewView(entries: entries, closeTitle: closeTitle) {
                activeSheet = nil
            }
        case .settings:
            SettingsView()
        }
    }
}
