import SwiftUI

/// Vista del dedo guía que enseña a deslizar en el paso 3 de la práctica del tutorial.
/// Oculta para tecnologías de asistencia (el gesto y los botones tienen soporte nativo).
struct OnboardingGuidingHandView: View {
    let targetDecision: Decision
    let fingerOpacity: Double
    let fingerScale: CGFloat
    let touchCircleScale: CGFloat
    let touchCircleOpacity: Double
    let chevronOpacity: Double
    var isReduceMotion: Bool? = nil

    @Environment(\.accessibilityReduceMotion) private var envReduceMotion
    @ScaledMetric(relativeTo: .largeTitle) private var touchCircleSize: CGFloat = 44

    private var reduceMotion: Bool {
        isReduceMotion ?? envReduceMotion
    }

    var body: some View {
        Group {
            if reduceMotion {
                reduceMotionContent
            } else {
                normalMotionContent
            }
        }
        .accessibilityHidden(true)
    }

    // MARK: - Movimiento estándar

    private var normalMotionContent: some View {
        ZStack {
            // Círculo de toque debajo de la punta del dedo
            Circle()
                .fill(.accentSoftStrong.opacity(0.6))
                .frame(width: touchCircleSize, height: touchCircleSize)
                .scaleEffect(touchCircleScale)
                .opacity(touchCircleOpacity)
                .offset(x: -touchCircleSize * 0.28, y: -touchCircleSize * 0.30)

            // Dedo guía
            Image(systemName: "hand.point.up.left.fill")
                .font(.largeTitle)
                .foregroundStyle(.inkPrimary)
                .shadow(color: .inkPrimary.opacity(0.12), radius: 8, y: 3)
                .scaleEffect(fingerScale)
                .opacity(fingerOpacity)
        }
    }

    // MARK: - Reducir movimiento

    private var reduceMotionContent: some View {
        HStack(spacing: Spacing.sm) {
            if targetDecision == .flagged {
                Image(systemName: "chevron.left")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.inkMuted)
                    .opacity(chevronOpacity)
            }

            Image(systemName: "hand.point.up.left.fill")
                .font(.largeTitle)
                .foregroundStyle(.inkPrimary)
                .shadow(color: .inkPrimary.opacity(0.12), radius: 8, y: 3)
                .opacity(fingerOpacity)

            if targetDecision == .kept {
                Image(systemName: "chevron.right")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.inkMuted)
                    .opacity(chevronOpacity)
            }
        }
    }
}

#Preview("Dedo guía - Normal") {
    OnboardingGuidingHandView(
        targetDecision: .kept,
        fingerOpacity: 1.0,
        fingerScale: 0.9,
        touchCircleScale: 1.0,
        touchCircleOpacity: 1.0,
        chevronOpacity: 0.2
    )
    .padding(40)
    .background(.surfaceCard)
}

#Preview("Dedo guía - Reducir movimiento") {
    OnboardingGuidingHandView(
        targetDecision: .kept,
        fingerOpacity: 1.0,
        fingerScale: 1.0,
        touchCircleScale: 0.6,
        touchCircleOpacity: 0.0,
        chevronOpacity: 0.8,
        isReduceMotion: true
    )
    .padding(40)
    .background(.surfaceCard)
}
