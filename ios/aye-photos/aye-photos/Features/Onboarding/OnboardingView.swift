import SwiftUI

/// Tutorial del primer inicio. Lo implementa el bloque P4 (docs/agy/).
/// Llama `onFinish` al terminar (después de pedir el permiso de Fotos, lo acepten o no).
struct OnboardingView: View {
    let onFinish: () -> Void

    @Environment(PhotoLibrary.self) private var library

    var body: some View {
        VStack(spacing: Spacing.section) {
            ContentUnavailableView("Bienvenida", systemImage: "photo.stack", description: Text("Aquí va el tutorial."))
            Button("Dar acceso a mis fotos") {
                Task {
                    await library.requestAccess()
                    onFinish()
                }
            }
            .buttonStyle(.photosPrimary)
            .padding(.horizontal, Spacing.xl)
        }
        .background(.canvasBackground)
    }
}

#Preview {
    OnboardingView {}
        .appEnvironment(AppModel(library: PhotoLibrary(previewIDs: [], access: .notDetermined), decisions: .preview()))
}
