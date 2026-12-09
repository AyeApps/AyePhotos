import SwiftUI
import UIKit

/// Hoja de Ajustes: Apariencia, Ayuda y Acerca de. Bloque P8 (docs/agy/2026-12-09/P8-ajustes.md).
struct SettingsView: View {
    @Environment(PhotoLibrary.self) private var library
    @Environment(DecisionStore.self) private var decisions
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    @AppStorage(AppTheme.storageKey) private var themeRaw = AppTheme.system.rawValue
    @State private var showsNoMailAlert = false
    @State private var showsTipsResetAlert = false

    var body: some View {
        NavigationStack {
            List {
                appearanceSection
                helpSection
                AboutSection()
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Ajustes")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Listo") {
                        dismiss()
                    }
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.tint)
                }
            }
            .alert("No se pudo abrir el correo", isPresented: $showsNoMailAlert) {
                Button("Copiar dirección") {
                    UIPasteboard.general.string = SupportMail.address
                }
                Button("Cerrar", role: .cancel) {}
            } message: {
                Text("Dirección de soporte: \(SupportMail.address)")
            }
        }
    }

    // MARK: - Apariencia

    private var appearanceSection: some View {
        Section("Apariencia") {
            if dynamicTypeSize.isAccessibilitySize {
                themePicker
                    .pickerStyle(.menu)
            } else {
                themePicker
                    .pickerStyle(.segmented)
            }
        }
    }

    /// Un valor guardado desconocido se muestra como Sistema.
    private var themeSelection: Binding<AppTheme> {
        Binding {
            AppTheme(storedValue: themeRaw)
        } set: {
            themeRaw = $0.rawValue
        }
    }

    private var themePicker: some View {
        Picker("Tema", selection: themeSelection) {
            ForEach(AppTheme.allCases) { theme in
                Text(theme.title).tag(theme)
            }
        }
        .accessibilityLabel("Tema de la app")
    }

    // MARK: - Ayuda

    private var helpSection: some View {
        Section("Ayuda") {
            Button {
                PhotoTips.requestResetOnNextLaunch()
                showsTipsResetAlert = true
            } label: {
                Text("Volver a ver los consejos")
                    .foregroundStyle(.inkPrimary)
            }
            .alert("Consejos", isPresented: $showsTipsResetAlert) {
                Button("Aceptar", role: .cancel) {}
            } message: {
                Text("Los consejos aparecerán la próxima vez que se abra la app.")
            }

            Button {
                contactSupport()
            } label: {
                Text("Contactar soporte")
                    .foregroundStyle(.inkPrimary)
            }
            .accessibilityHint("Abre un correo con datos de diagnóstico")

            if let url = URL(string: "https://ayeapps.com/es/photos/privacy") {
                Link(destination: url) {
                    HStack {
                        Text("Política de privacidad")
                            .foregroundStyle(.inkPrimary)
                        Spacer()
                        Image(systemName: "arrow.up.right")
                            .font(.footnote)
                            .foregroundStyle(.inkMuted)
                            .accessibilityHidden(true)
                    }
                }
                .accessibilityHint("Abre la página en el navegador")
            }
        }
    }

    private func contactSupport() {
        let diagnostics = SupportMail.Diagnostics(
            themeChosen: AppTheme(storedValue: themeRaw).title,
            themeEffective: colorScheme == .dark ? "Oscuro" : "Claro",
            textSize: String(describing: dynamicTypeSize),
            photoAccess: photoAccessDescription,
            visibleCount: library.allIDs.count,
            keptCount: decisions.count(.kept),
            flaggedCount: decisions.count(.flagged),
            deletedCount: decisions.stats.deletedCount
        )
        guard let url = SupportMail.url(diagnostics) else {
            showsNoMailAlert = true
            return
        }
        openURL(url) { accepted in
            if !accepted { showsNoMailAlert = true }
        }
    }

    private var photoAccessDescription: String {
        switch library.access {
        case .authorized: "completo"
        case .limited: "limitado"
        case .denied: "denegado"
        case .notDetermined: "sin decidir"
        }
    }
}

#Preview("Ajustes - Claro") {
    SettingsView()
        .appEnvironment(.preview())
        .preferredColorScheme(.light)
}

#Preview("Ajustes - Letra grande") {
    SettingsView()
        .appEnvironment(.preview())
        .dynamicTypeSize(.accessibility3)
}
