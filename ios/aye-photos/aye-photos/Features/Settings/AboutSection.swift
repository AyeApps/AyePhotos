import SwiftUI

/// Última sección de Ajustes: versión, compilación, fechas, Novedades y el sitio de AyeApps.
struct AboutSection: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var showsWhatsNew = false

    private let whatsNew = WhatsNewStore.shared

    var body: some View {
        Section {
            row("Versión", value: AppInfo.version)
            row("Compilación", value: AppInfo.build)
            row("Instalada el", value: AppInfo.installDate().map(AppInfo.format(date:)) ?? "No disponible")
            row("Última actualización", value: AppInfo.lastUpdateDate().map(AppInfo.format(date:)) ?? "No disponible")
            UpdateStatusRow()

            if !whatsNew.entries.isEmpty {
                Button {
                    showsWhatsNew = true
                } label: {
                    HStack {
                        Text("Novedades de esta versión")
                            .foregroundStyle(.inkPrimary)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(.inkMuted)
                            .accessibilityHidden(true)
                    }
                }
                .accessibilityHint("Abre las novedades de la app")
            }

            if let url = URL(string: "https://ayeapps.com") {
                Link(destination: url) {
                    row("AyeApps", value: "ayeapps.com")
                }
                .accessibilityHint("Abre la página en el navegador")
            }
        } header: {
            // La hoja va en el encabezado, una sola vista estable. Sobre el Section se aplicaría
            // a cada fila y se abriría y cerraría al instante.
            Text("Acerca de")
                .sheet(isPresented: $showsWhatsNew) {
                    WhatsNewView(entries: whatsNew.entries, closeTitle: "Listo") {
                        showsWhatsNew = false
                    }
                }
        } footer: {
            Text("© 2026 AyeApps. Todos los derechos reservados.")
        }
    }

    /// Título y valor lado a lado; con letra grande, uno debajo del otro.
    private func row(_ title: String, value: String) -> some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.xs))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: Spacing.md))
        return layout {
            Text(title)
                .foregroundStyle(.inkPrimary)
            if !dynamicTypeSize.isAccessibilitySize {
                Spacer(minLength: Spacing.sm)
            }
            Text(value)
                .font(.subheadline)
                .foregroundStyle(.inkMuted)
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview("Acerca de") {
    List { AboutSection() }
        .appEnvironment(.preview())
}

#Preview("Acerca de - Letra grande") {
    List { AboutSection() }
        .appEnvironment(.preview())
        .dynamicTypeSize(.accessibility3)
}
