import SwiftUI

@main
struct AyePhotosApp: App {
    @State private var model = AppModel()

    init() {
        PhotoTips.configure()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .appEnvironment(model)
        }
    }
}

extension View {
    /// Mete el modelo, la fototeca y las decisiones al entorno, con la letra redondeada de la app.
    /// Los previews lo usan con `AppModel.preview()`.
    func appEnvironment(_ model: AppModel) -> some View {
        environment(model)
            .environment(model.library)
            .environment(model.decisions)
            .fontDesign(.rounded)
            .foregroundStyle(.inkPrimary)
    }
}
