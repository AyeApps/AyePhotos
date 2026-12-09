import SwiftUI
import TipKit

/// Lista de fotos que se quedan.
struct KeptView: View {
    @Environment(DecisionStore.self) private var decisions
    @State private var viewerTarget: PhotoViewerItem?

    private let optionsTip = KeptOptionsTip()

    private var ids: [String] {
        decisions.ids(.kept)
    }

    var body: some View {
        NavigationStack {
            Group {
                if ids.isEmpty {
                    ContentUnavailableView {
                        Label("Todavía no hay fotos aquí", systemImage: "heart")
                    } description: {
                        Text("Aquí aparecen las fotos deslizadas a la derecha en Revisar.")
                    } actions: {
                        Button("Ir a Revisar") {
                            RemoteRoutes.shared.pending = "review"
                        }
                        .buttonStyle(.photosPrimary)
                        .padding(.horizontal, Spacing.xxl)
                    }
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: Spacing.md) {
                            Text(ids.count == 1 ? "1 foto se queda" : "\(ids.count) fotos se quedan")
                                .font(.subheadline)
                                .foregroundStyle(.inkMuted)
                                .padding(.horizontal, Spacing.xl)

                            TipView(optionsTip)
                                .padding(.horizontal, Spacing.xl)

                            PhotoGrid(ids: ids, decision: .kept) { id in
                                optionsTip.invalidate(reason: .actionPerformed)
                                viewerTarget = PhotoViewerItem(id: id)
                            }
                        }
                        .padding(.vertical, Spacing.sm)
                    }
                }
            }
            .navigationTitle("Se quedan")
            .fullScreenCover(item: $viewerTarget) { target in
                PhotoViewer(decision: .kept, initialID: target.id)
            }
        }
    }
}

#Preview("Con fotos") {
    KeptView()
        .appEnvironment(.preview())
}

#Preview("Vacío") {
    KeptView()
        .appEnvironment(.preview(pending: 0, kept: 0, flagged: 0))
}

#Preview("Accesibilidad") {
    KeptView()
        .appEnvironment(.preview())
        .dynamicTypeSize(.accessibility3)
}
