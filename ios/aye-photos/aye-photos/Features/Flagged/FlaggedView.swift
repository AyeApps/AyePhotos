import SwiftUI
import TipKit

/// Lista de fotos por borrar con tarjeta de borrado masivo y cuadrícula.
struct FlaggedView: View {
    @Environment(DecisionStore.self) private var decisions
    @Environment(AppModel.self) private var appModel
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    @State private var viewerTarget: PhotoViewerItem?
    @State private var totalBytes: Int64?
    @State private var isCalculatingBytes = false
    @State private var showDeleteConfirmation = false
    @State private var isDeleting = false
    @State private var celebrationData: DeletionCelebration?
    @State private var deletionErrorMessage: String?
    @State private var showErrorAlert = false

    private let lastLookTip = FlaggedLastLookTip()

    private var ids: [String] {
        decisions.ids(.flagged)
    }

    var body: some View {
        NavigationStack {
            Group {
                if ids.isEmpty {
                    ContentUnavailableView {
                        Label("Nada por borrar", systemImage: "trash")
                    } description: {
                        Text("Aquí aparecen las fotos deslizadas a la izquierda en Revisar. Nada se borra sin confirmación.")
                    } actions: {
                        Button("Ir a Revisar") {
                            RemoteRoutes.shared.pending = "review"
                        }
                        .buttonStyle(.photosPrimary)
                        .padding(.horizontal, Spacing.xxl)
                    }
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: Spacing.lg) {
                            deleteCard(for: ids)
                                .padding(.horizontal, Spacing.xl)

                            TipView(lastLookTip)
                                .padding(.horizontal, Spacing.xl)

                            PhotoGrid(ids: ids, decision: .flagged) { id in
                                lastLookTip.invalidate(reason: .actionPerformed)
                                viewerTarget = PhotoViewerItem(id: id)
                            }
                        }
                        .padding(.vertical, Spacing.sm)
                    }
                }
            }
            .navigationTitle("Por borrar")
            .task(id: ids) {
                guard !ids.isEmpty else {
                    totalBytes = 0
                    isCalculatingBytes = false
                    return
                }
                isCalculatingBytes = true
                let bytes = await AssetBytes.total(of: ids)
                totalBytes = bytes
                isCalculatingBytes = false
            }
            .fullScreenCover(item: $viewerTarget) { target in
                PhotoViewer(decision: .flagged, initialID: target.id)
            }
            .confirmationDialog(
                confirmationTitle(count: ids.count),
                isPresented: $showDeleteConfirmation,
                titleVisibility: .visible
            ) {
                Button(deleteButtonTitle(count: ids.count), role: .destructive) {
                    deleteFlaggedPhotos()
                }
                Button("Cancelar", role: .cancel) { }
            } message: {
                if let bytes = totalBytes {
                    Text("Se liberan aproximadamente \(Bytes.format(bytes)). Después, iOS pedirá confirmación.")
                } else {
                    Text("Se liberará espacio. Después, iOS pedirá confirmación.")
                }
            }
            .alert("No se pudieron borrar", isPresented: $showErrorAlert) {
                Button("Aceptar", role: .cancel) { }
            } message: {
                if let deletionErrorMessage {
                    Text(deletionErrorMessage)
                }
            }
            .sheet(item: $celebrationData) { data in
                CelebrationSheet(count: data.count, bytes: data.bytes)
                    .presentationDetents([.medium])
            }
        }
    }

    @ViewBuilder
    private func deleteCard(for ids: [String]) -> some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            let count = ids.count
            let countText = count == 1 ? "1 foto" : "\(count) fotos"

            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    Text(countText)
                        .font(.title2.weight(.heavy))
                        .foregroundStyle(.inkPrimary)

                    if isCalculatingBytes {
                        Text("Calculando…")
                            .font(.subheadline)
                            .foregroundStyle(.inkMuted)
                    } else if let totalBytes {
                        Text(Bytes.format(totalBytes))
                            .font(.title3.weight(.heavy))
                            .monospacedDigit()
                            .foregroundStyle(.inkSecondary)
                    }
                }
            } else {
                HStack(alignment: .firstTextBaseline, spacing: Spacing.sm) {
                    Text(countText)
                        .font(.title2.weight(.heavy))
                        .foregroundStyle(.inkPrimary)

                    if isCalculatingBytes {
                        Text("· Calculando…")
                            .font(.subheadline)
                            .foregroundStyle(.inkMuted)
                    } else if let totalBytes {
                        Text("· \(Bytes.format(totalBytes))")
                            .font(.title3.weight(.heavy))
                            .monospacedDigit()
                            .foregroundStyle(.inkSecondary)
                    }
                }
            }

            Button {
                showDeleteConfirmation = true
            } label: {
                if isDeleting {
                    ProgressView()
                        .tint(.dangerText)
                } else {
                    Label("Borrar todas", systemImage: "trash")
                }
            }
            .buttonStyle(.photosDestructive)
            .disabled(isDeleting)

            Text("Las fotos pasan a Eliminado recientemente, en Fotos, y se pueden recuperar durante 30 días.")
                .font(.footnote)
                .foregroundStyle(.inkMuted)
        }
        .softCard()
    }

    private func confirmationTitle(count: Int) -> String {
        count == 1 ? "¿Borrar 1 foto?" : "¿Borrar \(count) fotos?"
    }

    private func deleteButtonTitle(count: Int) -> String {
        count == 1 ? "Borrar 1 foto" : "Borrar \(count) fotos"
    }

    private func deleteFlaggedPhotos() {
        guard !isDeleting else { return }
        isDeleting = true
        Task {
            do {
                let outcome = try await appModel.deleteFlagged()
                isDeleting = false
                switch outcome {
                case .deleted(let count, let bytes):
                    if count > 0 {
                        celebrationData = DeletionCelebration(count: count, bytes: bytes)
                    }
                case .cancelled:
                    break
                }
            } catch {
                isDeleting = false
                deletionErrorMessage = error.localizedDescription
                showErrorAlert = true
            }
        }
    }
}

#Preview("Con fotos") {
    FlaggedView()
        .appEnvironment(.preview())
}

#Preview("Vacío") {
    FlaggedView()
        .appEnvironment(.preview(pending: 0, kept: 0, flagged: 0))
}

#Preview("Accesibilidad") {
    FlaggedView()
        .appEnvironment(.preview())
        .dynamicTypeSize(.accessibility3)
}
