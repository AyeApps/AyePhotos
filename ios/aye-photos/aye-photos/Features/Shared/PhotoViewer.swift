import SwiftUI

/// Elemento identificable para presentar el visor a partir de un id.
struct PhotoViewerItem: Identifiable, Sendable {
    let id: String
}

/// Visor compartido a pantalla completa para Se quedan y Por borrar.
/// Deslizar horizontalmente pasa de foto; las acciones abajo avanzan a la siguiente.
struct PhotoViewer: View {
    let decision: Decision
    @State private var currentID: String

    @Environment(DecisionStore.self) private var decisions
    @Environment(PhotoLibrary.self) private var library
    @Environment(AppModel.self) private var appModel
    @Environment(\.dismiss) private var dismiss

    @State private var showDeleteConfirmation = false
    @State private var isDeleting = false
    @State private var singlePhotoBytes: Int64?
    @State private var deletionErrorMessage: String?
    @State private var showErrorAlert = false

    init(decision: Decision, initialID: String) {
        self.decision = decision
        _currentID = State(initialValue: initialID)
    }

    private var liveIDs: [String] {
        decisions.ids(decision)
    }

    /// Solo las páginas cercanas: la actual y hasta dos a cada lado, en el orden de la lista.
    private func pageWindow(of ids: [String]) -> [String] {
        // Si la actual acaba de salir de la lista, se muestran las primeras mientras se elige otra.
        guard let index = ids.firstIndex(of: currentID) else { return Array(ids.prefix(3)) }
        let lower = max(0, index - 2)
        let upper = min(ids.count, index + 3)
        return Array(ids[lower..<upper])
    }

    var body: some View {
        let ids = liveIDs

        VStack(spacing: 0) {
            topBar

            TabView(selection: $currentID) {
                ForEach(pageWindow(of: ids), id: \.self) { id in
                    AssetImage(id: id, mode: .fit)
                        .tag(id)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            bottomActions
        }
        .background(.canvasBackground)
        .task(id: currentID) {
            if decision == .flagged {
                singlePhotoBytes = await AssetBytes.total(of: [currentID])
            }
        }
        .onChange(of: ids) { _, newIDs in
            if newIDs.isEmpty {
                dismiss()
            } else if !newIDs.contains(currentID) {
                if let first = newIDs.first {
                    currentID = first
                } else {
                    dismiss()
                }
            }
        }
        .confirmationDialog(
            "¿Borrar 1 foto?",
            isPresented: $showDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Borrar 1 foto", role: .destructive) {
                deleteCurrentPhoto()
            }
            Button("Cancelar", role: .cancel) { }
        } message: {
            if let bytes = singlePhotoBytes {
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
    }

    private var topBar: some View {
        HStack {
            Button("Cerrar") {
                dismiss()
            }
            .font(.body.weight(.bold))
            .foregroundStyle(.tint)
            .frame(minWidth: 70, alignment: .leading)

            Spacer()

            if let date = library.creationDate(for: currentID) {
                Text(date.formatted(
                    .dateTime
                        .locale(Locale(identifier: "es_MX"))
                        .day()
                        .month(.wide)
                        .year()
                ))
                .font(.headline)
                .foregroundStyle(.inkPrimary)
                .lineLimit(1)
            }

            Spacer()

            Color.clear
                .frame(minWidth: 70, maxHeight: 1)
        }
        .padding(.horizontal, Spacing.xl)
        .padding(.top, Spacing.sm)
        .padding(.bottom, Spacing.xs)
    }

    private var bottomActions: some View {
        VStack(spacing: Spacing.md) {
            switch decision {
            case .kept:
                Button {
                    advanceAndMove(to: .flagged)
                } label: {
                    Label("Mover a Por borrar", systemImage: "xmark")
                }
                .buttonStyle(.photosSecondary)

                Button("Regresar a Revisar") {
                    advanceAndSendBackToReview()
                }
                .font(.body.weight(.bold))
                .foregroundStyle(.tint)
                .padding(.vertical, Spacing.xs)

            case .flagged:
                Button {
                    advanceAndMove(to: .kept)
                } label: {
                    Label("Se queda", systemImage: "heart.fill")
                }
                .buttonStyle(.photosPrimary)
                .disabled(isDeleting)

                Button {
                    showDeleteConfirmation = true
                } label: {
                    if isDeleting {
                        ProgressView()
                            .tint(.dangerText)
                    } else {
                        Label("Borrar esta foto", systemImage: "trash")
                    }
                }
                .buttonStyle(.photosDestructive)
                .disabled(isDeleting)

                Button("Regresar a Revisar") {
                    advanceAndSendBackToReview()
                }
                .font(.body.weight(.bold))
                .foregroundStyle(.tint)
                .disabled(isDeleting)
                .padding(.vertical, Spacing.xs)
            }
        }
        .padding(.horizontal, Spacing.xl)
        .padding(.bottom, Spacing.lg)
    }

    private func advanceAndMove(to targetDecision: Decision) {
        let ids = liveIDs
        let photoID = currentID
        if ids.count <= 1 {
            decisions.move(photoID, to: targetDecision)
            dismiss()
        } else {
            if let currentIndex = ids.firstIndex(of: photoID) {
                let nextID = (currentIndex + 1 < ids.count) ? ids[currentIndex + 1] : ids[currentIndex - 1]
                currentID = nextID
            }
            decisions.move(photoID, to: targetDecision)
        }
    }

    private func advanceAndSendBackToReview() {
        let ids = liveIDs
        let photoID = currentID
        if ids.count <= 1 {
            decisions.sendBackToReview(photoID)
            dismiss()
        } else {
            if let currentIndex = ids.firstIndex(of: photoID) {
                let nextID = (currentIndex + 1 < ids.count) ? ids[currentIndex + 1] : ids[currentIndex - 1]
                currentID = nextID
            }
            decisions.sendBackToReview(photoID)
        }
    }

    private func deleteCurrentPhoto() {
        guard !isDeleting else { return }
        isDeleting = true
        let photoID = currentID
        let ids = liveIDs
        let nextID: String?
        if ids.count <= 1 {
            nextID = nil
        } else if let currentIndex = ids.firstIndex(of: photoID) {
            nextID = (currentIndex + 1 < ids.count) ? ids[currentIndex + 1] : ids[currentIndex - 1]
        } else {
            nextID = nil
        }

        Task {
            do {
                let outcome = try await appModel.deleteFlagged([photoID])
                isDeleting = false
                switch outcome {
                case .deleted(let count, _):
                    if count > 0 {
                        if let nextID {
                            currentID = nextID
                        } else {
                            dismiss()
                        }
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

#Preview("Visor Se quedan") {
    PhotoViewer(decision: .kept, initialID: "kept-0")
        .appEnvironment(.preview())
}

#Preview("Visor Por borrar") {
    PhotoViewer(decision: .flagged, initialID: "flagged-0")
        .appEnvironment(.preview())
}

#Preview("Visor Accesibilidad") {
    PhotoViewer(decision: .flagged, initialID: "flagged-0")
        .appEnvironment(.preview())
        .dynamicTypeSize(.accessibility3)
}
