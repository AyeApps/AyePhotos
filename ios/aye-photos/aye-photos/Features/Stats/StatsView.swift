import SwiftUI

/// Estadísticas. Lo implementa el bloque P3 (docs/agy/).
struct StatsView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView("Estadísticas", systemImage: "chart.bar", description: Text("Aquí vas a ver cuánto llevas."))
                .navigationTitle("Estadísticas")
        }
    }
}

#Preview {
    StatsView()
        .appEnvironment(.preview())
}
