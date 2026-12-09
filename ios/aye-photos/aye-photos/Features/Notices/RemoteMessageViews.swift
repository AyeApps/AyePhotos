import SwiftUI

/// Lo que hace el botón de un aviso. Solo abre lo que pasa el filtro de `ContentSafety`.
enum RemoteActions {
    /// El texto del botón, o nulo si no hay botón que mostrar (por ejemplo, tienda sin enlace).
    static func buttonLabel(for message: PlannedMessage) -> String? {
        guard let label = message.ctaLabel, let kind = message.ctaKind else { return nil }
        if kind == .store, UpdateAvailability.shared.updateURL == nil { return nil }
        return label
    }

    static func perform(_ message: PlannedMessage, openURL: OpenURLAction) {
        guard let kind = message.ctaKind else { return }
        switch kind {
        case .url:
            if let value = message.ctaValue, ContentSafety.isAllowedURL(value), let url = URL(string: value) {
                openURL(url)
            }
        case .store:
            if let url = UpdateAvailability.shared.updateURL {
                openURL(url)
            }
        case .route:
            if let value = message.ctaValue, ContentSafety.isAllowedRoute(value) {
                RemoteRoutes.shared.pending = value
            }
        default:
            break
        }
    }
}

// MARK: - Tarjeta en Revisar

/// El lugar del aviso en Revisar: una sola tarjeta a la vez. Sin avisos no ocupa espacio.
struct RemoteCardSlot: View {
    @Environment(\.openURL) private var openURL
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        if let message = MessageStore.shared.sessionCards.first {
            RemoteMessageCard(
                message: message,
                onAction: { RemoteActions.perform(message, openURL: openURL) },
                onDismiss: {
                    withAnimation(reduceMotion ? nil : .smooth) {
                        MessageStore.shared.markDismissed(message.id)
                    }
                }
            )
            .padding(.horizontal, Spacing.xl)
            .padding(.top, Spacing.xs)
            .id(message.id)
            .onAppear {
                MessageStore.shared.markShown(message.id)
            }
        }
    }
}

/// Tarjeta compacta: la foto es lo principal.
struct RemoteMessageCard: View {
    let message: PlannedMessage
    let onAction: () -> Void
    let onDismiss: () -> Void

    @ScaledMetric(relativeTo: .footnote) private var closeSize: CGFloat = 44

    var body: some View {
        HStack(alignment: .top, spacing: Spacing.sm) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(message.title)
                    .font(.subheadline.weight(.heavy))
                    .foregroundStyle(.accentTextDeep)
                    .lineLimit(2)
                    .accessibilityAddTraits(.isHeader)

                if !message.body.isEmpty {
                    Text(message.body)
                        .font(.footnote)
                        .foregroundStyle(.inkPrimary)
                        .lineLimit(3)
                }

                if let label = RemoteActions.buttonLabel(for: message) {
                    Button(action: onAction) {
                        Text(label)
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(.tint)
                            .frame(minHeight: 32, alignment: .leading)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, Spacing.md)

            if message.dismissible {
                Button(action: onDismiss) {
                    Image(systemName: "xmark")
                        .font(.footnote.weight(.bold))
                        .foregroundStyle(.inkMuted)
                        .frame(width: closeSize, height: closeSize)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Cerrar aviso")
            }
        }
        .padding(.leading, Spacing.lg)
        .padding(.trailing, message.dismissible ? Spacing.xs : Spacing.lg)
        .background(.accentSoft, in: .rect(cornerRadius: Radius.card))
        .accessibilityElement(children: .contain)
    }
}

// MARK: - Hoja de aviso

/// Un aviso que no se puede cerrar no tiene "Cerrar" ni se desliza; si además no trae botón,
/// lleva "Entendido" para que nadie quede atrapado.
struct RemoteMessageSheet: View {
    let message: PlannedMessage
    let onAction: () -> Void
    let onClose: () -> Void

    private var isLocked: Bool { !message.dismissible }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    Text(message.title)
                        .font(.title2.weight(.heavy))
                        .foregroundStyle(.inkPrimary)
                        .accessibilityAddTraits(.isHeader)

                    if !message.body.isEmpty {
                        Text(message.body)
                            .font(.body)
                            .foregroundStyle(.inkPrimary)
                    }

                    if let label = RemoteActions.buttonLabel(for: message) {
                        Button(label) {
                            onAction()
                            onClose()
                        }
                        .buttonStyle(.photosPrimary)
                    } else if isLocked {
                        Button("Entendido", action: onClose)
                            .buttonStyle(.photosPrimary)
                    }
                }
                .padding(Spacing.xl)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .background(.canvasBackground)
            .toolbar {
                if !isLocked {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Cerrar", action: onClose)
                    }
                }
            }
        }
        .presentationDetents([.medium, .large])
        .interactiveDismissDisabled(isLocked)
    }
}

// MARK: - Previews

private let previewMessage = PlannedMessage(
    id: "preview", type: .info,
    title: "Revisar un poco cada día",
    body: "Unos minutos bastan para mantener la fototeca en orden.",
    ctaLabel: "Ver estadísticas", ctaKind: .route, ctaValue: "stats",
    dismissible: true, priority: 0)

#Preview("Tarjeta") {
    RemoteMessageCard(message: previewMessage, onAction: {}, onDismiss: {})
        .padding(Spacing.xl)
        .appEnvironment(.preview())
}

#Preview("Tarjeta - Letra grande") {
    RemoteMessageCard(message: previewMessage, onAction: {}, onDismiss: {})
        .padding(Spacing.xl)
        .appEnvironment(.preview())
        .dynamicTypeSize(.accessibility3)
}

#Preview("Hoja de aviso") {
    RemoteMessageSheet(message: previewMessage, onAction: {}, onClose: {})
        .appEnvironment(.preview())
}

#Preview("Hoja de aviso - Letra grande") {
    RemoteMessageSheet(message: previewMessage, onAction: {}, onClose: {})
        .appEnvironment(.preview())
        .dynamicTypeSize(.accessibility3)
}
