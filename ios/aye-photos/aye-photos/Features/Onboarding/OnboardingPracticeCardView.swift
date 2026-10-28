import SwiftUI

/// Tarjeta de práctica para el paso 3 del tutorial.
/// Estado 100% local: no toca la fototeca ni el almacén de decisiones.
struct OnboardingPracticeCardView: View {
    @Binding var isCompleted: Bool
    @Binding var hintText: String

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    @State private var currentIndex = 0
    @State private var dragTranslation: CGSize = .zero
    @State private var shakeOffset: CGFloat = 0
    @State private var hasCrossedThreshold = false
    @State private var isAnimatingExit = false
    @State private var isWrongAttempt = false
    @State private var topCardOpacity: Double = 1.0

    @State private var thresholdHaptic = 0
    @State private var decisionHaptic = 0
    @State private var warningHaptic = 0

    @ScaledMetric(relativeTo: .body) private var cardWidth: CGFloat = 250
    @ScaledMetric(relativeTo: .body) private var cardHeight: CGFloat = 290
    @ScaledMetric(relativeTo: .largeTitle) private var symbolScale: CGFloat = 1.8

    private let cards: [PracticeCardItem] = [
        PracticeCardItem(
            id: 1,
            title: "Un atardecer bonito",
            systemImage: "sun.horizon.fill",
            targetDecision: .kept,
            iconTone: .accent
        ),
        PracticeCardItem(
            id: 2,
            title: "Una captura que ya no sirve",
            systemImage: "camera.viewfinder",
            targetDecision: .flagged,
            iconTone: .muted
        ),
        PracticeCardItem(
            id: 3,
            title: "Tu foto favorita",
            systemImage: "heart.fill",
            targetDecision: .kept,
            iconTone: .love
        )
    ]

    var body: some View {
        VStack(spacing: Spacing.lg) {
            // Pila de tarjetas
            ZStack {
                if currentIndex >= cards.count {
                    completedPlaceholder
                } else {
                    ForEach(Array(cards.enumerated()), id: \.element.id) { index, card in
                        if index >= currentIndex && index <= currentIndex + 2 {
                            let depth = index - currentIndex
                            cardView(card: card, depth: depth)
                                .zIndex(Double(cards.count - index))
                        }
                    }
                }
            }
            .frame(
                width: min(cardWidth, 300),
                height: dynamicTypeSize.isAccessibilitySize ? min(cardHeight, 220) : cardHeight
            )

            // Botones de decisión para quien no quiera deslizar
            if currentIndex < cards.count {
                HStack(spacing: Spacing.xxl) {
                    DecisionCircleButton(decision: .flagged) {
                        decide(with: .flagged)
                    }
                    .disabled(isAnimatingExit)

                    DecisionCircleButton(decision: .kept) {
                        decide(with: .kept)
                    }
                    .disabled(isAnimatingExit)
                }
                .padding(.top, Spacing.xs)
            }
        }
        .sensoryFeedback(.impact(weight: .light), trigger: thresholdHaptic)
        .sensoryFeedback(.impact(weight: .medium), trigger: decisionHaptic)
        .sensoryFeedback(.warning, trigger: warningHaptic)
        .onAppear {
            updateHint()
        }
    }

    // MARK: - Tarjeta individual

