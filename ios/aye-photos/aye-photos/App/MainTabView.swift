import SwiftUI

/// Las 4 secciones de DESIGN.md.
struct MainTabView: View {
    @Environment(DecisionStore.self) private var decisions
    @State private var selection = AppTab.review

    /// El nombre de cada caso es la ruta con la que un aviso lleva a esa pestaña.
    private nonisolated enum AppTab: String, Hashable {
        case review, kept, flagged, stats
    }

    var body: some View {
        TabView(selection: $selection) {
            Tab("Revisar", systemImage: "rectangle.stack", value: AppTab.review) {
                ReviewView()
            }
            Tab("Se quedan", systemImage: "heart", value: AppTab.kept) {
                KeptView()
            }
            Tab("Por borrar", systemImage: "trash", value: AppTab.flagged) {
                FlaggedView()
            }
            .badge(decisions.count(.flagged))
            Tab("Estadísticas", systemImage: "chart.bar", value: AppTab.stats) {
                StatsView()
            }
        }
        .onChange(of: RemoteRoutes.shared.pending, initial: true) {
            guard let route = RemoteRoutes.shared.pending, let tab = AppTab(rawValue: route) else { return }
            RemoteRoutes.shared.pending = nil
            selection = tab
        }
    }
}

#Preview {
    MainTabView()
        .appEnvironment(.preview())
}
