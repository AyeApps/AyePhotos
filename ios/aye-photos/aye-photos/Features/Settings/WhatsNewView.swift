import SwiftUI

/// Hoja de Novedades. Con una sola entrada es el aviso al actualizar; con varias, el historial.
struct WhatsNewView: View {
    let entries: [WhatsNewEntry]
    var closeTitle = "Entendido"
    let onClose: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .body) private var iconSize: CGFloat = 40

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.section) {
                ForEach(Array(entries.enumerated()), id: \.element.id) { index, entry in
                    if index > 0 { Divider() }
                    entryView(entry, isLatest: index == 0)
                }

                Button(closeTitle, action: onClose)
                    .buttonStyle(.photosPrimary)
                    .padding(.top, Spacing.sm)
            }
            .padding(.horizontal, Spacing.xl)
            .padding(.vertical, Spacing.xxl)
        }
        .background(.canvasBackground)
        .presentationDragIndicator(.visible)
    }

    private func entryView(_ entry: WhatsNewEntry, isLatest: Bool) -> some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                if isLatest {
                    Image(systemName: "sparkles")
                        .font(.largeTitle)
                        .foregroundStyle(.tint)
                        .accessibilityHidden(true)
                }
                Text(entry.title)
                    .font(isLatest ? .title2.weight(.heavy) : .title3.weight(.heavy))
                    .foregroundStyle(.accentTextDeep)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                if let date = entry.displayDate {
                    Text(date)
                        .font(.subheadline)
                        .foregroundStyle(.inkMuted)
                }
            }

            ForEach(entry.items) { item in
                itemRow(item)
            }
        }
    }

    private func itemRow(_ item: WhatsNewItem) -> some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.sm))
            : AnyLayout(HStackLayout(alignment: .top, spacing: Spacing.md))
        return layout {
            Image(systemName: item.icon)
                .font(.title3)
                .foregroundStyle(.tint)
                .frame(width: iconSize, height: iconSize)
                .background(.accentSoft, in: .rect(cornerRadius: Radius.control))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(item.title)
                    .font(.headline)
                    .foregroundStyle(.inkPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                Text(item.body)
                    .font(.subheadline)
                    .foregroundStyle(.inkPrimary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

#Preview("Novedades") {
    WhatsNewView(entries: WhatsNewStore.shared.entries, onClose: {})
        .appEnvironment(.preview())
}

#Preview("Novedades - Letra grande") {
    WhatsNewView(entries: WhatsNewStore.shared.entries, onClose: {})
        .appEnvironment(.preview())
        .dynamicTypeSize(.accessibility3)
}