    @ViewBuilder
    private func cardView(card: PracticeCardItem, depth: Int) -> some View {
        let isTop = depth == 0
        let dragProgress = isTop ? min(1.0, abs(dragTranslation.width) / 110.0) : 0.0

        // Ajuste de escala y desplazamiento para las tarjetas detrás
        let scale: CGFloat = {
            if isTop { return 1.0 }
            let baseScale = depth == 1 ? 0.94 : 0.88
            return baseScale + (1.0 - baseScale) * (dragProgress * 0.4)
        }()

        let offsetY: CGFloat = {
            if isTop { return 0 }
            let baseOffset: CGFloat = depth == 1 ? 12 : 24
            return baseOffset - (baseOffset * dragProgress * 0.4)
        }()

        let rotation: Angle = {
            guard isTop && !reduceMotion else { return .zero }
            let degrees = Double(dragTranslation.width / 15.0)
            return .degrees(min(max(degrees, -12), 12))
        }()

        ZStack(alignment: .bottom) {
            // Fondo crema y símbolo central
            RoundedRectangle(cornerRadius: 24)
                .fill(
                    LinearGradient(
                        colors: [.surfaceInput, .accentSoft],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .overlay {
                    cardIcon(card: card)
                }

            // Sello de decisión al deslizar
            if isTop && abs(dragTranslation.width) > 15 {
                decisionBadge
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: dragTranslation.width > 0 ? .topLeading : .topTrailing)
                    .padding(Spacing.md)
            }

            // Franja inferior con material y nombre
            HStack {
                Text(card.title)
                    .font(.headline)
                    .foregroundStyle(.inkPrimary)
                    .lineLimit(1)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, Spacing.lg)
            .padding(.vertical, Spacing.md)
            .background(.regularMaterial)
        }
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(color: .inkPrimary.opacity(0.08), radius: 16, y: 4)
        .scaleEffect(scale)
        .offset(y: offsetY)
        .offset(x: isTop ? (dragTranslation.width + shakeOffset) : 0)
        .rotationEffect(rotation)
        .opacity(isTop ? topCardOpacity : 1.0)
        .gesture(isTop && !isAnimatingExit ? dragGesture(for: card) : nil)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(card.title). \(hintText)")
        .accessibilityAction(named: "Conservar") {
            decide(with: .kept)
        }
        .accessibilityAction(named: "Mandar a Por borrar") {
            decide(with: .flagged)
        }
    }

    // MARK: - Ícono de la tarjeta

    @ViewBuilder
    private func cardIcon(card: PracticeCardItem) -> some View {
        Group {
            switch card.iconTone {
            case .accent:
                Image(systemName: card.systemImage)
                    .font(.largeTitle.weight(.semibold))
                    .foregroundStyle(.accent)
            case .muted:
                Image(systemName: card.systemImage)
                    .font(.largeTitle.weight(.semibold))
                    .foregroundStyle(.inkSecondary)
            case .love:
                Image(systemName: card.systemImage)
                    .font(.largeTitle.weight(.semibold))
                    .foregroundStyle(.love)
            }
        }
        .scaleEffect(symbolScale)
    }

    // MARK: - Sello

    @ViewBuilder
    private var decisionBadge: some View {
        let opacity = min(1.0, Double(abs(dragTranslation.width) / 110.0))
        let decision: Decision = dragTranslation.width > 0 ? .kept : .flagged
        DecisionChip(decision: decision)
            .opacity(opacity)
    }

    // MARK: - Gesto de arrastre

    private func dragGesture(for card: PracticeCardItem) -> some Gesture {
        DragGesture()
            .onChanged { value in
                guard !isAnimatingExit else { return }
                dragTranslation = value.translation

                let crossed = abs(value.translation.width) >= 110
                if crossed && !hasCrossedThreshold {
                    hasCrossedThreshold = true
                    thresholdHaptic += 1
                } else if !crossed && hasCrossedThreshold {
                    hasCrossedThreshold = false
                }
            }
            .onEnded { value in
                guard !isAnimatingExit else { return }
                hasCrossedThreshold = false

                let distance = value.translation.width
                let velocity = value.predictedEndTranslation.width
                let committedRight = distance >= 110 || velocity >= 300
                let committedLeft = distance <= -110 || velocity <= -300

                if committedRight {
                    evaluateSwipe(card: card, swipeDecision: .kept)
                } else if committedLeft {
                    evaluateSwipe(card: card, swipeDecision: .flagged)
                } else {
                    // Regresar al centro si no cruzó el umbral
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                        dragTranslation = .zero
                    }
                }
            }
    }

    // MARK: - Lógica de decisión

