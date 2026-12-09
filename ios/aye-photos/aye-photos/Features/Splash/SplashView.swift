import SwiftUI

/// Splash: símbolo, "AyePhotos" y para qué sirve. Bloque P6 (docs/agy/2026-12-09/P6-splash-para-todos.md).
/// Las tarjetas se abren en abanico y el corazón late una vez.
/// Llama `onFinish` una sola vez al terminar (0.85 s, 0.55 s con Reducir movimiento) o al tocar.
struct SplashView: View {
    let onFinish: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var hasAppeared = false
    @State private var isBeating = false
    @State private var hasFinished = false

    var body: some View {
        ZStack {
            Color.canvasBackground
                .ignoresSafeArea()

            VStack(spacing: Spacing.xxl) {
                SplashSymbolView(
                    isOpen: reduceMotion || hasAppeared,
                    heartScale: isBeating ? 1.18 : 1.0
                )
                textBlock
            }
            .opacity(hasAppeared ? 1 : 0)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            finish()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("AyePhotos. Limpieza de fotos al deslizar")
        .sensoryFeedback(.impact(weight: .light), trigger: isBeating) { _, beating in
            beating
        }
        .task {
            do {
                try await play()
                finish()
            } catch {
                // La espera se canceló: no se termina antes de tiempo.
            }
        }
    }

    private var textBlock: some View {
        VStack(spacing: Spacing.xs) {
            Text("AyePhotos")
                .font(.title2.weight(.heavy))
                .foregroundStyle(.inkPrimary)

            Text("Limpieza de fotos al deslizar")
                .font(.subheadline)
                .foregroundStyle(.inkSecondary)
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, Spacing.xl)
    }

    private func play() async throws {
        if reduceMotion {
            withAnimation(.easeInOut(duration: 0.2)) { hasAppeared = true }
            try await Task.sleep(for: .milliseconds(550))
        } else {
            withAnimation(.spring(duration: 0.4, bounce: 0.25)) { hasAppeared = true }
            try await Task.sleep(for: .milliseconds(350))
            // Un solo latido
            withAnimation(.spring(duration: 0.15)) { isBeating = true }
            try await Task.sleep(for: .milliseconds(150))
            withAnimation(.spring(duration: 0.25, bounce: 0.3)) { isBeating = false }
            try await Task.sleep(for: .milliseconds(350))
        }
    }

    private func finish() {
        guard !hasFinished else { return }
        hasFinished = true
        onFinish()
    }
}

#Preview("Splash - Claro") {
    SplashView {}
}

#Preview("Splash - Oscuro") {
    SplashView {}
        .preferredColorScheme(.dark)
}

#Preview("Splash - Letra grande") {
    SplashView {}
        .dynamicTypeSize(.accessibility3)
}
