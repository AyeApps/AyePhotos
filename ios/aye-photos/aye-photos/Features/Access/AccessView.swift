import SwiftUI
import UIKit

/// Antes de tener permiso: explica qué hace la app y pide acceso, o manda a Ajustes si se negó.
struct AccessView: View {
    @Environment(PhotoLibrary.self) private var library
    @Environment(\.openURL) private var openURL

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.section) {
                Image(systemName: "photo.stack")
                    .font(.system(.largeTitle, design: .rounded).weight(.bold))
                    .foregroundStyle(.accentInk)
                    .padding(Spacing.xl)
                    .background(.accentFill, in: .rect(cornerRadius: Radius.card))
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: Spacing.md) {
                    Text("Limpieza de fotos al deslizar")
                        .font(.largeTitle.weight(.heavy))
                    Text("A la derecha, las fotos que se conservan; a la izquierda, las que sobran. Nada se borra sin confirmación en Por borrar.")
                        .font(.body)
                        .foregroundStyle(.inkMuted)
                }

                VStack(alignment: .leading, spacing: Spacing.md) {
                    point("hand.draw", "Derecha: se queda. Izquierda: por borrar.")
                    point("arrow.uturn.backward", "Cada decisión se puede deshacer o cambiar después.")
                    point("lock", "Las fotos nunca salen del teléfono.")
                }
                .softCard()

                if library.access == .denied {
                    Text("Sin acceso a las fotos. El permiso se cambia en Ajustes › AyePhotos › Fotos.")
                        .font(.callout)
                        .foregroundStyle(.inkMuted)
                    Button("Abrir Ajustes") {
                        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                    }
                    .buttonStyle(.photosPrimary)
                } else {
                    Button("Permitir acceso a Fotos") {
                        Task { await library.requestAccess() }
                    }
                    .buttonStyle(.photosPrimary)
                }
            }
            .padding(.horizontal, Spacing.xl)
            .padding(.vertical, Spacing.xxl)
        }
        .background(.canvasBackground)
    }

    private func point(_ symbol: String, _ text: String) -> some View {
        Label {
            Text(text).font(.body)
        } icon: {
            Image(systemName: symbol).foregroundStyle(.accentTextDeep)
        }
    }
}

#if DEBUG
#Preview("Pedir acceso") {
    AccessView()
        .appEnvironment(AppModel(library: PhotoLibrary(previewIDs: [], access: .notDetermined), decisions: .preview()))
}

#Preview("Acceso negado, letra grande") {
    AccessView()
        .appEnvironment(AppModel(library: PhotoLibrary(previewIDs: [], access: .denied), decisions: .preview()))
        .dynamicTypeSize(.accessibility3)
}
#endif
