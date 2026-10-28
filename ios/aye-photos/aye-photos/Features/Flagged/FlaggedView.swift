import SwiftUI

/// Por borrar. Lo implementa el bloque P2 (docs/agy/).
struct FlaggedView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView("Por borrar", systemImage: "trash", description: Text("Aquí van las fotos por borrar."))
                .navigationTitle("Por borrar")
        }
    }
}

#Preview {
    FlaggedView()
        .appEnvironment(.preview())
}
