import SwiftUI

/// Las 4 secciones de DESIGN.md.
struct MainTabView: View {
    @Environment(DecisionStore.self) private var decisions

    var body: some View {
        TabView {
            Tab("Revisar", systemImage: "rectangle.stack") {
                ReviewView()
            }
            Tab("Se quedan", systemImage: "heart") {
                KeptView()
            }
            Tab("Por borrar", systemImage: "trash") {
                FlaggedView()
            }
            .badge(decisions.count(.flagged))
            Tab("Estadísticas", systemImage: "chart.bar") {
                StatsView()
            }
        }
    }
}

#Preview {
    MainTabView()
        .appEnvironment(.preview())
}
