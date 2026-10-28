import SwiftUI

/// Revisar. Lo implementa el bloque P1 (docs/agy/).
struct ReviewView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView("Revisar", systemImage: "rectangle.stack", description: Text("Aquí vas a deslizar tus fotos."))
                .navigationTitle("Revisar")
        }
    }
}

#Preview {
    ReviewView()
        .appEnvironment(.preview())
}
