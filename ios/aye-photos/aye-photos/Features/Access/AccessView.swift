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
                    Text("Limpia tus fotos deslizando")
                        .font(.largeTitle.weight(.heavy))
                    Text("Desliza a la derecha lo que se queda y a la izquierda lo que sobra. Nada se borra hasta que tú lo confirmes en Por borrar.")
                        .font(.body)
                        .foregroundStyle(.inkMuted)
                }

                VStack(alignment: .leading, spacing: Spacing.md) {
                    point("hand.draw", "Derecha: se queda. Izquierda: por borrar.")
                    point("arrow.uturn.backward", "¿Te equivocaste? Lo deshaces o lo mueves después.")
                    point("lock", "Tus fotos nunca salen de tu teléfono.")
                }
                .softCard()

                if library.access == .denied {
                    Text("No le diste acceso a tus fotos. Puedes cambiarlo en Ajustes › AyePhotos › Fotos.")
                        .font(.callout)
                        .foregroundStyle(.inkMuted)
                    Button("Abrir Ajustes") {
                        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                    }
                    .buttonStyle(.photosPrimary)
                } else {
                    Button("Dar acceso a mis fotos") {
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
