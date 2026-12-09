import SwiftUI

/// Hoja de versión nueva. Sin enlace para actualizar no hay botón "Actualizar".
struct UpdateNoticeSheet: View {
    let version: String
    let onUpdate: (() -> Void)?
    let onLater: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                Text("Hay una versión nueva")
                    .font(.title2.weight(.heavy))
                    .foregroundStyle(.inkPrimary)
                    .accessibilityAddTraits(.isHeader)

                Text("Versión \(version)")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.accentTextDeep)

                Text("Incluye las mejoras más recientes.")
                    .font(.body)
                    .foregroundStyle(.inkPrimary)

                if let onUpdate {
                    Button("Actualizar", action: onUpdate)
                        .buttonStyle(.photosPrimary)
                }

                Button("Ahora no", action: onLater)
                    .buttonStyle(.photosSecondary)
            }
            .padding(.horizontal, Spacing.xl)
            .padding(.vertical, Spacing.xxl)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(.canvasBackground)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }
}

/// Actualización obligatoria: reemplaza toda la app.
struct UpdateRequiredView: View {
    let title: String?
    let message: String?
    let onUpdate: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: Spacing.lg) {
                Image(systemName: "arrow.down.circle")
                    .font(.largeTitle)
                    .foregroundStyle(.tint)
                    .accessibilityHidden(true)

                Text(title ?? "Actualización necesaria")
                    .font(.title2.weight(.heavy))
                    .foregroundStyle(.inkPrimary)
                    .accessibilityAddTraits(.isHeader)

                Text(message ?? "Es necesario actualizar la app para seguir usándola.")
                    .font(.body)
                    .foregroundStyle(.inkMuted)

                Button("Actualizar", action: onUpdate)
                    .buttonStyle(.photosPrimary)
                    .padding(.top, Spacing.sm)
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, Spacing.xxl)
            .padding(.vertical, Spacing.xxl)
            .frame(maxWidth: .infinity)
        }
        .defaultScrollAnchor(.center)
        .background(.canvasBackground)
    }
}

#Preview("Versión nueva") {
    UpdateNoticeSheet(version: "1.1", onUpdate: {}, onLater: {})
        .appEnvironment(.preview())
}

#Preview("Versión nueva - Letra grande") {
    UpdateNoticeSheet(version: "1.1", onUpdate: {}, onLater: {})
        .appEnvironment(.preview())
        .dynamicTypeSize(.accessibility3)
}

#Preview("Actualización obligatoria") {
    UpdateRequiredView(title: nil, message: nil, onUpdate: {})
        .appEnvironment(.preview())
}

#Preview("Actualización obligatoria - Letra grande") {
    UpdateRequiredView(title: nil, message: nil, onUpdate: {})
        .appEnvironment(.preview())
        .dynamicTypeSize(.accessibility3)
}
