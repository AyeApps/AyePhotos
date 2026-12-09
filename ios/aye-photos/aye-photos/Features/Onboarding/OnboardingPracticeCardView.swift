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

    // Demostración guiada (P4.2)
    @State private var demoTask: Task<Void, Never>?
    @State private var hasSucceededFirstCard = false
    @State private var demoCardOffset: CGFloat = 0
    @State private var demoFingerOffset: CGFloat = 0
    @State private var fingerOpacity: Double = 0
    @State private var fingerScale: CGFloat = 1.0
    @State private var touchCircleOpacity: Double = 0
    @State private var touchCircleScale: CGFloat = 0.6
    @State private var chevronOpacity: Double = 0.2

    @State private var thresholdHaptic = 0
    @State private var decisionHaptic = 0
    @State private var warningHaptic = 0

    @ScaledMetric(relativeTo: .body) private var cardWidth: CGFloat = 250
    @ScaledMetric(relativeTo: .body) private var cardHeight: CGFloat = 290
    @ScaledMetric(relativeTo: .largeTitle) private var symbolScale: CGFloat = 1.8
    @ScaledMetric(relativeTo: .largeTitle) private var handVerticalOffset: CGFloat = 26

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
            title: "Una foto favorita",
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

                    // Dedo guía sobre la tarjeta superior (P4.2)
                    if currentIndex < cards.count && fingerOpacity > 0 {
                        let currentCard = cards[currentIndex]
                        OnboardingGuidingHandView(
                            targetDecision: currentCard.targetDecision,
                            fingerOpacity: fingerOpacity,
                            fingerScale: fingerScale,
                            touchCircleScale: touchCircleScale,
                            touchCircleOpacity: touchCircleOpacity,
                            chevronOpacity: chevronOpacity
                        )
                        .offset(x: demoFingerOffset, y: handVerticalOffset)
                        .allowsHitTesting(false)
                        .zIndex(Double(cards.count + 1))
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
                        stopDemo()
                        decide(with: .flagged)
                    }
                    .disabled(isAnimatingExit)

                    DecisionCircleButton(decision: .kept) {
                        stopDemo()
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
            scheduleDemoIfNeeded(delay: 0.8)
        }
        .onDisappear {
            stopDemo()
        }
    }

    // MARK: - Tarjeta individual

    @ViewBuilder
    private func cardView(card: PracticeCardItem, depth: Int) -> some View {
        let isTop = depth == 0
        let totalOffset = isTop ? (dragTranslation.width + demoCardOffset) : 0.0
        let dragProgress = isTop ? min(1.0, abs(totalOffset) / 110.0) : 0.0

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
            let degrees = Double(totalOffset / 15.0)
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
            if isTop && abs(totalOffset) > 15 {
                decisionBadge(for: totalOffset)
                    .frame(
                        maxWidth: .infinity,
                        maxHeight: .infinity,
                        alignment: totalOffset > 0 ? .topLeading : .topTrailing
                    )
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
        .offset(x: isTop ? (totalOffset + shakeOffset) : 0)
        .rotationEffect(rotation)
        .opacity(isTop ? topCardOpacity : 1.0)
        .gesture(isTop && !isAnimatingExit ? dragGesture(for: card) : nil)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(card.title). \(hintText)")
        .accessibilityAction(named: "Conservar") {
            stopDemo()
            decide(with: .kept)
        }
        .accessibilityAction(named: "Mandar a Por borrar") {
            stopDemo()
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
    private func decisionBadge(for offset: CGFloat) -> some View {
        let opacity = min(1.0, Double(abs(offset) / 110.0))
        let decision: Decision = offset > 0 ? .kept : .flagged
        DecisionChip(decision: decision)
            .opacity(opacity)
    }

    // MARK: - Gesto de arrastre

    private func dragGesture(for card: PracticeCardItem) -> some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                guard !isAnimatingExit else { return }
                stopDemo()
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
                    // Si aún no ha completado la primera tarjeta o está en intento fallido, reanudar
                    scheduleDemoIfNeeded(delay: 0.8)
                }
            }
    }

    // MARK: - Lógica de demostración (P4.2)

    private func scheduleDemoIfNeeded(delay: Double = 0.8) {
        demoTask?.cancel()
        demoTask = nil

        guard currentIndex < cards.count, !isAnimatingExit else { return }
        guard !hasSucceededFirstCard || isWrongAttempt else { return }

        demoTask = Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(Int(delay * 1000)))
            guard !Task.isCancelled else { return }
            await runDemoLoop()
        }
    }

    @MainActor
    private func runDemoLoop() async {
        guard currentIndex < cards.count, !isAnimatingExit else { return }

        if reduceMotion {
            withAnimation(.easeIn(duration: 0.25)) {
                fingerOpacity = 1.0
                fingerScale = 1.0
            }
            withAnimation(.easeInOut(duration: 0.7).repeatForever(autoreverses: true)) {
                chevronOpacity = 1.0
            }
            return
        }

        while !Task.isCancelled {
            guard currentIndex < cards.count, !isAnimatingExit else { break }
            let target = cards[currentIndex].targetDecision
            let targetX: CGFloat = target == .kept ? 70 : -70

            // 1. El dedo entra con un fundido y se presiona (escala 1 -> 0.9, círculo crece 0.6 -> 1)
            demoFingerOffset = 0
            demoCardOffset = 0
            withAnimation(.easeOut(duration: 0.35)) {
                fingerOpacity = 1.0
                fingerScale = 0.9
                touchCircleOpacity = 1.0
                touchCircleScale = 1.0
            }

            try? await Task.sleep(for: .milliseconds(350))
            guard !Task.isCancelled else { break }

            // 2. Arrastra unos 70 pt en ~0.7 s con curva suave, y la tarjeta lo acompaña
            withAnimation(.easeInOut(duration: 0.7)) {
                demoFingerOffset = targetX
                demoCardOffset = targetX
            }

            try? await Task.sleep(for: .milliseconds(700))
            guard !Task.isCancelled else { break }

            // 3. Suelta: dedo vuelve a escala 1 y se desvanece, círculo se apaga,
            // y la tarjeta regresa al centro con el mismo resorte
            withAnimation(.easeOut(duration: 0.28)) {
                fingerScale = 1.0
                fingerOpacity = 0.0
                touchCircleOpacity = 0.0
                touchCircleScale = 0.6
            }
            withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                demoCardOffset = 0
            }

            try? await Task.sleep(for: .milliseconds(350))
            guard !Task.isCancelled else { break }

            demoFingerOffset = 0

            // 4. Pausa de 1.2 s antes de repetir
            try? await Task.sleep(for: .milliseconds(1200))
            guard !Task.isCancelled else { break }
        }
    }

    private func stopDemo() {
        demoTask?.cancel()
        demoTask = nil

        guard fingerOpacity > 0 || demoCardOffset != 0 || chevronOpacity > 0.2 else { return }

        // El dedo y el círculo desaparecen de inmediato
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            fingerOpacity = 0
            touchCircleOpacity = 0
            chevronOpacity = 0.2
        }

        // La tarjeta regresa al centro sin saltos si estaba en movimiento
        withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
            demoCardOffset = 0
            demoFingerOffset = 0
        }
    }

    // MARK: - Lógica de decisión

    private func decide(with decision: Decision) {
        guard currentIndex < cards.count, !isAnimatingExit else { return }
        stopDemo()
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
            // Tras el fallo, la demostración vuelve a aparecer 0.8 s después
            scheduleDemoIfNeeded(delay: 0.8)
        }
    }

    private func commitSuccess(decision: Decision) {
        isAnimatingExit = true
        stopDemo()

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
            if currentIndex == 0 {
                hasSucceededFirstCard = true
            }
            currentIndex += 1
            dragTranslation = .zero
            topCardOpacity = 1.0
            isAnimatingExit = false
            isWrongAttempt = false
            updateHint()

            if currentIndex >= cards.count {
                isCompleted = true
            } else {
                scheduleDemoIfNeeded(delay: 0.8)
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
            hintText = "Así funciona"
            return
        }

        let currentCard = cards[currentIndex]
        if isWrongAttempt {
            hintText = currentCard.targetDecision == .kept
                ? "Esta foto va a la derecha"
                : "Esta foto va a la izquierda"
        } else {
            hintText = currentCard.targetDecision == .kept
                ? "Foto para conservar: deslizar a la derecha"
                : "Foto que sobra: deslizar a la izquierda"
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
                    Text("Práctica completada")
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

#Preview("Paso 3 - Práctica") {
    @Previewable @State var isCompleted = false
    @Previewable @State var hintText = "Foto para conservar: deslizar a la derecha"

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
    .appEnvironment(.preview())
}

#Preview("Paso 3 - Accesibilidad") {
    @Previewable @State var isCompleted = false
    @Previewable @State var hintText = "Foto para conservar: deslizar a la derecha"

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
    .appEnvironment(.preview())
    .dynamicTypeSize(.accessibility3)
}