    private func decide(with decision: Decision) {
        guard currentIndex < cards.count, !isAnimatingExit else { return }
        evaluateSwipe(card: cards[currentIndex], swipeDecision: decision)
    }

    private func evaluateSwipe(card: PracticeCardItem, swipeDecision: Decision) {
        if swipeDecision == card.targetDecision {
            // Acierto: la tarjeta sale volando y avanza
            decisionHaptic += 1
            isWrongAttempt = false
            commitSuccess(decision: swipeDecision)
        } else {
            // Lado equivocado: sacudida y regresa al centro
            warningHaptic += 1
            isWrongAttempt = true
            updateHint()
            triggerShake(expectedDecision: card.targetDecision)
        }
    }

    private func commitSuccess(decision: Decision) {
        isAnimatingExit = true

        if reduceMotion {
            withAnimation(.easeOut(duration: 0.25)) {
                topCardOpacity = 0.0
            }
        } else {
            let exitX: CGFloat = decision == .kept ? 500 : -500
            withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                dragTranslation = CGSize(width: exitX, height: dragTranslation.height)
            }
        }

        Task {
            try? await Task.sleep(for: .milliseconds(280))
            currentIndex += 1
            dragTranslation = .zero
            topCardOpacity = 1.0
            isAnimatingExit = false
            updateHint()

            if currentIndex >= cards.count {
                isCompleted = true
            }
        }
    }

    private func triggerShake(expectedDecision: Decision) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
            dragTranslation = .zero
        }

        let wobbleDirection: CGFloat = expectedDecision == .kept ? 1 : -1
        withAnimation(.easeInOut(duration: 0.08)) {
            shakeOffset = 14 * wobbleDirection
        }

        Task {
            try? await Task.sleep(for: .milliseconds(80))
            withAnimation(.easeInOut(duration: 0.08)) {
                shakeOffset = -10 * wobbleDirection
            }
            try? await Task.sleep(for: .milliseconds(80))
            withAnimation(.easeInOut(duration: 0.08)) {
                shakeOffset = 6 * wobbleDirection
            }
            try? await Task.sleep(for: .milliseconds(80))
            withAnimation(.easeInOut(duration: 0.08)) {
                shakeOffset = 0
            }
        }
    }

    private func updateHint() {
        if currentIndex >= cards.count {
            hintText = "Así de fácil"
            return
        }

        let currentCard = cards[currentIndex]
        if isWrongAttempt {
            hintText = currentCard.targetDecision == .kept
                ? "Casi: esta va a la derecha"
                : "Casi: esta va a la izquierda"
        } else {
            hintText = currentCard.targetDecision == .kept
                ? "Esta se queda: deslízala a la derecha"
                : "Esta sobra: deslízala a la izquierda"
        }
    }

    // MARK: - Estado completado

    @ViewBuilder
    private var completedPlaceholder: some View {
        RoundedRectangle(cornerRadius: 24)
            .fill(.surfaceCard)
            .overlay {
                RoundedRectangle(cornerRadius: 24)
                    .strokeBorder(.borderLine, lineWidth: 1.5)
            }
            .overlay {
                VStack(spacing: Spacing.sm) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.largeTitle.weight(.bold))
                        .foregroundStyle(.accent)
                    Text("¡Práctica lista!")
                        .font(.headline.weight(.heavy))
                        .foregroundStyle(.inkPrimary)
                }
            }
    }
}

private struct PracticeCardItem: Identifiable, Equatable {
    let id: Int
    let title: String
    let systemImage: String
    let targetDecision: Decision
    let iconTone: PracticeIconTone

    enum PracticeIconTone {
        case accent
        case muted
        case love
    }
}

#Preview {
    @Previewable @State var isCompleted = false
    @Previewable @State var hintText = "Esta se queda: deslízala a la derecha"

    VStack(spacing: 20) {
        Text(hintText)
            .font(.headline)
        OnboardingPracticeCardView(
            isCompleted: $isCompleted,
            hintText: $hintText
        )
    }
    .padding()
    .background(.canvasBackground)
}
