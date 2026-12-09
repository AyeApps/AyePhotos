import SwiftUI

/// Fila de "Acerca de" con el estado de actualización. Sin servidor configurado no aparece.
struct UpdateStatusRow: View {
    var updates: UpdateAvailability = .shared
    var isActive: Bool = AppConfigService.shared.isActive

    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        if isActive {
            switch updates.status {
            case .available, .recommended, .blockRequired:
                newVersion
            case .upToDate:
                status(updates.lastCheckedAt == nil ? "No se pudo revisar" : "La app está al día")
            }
        }
    }

    private var newVersion: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("Hay una versión nueva")
                .foregroundStyle(.inkPrimary)
            if let url = updates.updateURL {
                Button("Actualizar") {
                    openURL(url)
                }
                .buttonStyle(.photosSecondary)
                .accessibilityHint("Abre la App Store")
            }
        }
        .padding(.vertical, Spacing.xs)
    }

    /// Igual que las demás filas: lado a lado y, con letra grande, uno debajo del otro.
    private func status(_ value: String) -> some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.xs))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: Spacing.md))
        return layout {
            Text("Actualizaciones")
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

/// Datos inventados para los previews, sin tocar las preferencias reales de la app.
private func previewUpdates(latest: String?) -> UpdateAvailability {
    let updates = UpdateAvailability(defaults: UserDefaults(suiteName: "preview.updates") ?? .standard)
    updates.apply(
        config: RemoteConfig(
            appId: AppConfig.remoteAppId,
            latestVersion: latest,
            storeUrl: "https://apps.apple.com/mx/app/id0000000000"),
        checkedAt: .now)
    return updates
}

#Preview("Estado de actualización") {
    List {
        UpdateStatusRow(updates: previewUpdates(latest: nil), isActive: true)
        UpdateStatusRow(updates: previewUpdates(latest: "99.0"), isActive: true)
        UpdateStatusRow(updates: UpdateAvailability(), isActive: true)
    }
    .appEnvironment(.preview())
}

#Preview("Estado de actualización - Letra grande") {
    List {
        UpdateStatusRow(updates: previewUpdates(latest: nil), isActive: true)
        UpdateStatusRow(updates: previewUpdates(latest: "99.0"), isActive: true)
    }
    .appEnvironment(.preview())
    .dynamicTypeSize(.accessibility3)
}
