import SwiftUI

/// "Con ❤ para mi amor". Lo implementa el bloque P4 (docs/agy/).
/// Llama `onFinish` una sola vez cuando termina o cuando lo tocan.
struct SplashView: View {
    let onFinish: () -> Void

    var body: some View {
        Text("Con amor")
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(.canvasBackground)
            .task {
                try? await Task.sleep(for: .seconds(1))
                onFinish()
            }
    }
}

#Preview {
    SplashView {}
        .appEnvironment(.preview())
}
