import SwiftUI

/// Revisar: pila de tarjetas de fotos pendientes para decidir si se quedan o van a Por borrar.
struct ReviewView: View {
    @Environment(AppModel.self) private var appModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.displayScale) private var displayScale

    @State private var model = ReviewModel()

    // Estados del gesto de arrastre y animaciones
    @State private var dragOffset: CGSize = .zero
    @State private var exitRotation: Double = 0
    @State private var cardOpacity: Double = 1.0
    @State private var entryOffset: CGFloat = 0
    @State private var entryOpacity: Double = 1.0
    @State private var isPastThreshold: Bool = false

    private var isDragging: Bool {
        dragOffset != .zero
    }

    // Disparadores de respuesta háptica
    @State private var sensoryThresholdTrigger: Bool = false
    @State private var sensoryDecisionTrigger: Bool = false

    var body: some View {
        NavigationStack {
            Group {
                if model.cardIDs.isEmpty {
                    emptyStateView
                } else {
                    reviewContentView
                }
            }
            .navigationTitle("Revisar")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    undoButton
                }
            }
            .sensoryFeedback(.selection, trigger: sensoryThresholdTrigger)
            .sensoryFeedback(.impact(weight: .medium), trigger: sensoryDecisionTrigger)
            .task {
                model.bind(appModel)
            }
            .onAppear {
                handleAppear()
            }
            .onChange(of: appModel.pendingCount) { _, _ in
                if model.cardIDs.isEmpty {
                    model.refresh()
                }
            }
            .onChange(of: appModel.library.revision) { _, _ in
                model.refresh()
            }
            .onDisappear {
                model.stopPrefetch()
            }
        }
    }

    private func handleAppear() {
        model.bind(appModel)
        if !model.isAnimatingExit && !isDragging {
            model.refresh()
        }
    }

    // MARK: - Barra de navegación

    private var undoButton: some View {
        Button {
            performUndo()
        } label: {
            HStack(spacing: Spacing.xs) {
                Image(systemName: "arrow.uturn.backward")
                Text("Deshacer")
            }
            .font(.body.weight(.medium))
            .foregroundStyle(.tint)
        }
        .disabled(!appModel.decisions.canUndo || model.isAnimatingExit)
    }

    // MARK: - Contenido principal

    private var reviewContentView: some View {
        VStack(spacing: Spacing.md) {
            if appModel.library.access == .limited {
                Text("Solo ves las fotos que elegiste compartir.")
                    .font(.footnote)
                    .foregroundStyle(.inkMuted)
                    .padding(.top, Spacing.xs)
            }

            if appModel.decisions.stats.swipeCount == 0 {
                Text("Derecha se queda. Izquierda va a Por borrar.")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(.inkMuted)
                    .padding(.top, Spacing.xs)
            }

            cardsStack
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.horizontal, Spacing.xl)

            bottomActionRow
                .padding(.bottom, Spacing.sm)
        }
    }

    // MARK: - Pila de tarjetas

    private var cardsStack: some View {
        GeometryReader { proxy in
            let cardSize = proxy.size
            let dragProgress = min(1.0, max(0.0, abs(dragOffset.width) / 110.0))

            ZStack {
                if model.cardIDs.count > 2 {
                    ReviewCardView(id: model.cardIDs[2], isTopCard: false)
                        .frame(width: cardSize.width, height: cardSize.height)
                        .scaleEffect(0.90 + 0.05 * dragProgress)
                        .offset(y: 20 - 10 * dragProgress)
                        .accessibilityHidden(true)
                }

                if model.cardIDs.count > 1 {
                    ReviewCardView(id: model.cardIDs[1], isTopCard: false)
                        .frame(width: cardSize.width, height: cardSize.height)
                        .scaleEffect(0.95 + 0.05 * dragProgress)
                        .offset(y: 10 - 10 * dragProgress)
                        .accessibilityHidden(true)
                }

                if let topID = model.cardIDs.first {
                    let rotation = exitRotation != 0 ? exitRotation : (reduceMotion ? 0 : clampedRotation(for: dragOffset.width))
                    let totalX = dragOffset.width + entryOffset
                    let totalY = dragOffset.height
                    let combinedOpacity = cardOpacity * entryOpacity

                    ReviewCardView(
                        id: topID,
                        isTopCard: true,
                        dragTranslationX: dragOffset.width,
                        onDecide: { decision in
                            decideWithAnimation(topID, as: decision)
                        }
                    )
                    .frame(width: cardSize.width, height: cardSize.height)
                    .rotationEffect(Angle.degrees(rotation))
                    .offset(x: totalX, y: totalY)
                    .opacity(combinedOpacity)
                    .gesture(cardDragGesture(topID: topID))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .onAppear {
                model.updateCardSize(cardSize, scale: displayScale)
            }
            .onChange(of: cardSize) { _, newSize in
                model.updateCardSize(newSize, scale: displayScale)
            }
        }
    }

    // MARK: - Fila de botones

    private var bottomActionRow: some View {
        Group {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(spacing: Spacing.sm) {
                    pendingCounterText
                    HStack {
                        flaggedButton
                        Spacer()
                        keptButton
                    }
                    .padding(.horizontal, Spacing.xl)
                }
            } else {
                HStack {
                    flaggedButton
                    Spacer()
                    pendingCounterText
                    Spacer()
                    keptButton
                }
                .padding(.horizontal, Spacing.xl)
            }
        }
    }

    private var flaggedButton: some View {
        DecisionCircleButton(decision: .flagged) {
            if let topID = model.cardIDs.first {
                decideWithAnimation(topID, as: .flagged)
            }
        }
        .disabled(model.isAnimatingExit || model.cardIDs.isEmpty)
    }

    private var keptButton: some View {
        DecisionCircleButton(decision: .kept) {
            if let topID = model.cardIDs.first {
                decideWithAnimation(topID, as: .kept)
            }
        }
        .disabled(model.isAnimatingExit || model.cardIDs.isEmpty)
    }

    private var pendingCounterText: some View {
        let count = appModel.pendingCount
        let formatted = count.formatted(.number.locale(Locale(identifier: "es_MX")))
        return Text("Te faltan \(formatted)")
            .font(.subheadline.weight(.heavy))
            .foregroundStyle(.inkMuted)
    }

    // MARK: - Estado sin pendientes

    private var emptyStateView: some View {
        ContentUnavailableView {
            Label("Revisaste todo", systemImage: "checkmark.seal")
        } description: {
            VStack(spacing: Spacing.sm) {
                Text("Cuando tomes más fotos aparecerán aquí.")
                let flaggedCount = appModel.decisions.count(.flagged)
                if flaggedCount > 0 {
                    let formattedFlagged = flaggedCount.formatted(.number.locale(Locale(identifier: "es_MX")))
                    let photoWord = flaggedCount == 1 ? "foto" : "fotos"
                    Text("Tienes \(formattedFlagged) \(photoWord) en Por borrar.")
                        .font(.subheadline)
                        .foregroundStyle(.inkMuted)
                }
            }
        }
    }

    // MARK: - Gesto de arrastre

    private func cardDragGesture(topID: String) -> some Gesture {
        DragGesture(minimumDistance: 1)
            .onChanged { value in
                guard !model.isAnimatingExit else { return }
                dragOffset = value.translation
                let past = abs(value.translation.width) >= 110
                if !isPastThreshold && past {
                    sensoryThresholdTrigger.toggle()
                }
                isPastThreshold = past
            }
            .onEnded { value in
                guard !model.isAnimatingExit else { return }
                isPastThreshold = false
                let translationX = value.translation.width
                let predictedX = value.predictedEndTranslation.width
                let reachesKept = translationX >= 110 || predictedX >= 300
                let reachesFlagged = translationX <= -110 || predictedX <= -300

                if reachesKept {
                    decideWithAnimation(topID, as: .kept, initialTranslationX: translationX)
                } else if reachesFlagged {
                    decideWithAnimation(topID, as: .flagged, initialTranslationX: translationX)
                } else {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                        dragOffset = .zero
                        exitRotation = 0
                    }
                }
            }
    }

    private func clampedRotation(for translationX: CGFloat) -> Double {
        let rawDegrees = Double(translationX / 18.0)
        return max(-12.0, min(12.0, rawDegrees))
    }

    // MARK: - Decisión con animación

    private func decideWithAnimation(_ id: String, as decision: Decision, initialTranslationX: CGFloat? = nil) {
        guard !model.isAnimatingExit else { return }
        model.isAnimatingExit = true

        if reduceMotion {
            withAnimation(.easeOut(duration: 0.22)) {
                cardOpacity = 0
            } completion: {
                model.decide(id, as: decision)
                cardOpacity = 1.0
                dragOffset = .zero
                exitRotation = 0
                sensoryDecisionTrigger.toggle()
                model.isAnimatingExit = false
            }
        } else {
            let isRight = decision == .kept
            let targetX: CGFloat
            if let initial = initialTranslationX {
                targetX = isRight ? max(550, initial + 250) : min(-550, initial - 250)
            } else {
                targetX = isRight ? 550 : -550
            }
            let targetRotation: Double = isRight ? 15 : -15

            withAnimation(.spring(response: 0.32, dampingFraction: 0.85)) {
                dragOffset = CGSize(width: targetX, height: dragOffset.height)
                exitRotation = targetRotation
            } completion: {
                model.decide(id, as: decision)
                dragOffset = .zero
                exitRotation = 0
                sensoryDecisionTrigger.toggle()
                model.isAnimatingExit = false
            }
        }
    }

    // MARK: - Deshacer

    private func performUndo() {
        guard !model.isAnimatingExit else { return }
        guard let lastID = appModel.decisions.undoStack.last else { return }
        let previousDecision = appModel.decisions.decision(for: lastID) ?? .kept
        guard let undoneID = appModel.decisions.undoLastSwipe() else { return }

        model.isAnimatingExit = true
        model.restoreUndone(id: undoneID)

        if reduceMotion {
            entryOffset = 0
            entryOpacity = 0
            withAnimation(.easeIn(duration: 0.25)) {
                entryOpacity = 1.0
            } completion: {
                model.isAnimatingExit = false
            }
        } else {
            let startX: CGFloat = previousDecision == .kept ? 400 : -400
            entryOffset = startX
            entryOpacity = 1.0
            withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
                entryOffset = 0
            } completion: {
                model.isAnimatingExit = false
            }
        }
    }
}

// MARK: - Previews

#Preview("Con fotos") {
    ReviewView()
        .appEnvironment(.preview())
}

#Preview("Sin pendientes") {
    ReviewView()
        .appEnvironment(.preview(pending: 0))
}

#Preview("Accesibilidad") {
    ReviewView()
        .appEnvironment(.preview())
        .dynamicTypeSize(.accessibility3)
}
