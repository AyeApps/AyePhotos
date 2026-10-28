import SwiftUI

/// "Con ♥ para mi amoe". Bloque P4 (docs/agy/P4-splash-tutorial.md).
/// Símbolo cariñoso con abanico, corazón con doble latido y texto con el apodo de su pareja.
/// Llama `onFinish` una sola vez al terminar (~2.1 s, 1.3 s con Reducir movimiento) o al tocar.
struct SplashView: View {
    let onFinish: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isAnimating = false
    @State private var hapticTrigger = 0
    @State private var reduceMotionOpacity = 0.0
    @State private var hasFinished = false

    var body: some View {
        ZStack {
            Color.canvasBackground
                .ignoresSafeArea()

            if reduceMotion {
                staticContent
                    .opacity(reduceMotionOpacity)
            } else {
                animatedContent
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            finish()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Con amor, para mi amoe. AyePhotos")
        .sensoryFeedback(.impact(weight: .light), trigger: hapticTrigger)
        .task {
            if reduceMotion {
                withAnimation(.easeInOut(duration: 0.3)) {
                    reduceMotionOpacity = 1.0
                }
                try? await Task.sleep(for: .milliseconds(1300))
                finish()
            } else {
                isAnimating = true
                // Latido 1
                try? await Task.sleep(for: .milliseconds(850))
                hapticTrigger += 1
                // Latido 2
                try? await Task.sleep(for: .milliseconds(250))
                hapticTrigger += 1
                // Fin a los ~2.1 s
                try? await Task.sleep(for: .milliseconds(1000))
                finish()
            }
        }
    }

    // MARK: - Contenido animado

    @ViewBuilder
    private var animatedContent: some View {
        VStack(spacing: Spacing.xxl) {
            KeyframeAnimator(
                initialValue: SplashKeyframeValues(),
                trigger: isAnimating
            ) { values in
                VStack(spacing: Spacing.xxl) {
                    SplashSymbolView(
                        cardsScale: values.cardsScale,
                        backCardAngle: values.backCardAngle,
                        backCardOffsetX: values.backCardOffsetX,
                        frontCardAngle: values.frontCardAngle,
                        frontCardOffsetX: values.frontCardOffsetX,
                        heartScale: values.heartScale,
                        glowScale: values.glowScale,
                        glowOpacity: values.glowOpacity
                    )
                    .opacity(values.cardsOpacity)

                    textBlock
                        .opacity(values.textOpacity)
                        .offset(y: values.textOffsetY)
                }
            } keyframes: { _ in
                KeyframeTrack(\.cardsOpacity) {
                    LinearKeyframe(1.0, duration: 0.15)
                }
                KeyframeTrack(\.cardsScale) {
                    SpringKeyframe(1.0, duration: 0.35, spring: .snappy)
                }
                KeyframeTrack(\.backCardAngle) {
                    LinearKeyframe(.zero, duration: 0.35)
                    SpringKeyframe(.degrees(-12), duration: 0.45, spring: .snappy)
                }
                KeyframeTrack(\.backCardOffsetX) {
                    LinearKeyframe(0.0, duration: 0.35)
                    SpringKeyframe(-24.0, duration: 0.45, spring: .snappy)
                }
                KeyframeTrack(\.frontCardAngle) {
                    LinearKeyframe(.zero, duration: 0.35)
                    SpringKeyframe(.degrees(12), duration: 0.45, spring: .snappy)
                }
                KeyframeTrack(\.frontCardOffsetX) {
                    LinearKeyframe(0.0, duration: 0.35)
                    SpringKeyframe(24.0, duration: 0.45, spring: .snappy)
                }
                KeyframeTrack(\.heartScale) {
                    LinearKeyframe(0.0, duration: 0.6)
                    SpringKeyframe(1.0, duration: 0.25, spring: .bouncy)
                    CubicKeyframe(1.18, duration: 0.12)
                    CubicKeyframe(1.0, duration: 0.13)
                    CubicKeyframe(1.18, duration: 0.12)
                    CubicKeyframe(1.0, duration: 0.13)
                }
                KeyframeTrack(\.glowScale) {
                    LinearKeyframe(0.8, duration: 0.6)
                    SpringKeyframe(1.0, duration: 0.25, spring: .bouncy)
                    CubicKeyframe(1.35, duration: 0.12)
                    CubicKeyframe(1.0, duration: 0.13)
                    CubicKeyframe(1.35, duration: 0.12)
                    CubicKeyframe(1.0, duration: 0.13)
                }
                KeyframeTrack(\.glowOpacity) {
                    LinearKeyframe(0.0, duration: 0.6)
                    LinearKeyframe(0.85, duration: 0.25)
                    LinearKeyframe(0.45, duration: 0.12)
                    LinearKeyframe(0.85, duration: 0.13)
                    LinearKeyframe(0.45, duration: 0.12)
                    LinearKeyframe(0.85, duration: 0.13)
                }
                KeyframeTrack(\.textOpacity) {
                    LinearKeyframe(0.0, duration: 0.8)
                    CubicKeyframe(1.0, duration: 0.35)
                }
                KeyframeTrack(\.textOffsetY) {
                    LinearKeyframe(8.0, duration: 0.8)
                    SpringKeyframe(0.0, duration: 0.35, spring: .smooth)
                }
            }
        }
    }

    // MARK: - Contenido estático (Reducir movimiento)

    @ViewBuilder
    private var staticContent: some View {
        VStack(spacing: Spacing.xxl) {
            SplashSymbolView()
            textBlock
        }
    }

    // MARK: - Bloque de texto

    private var textBlock: some View {
        VStack(spacing: Spacing.xs) {
            (Text("Con ")
            + Text(Image(systemName: "heart.fill")).foregroundStyle(.love)
            + Text(" para mi amoe"))
            .font(.title2.weight(.heavy))
            .foregroundStyle(.inkPrimary)
            .multilineTextAlignment(.center)

            Text("AyePhotos")
                .font(.footnote.weight(.heavy))
                .foregroundStyle(.inkMuted)
        }
        .padding(.horizontal, Spacing.xl)
    }

    private func finish() {
        guard !hasFinished else { return }
        hasFinished = true
        onFinish()
    }
}

private struct SplashKeyframeValues {
    var cardsScale: CGFloat = 0.85
    var cardsOpacity: Double = 0.0
    var backCardAngle: Angle = .zero
    var backCardOffsetX: CGFloat = 0.0
    var frontCardAngle: Angle = .zero
    var frontCardOffsetX: CGFloat = 0.0
    var heartScale: CGFloat = 0.0
    var glowScale: CGFloat = 0.8
    var glowOpacity: Double = 0.0
    var textOpacity: Double = 0.0
    var textOffsetY: CGFloat = 8.0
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
