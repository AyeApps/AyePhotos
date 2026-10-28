import SwiftUI

/// Se quedan. Lo implementa el bloque P2 (docs/agy/).
struct KeptView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView("Se quedan", systemImage: "heart", description: Text("Aquí van las fotos que se quedan."))
                .navigationTitle("Se quedan")
        }
    }
}

#Preview {
    KeptView()
        .appEnvironment(.preview())
}
