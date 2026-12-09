import StoreKit
import SwiftUI
import TipKit

/// Revisar: pila de tarjetas de fotos pendientes para decidir si se quedan o van a Por borrar.
struct ReviewView: View {
    @Environment(AppModel.self) private var appModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.displayScale) private var displayScale
    @Environment(\.requestReview) private var requestReview

    @State private var model = ReviewModel()
    @State private var showsSettings = false
    /// La petición de reseña que está esperando su turno.
    @State private var reviewRequestTask: Task<Void, Never>?

    private let undoTip = UndoTip()

    private var canOfferUndoTip: Bool {
        appModel.decisions.stats.swipeCount > 0 && appModel.decisions.canUndo
    }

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
                    VStack(spacing: 0) {
                        RemoteCardSlot()
                        emptyStateView
                            .frame(maxHeight: .infinity)
                    }
                } else {
                    reviewContentView
                }
            }
            .navigationTitle("Revisar")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    undoButton
                        .popoverTip(undoTip, arrowEdge: .top)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    settingsButton
                }
            }
            .sheet(isPresented: $showsSettings) {
                SettingsView()
            }
            .sensoryFeedback(.selection, trigger: sensoryThresholdTrigger)
            .sensoryFeedback(.impact(weight: .medium), trigger: sensoryDecisionTrigger)
            .task {
                model.bind(appModel)
            }
            .onAppear {
                handleAppear()
            }
            .onChange(of: canOfferUndoTip, initial: true) { _, canOffer in
                UndoTip.canUndoSwipe = canOffer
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
                cancelReviewRequest()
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

    private var settingsButton: some View {
        Button {
            showsSettings = true
        } label: {
            Image(systemName: "gearshape")
                .foregroundStyle(.tint)
        }
        .accessibilityLabel("Ajustes")
    }

    // MARK: - Contenido principal

    private var reviewContentView: some View {
        VStack(spacing: Spacing.md) {
            RemoteCardSlot()

            if appModel.library.access == .limited {
                Text("Solo aparecen las fotos compartidas con la app.")
                    .font(.footnote)
                    .foregroundStyle(.inkMuted)
                    .padding(.top, Spacing.xs)
            }

            if appModel.decisions.stats.swipeCount == 0 {
                Text("Derecha: se queda. Izquierda: por borrar.")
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

            // Un solo ForEach por id: al decidir, la segunda tarjeta sube conservando su vista y su imagen.
            let visibleIDs = Array(model.cardIDs.prefix(3))

            ZStack {
                // De atrás hacia adelante, para que la primera quede encima.
                ForEach(visibleIDs.reversed(), id: \.self) { id in
                    stackCard(
                        id: id,
                        depth: visibleIDs.firstIndex(of: id) ?? 0,
                        size: cardSize,
                        dragProgress: dragProgress
                    )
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

    /// Una tarjeta de la pila. `depth` 0 es la de arriba; todas usan los mismos modificadores
    /// para no perder su identidad al cambiar de posición.
    private func stackCard(id: String, depth: Int, size: CGSize, dragProgress: CGFloat) -> some View {
        let isTop = depth == 0
        let rotation = exitRotation != 0 ? exitRotation : (reduceMotion ? 0 : clampedRotation(for: dragOffset.width))
        let backScale = 1.0 - 0.05 * CGFloat(depth) + 0.05 * dragProgress
        let backOffsetY = 10 * CGFloat(depth) - 10 * dragProgress
        let onDecide: ((Decision) -> Void)? = isTop ? { decideWithAnimation(id, as: $0) } : nil

        return ReviewCardView(
            id: id,
            isTopCard: isTop,
            dragTranslationX: isTop ? dragOffset.width : 0,
            onDecide: onDecide
        )
        .frame(width: size.width, height: size.height)
        .scaleEffect(isTop ? 1 : backScale)
        .rotationEffect(Angle.degrees(isTop ? rotation : 0))
        .offset(
            x: isTop ? dragOffset.width + entryOffset : 0,
            y: isTop ? dragOffset.height : backOffsetY
        )
        .opacity(isTop ? cardOpacity * entryOpacity : 1)
        .gesture(cardDragGesture(topID: id), isEnabled: isTop)
        .accessibilityHidden(!isTop)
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
        return Text("Pendientes: \(formatted)")
            .font(.subheadline.weight(.heavy))
            .foregroundStyle(.inkMuted)
    }

    // MARK: - Estado sin pendientes

    private var emptyStateView: some View {
        ContentUnavailableView {
            Label("Todo revisado", systemImage: "checkmark.seal")
        } description: {
            VStack(spacing: Spacing.sm) {
                Text("Las fotos nuevas aparecerán aquí.")
                let flaggedCount = appModel.decisions.count(.flagged)
                if flaggedCount > 0 {
                    let formattedFlagged = flaggedCount.formatted(.number.locale(Locale(identifier: "es_MX")))
                    let photoWord = flaggedCount == 1 ? "foto" : "fotos"
                    Text("Hay \(formattedFlagged) \(photoWord) en Por borrar.")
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
                scheduleReviewRequestIfDue()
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
                scheduleReviewRequestIfDue()
            }
        }
    }

    // MARK: - Reseña

    /// Después de un deslizamiento: si toca pedir la reseña, espera 1.5 s y la pide,
    /// salvo que en ese momento haya una hoja abierta (se intenta en otro deslizamiento).
    private func scheduleReviewRequestIfDue() {
        guard reviewRequestTask == nil,
              ReviewPrompt.shouldRequest(swipeCount: appModel.decisions.stats.swipeCount) else { return }
        reviewRequestTask = Task {
            try? await Task.sleep(for: .milliseconds(1500))
            guard !Task.isCancelled else { return }
            reviewRequestTask = nil
            guard !showsSettings, !ReviewPrompt.isSheetOpen else { return }
            ReviewPrompt.markRequested()
            requestReview()
        }
    }

    private func cancelReviewRequest() {
        reviewRequestTask?.cancel()
        reviewRequestTask = nil
    }

    // MARK: - Deshacer

    private func performUndo() {
        guard !model.isAnimatingExit else { return }
        guard let lastID = appModel.decisions.undoStack.last else { return }
        let previousDecision = appModel.decisions.decision(for: lastID) ?? .kept
        guard let undoneID = appModel.decisions.undoLastSwipe() else { return }
        cancelReviewRequest()
        undoTip.invalidate(reason: .actionPerformed)

        model.isAnimatingExit = true
        model.restoreUndone(id: undoneID)

        if reduceMotion {
            entryOffset = 0
            entryOpacity = 0
        } else {
            entryOffset = previousDecision == .kept ? 400 : -400
            entryOpacity = 1.0
        }

        // La foto deshecha es una vista nueva: primero debe dibujarse en su punto de partida
        // (un cuadro) para que haya desde dónde animar la entrada.
        Task {
            try? await Task.sleep(for: .milliseconds(20))
            let animation: Animation = reduceMotion
                ? .easeIn(duration: 0.25)
                : .spring(response: 0.35, dampingFraction: 0.82)
            withAnimation(animation) {
                entryOffset = 0
                entryOpacity = 1.0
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
