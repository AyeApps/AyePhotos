import SwiftUI

/// Cuadrícula compartida para las listas Se quedan y Por borrar.
/// 3 columnas flexibles (2 con tamaños de accesibilidad), celdas cuadradas sin radio.
struct PhotoGrid: View {
    let ids: [String]
    let decision: Decision
    let onSelect: (String) -> Void

    @Environment(PhotoLibrary.self) private var library
    @Environment(DecisionStore.self) private var decisions
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var columns: [GridItem] {
        let count = dynamicTypeSize.isAccessibilitySize ? 2 : 3
        return Array(repeating: GridItem(.flexible(), spacing: 2), count: count)
    }

    var body: some View {
        LazyVGrid(columns: columns, spacing: 2) {
            ForEach(ids, id: \.self) { id in
                photoCell(for: id)
            }
        }
    }

    @ViewBuilder
    private func photoCell(for id: String) -> some View {
        Button {
            onSelect(id)
        } label: {
            Color.clear
                .aspectRatio(1, contentMode: .fit)
                .overlay {
                    AssetImage(id: id, mode: .fill)
                }
                .clipped()
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityLabel(for: id))
        .accessibilityAction(named: primaryActionName) {
            withAnimation {
                applyPrimaryAction(id: id)
            }
        }
        .accessibilityAction(named: "Regresar a Revisar") {
            withAnimation {
                decisions.sendBackToReview(id)
            }
        }
        .contextMenu {
            Button {
                withAnimation {
                    applyPrimaryAction(id: id)
                }
            } label: {
                Label(primaryActionName, systemImage: primaryActionSymbol)
            }

            Button {
                withAnimation {
                    decisions.sendBackToReview(id)
                }
            } label: {
                Label("Regresar a Revisar", systemImage: "arrow.uturn.backward")
            }
        }
    }

    private var primaryActionName: String {
        switch decision {
        case .kept: "Mover a Por borrar"
        case .flagged: "Se queda"
        }
    }

    private var primaryActionSymbol: String {
        switch decision {
        case .kept: "xmark"
        case .flagged: "heart"
        }
    }

    private func applyPrimaryAction(id: String) {
        switch decision {
        case .kept:
            decisions.move(id, to: .flagged)
        case .flagged:
            decisions.move(id, to: .kept)
        }
    }

    private func accessibilityLabel(for id: String) -> String {
        if let date = library.creationDate(for: id) {
            let formatted = date.formatted(
                .dateTime
                    .locale(Locale(identifier: "es_MX"))
                    .day()
                    .month(.wide)
                    .year()
            )
            return "Foto del \(formatted)"
        }
        return "Foto"
    }
}

#Preview("Cuadrícula Se quedan") {
    let ids = (0..<8).map { "kept-\($0)" }
    PhotoGrid(ids: ids, decision: .kept) { _ in }
        .appEnvironment(.preview())
}

#Preview("Cuadrícula Accesibilidad") {
    let ids = (0..<8).map { "kept-\($0)" }
    PhotoGrid(ids: ids, decision: .kept) { _ in }
        .appEnvironment(.preview())
        .dynamicTypeSize(.accessibility3)
}

