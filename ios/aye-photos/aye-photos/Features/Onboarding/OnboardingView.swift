import SwiftUI

/// Tutorial de 5 pasos del primer inicio. Bloque P4 (docs/agy/P4-splash-tutorial.md).
/// Paso 1: Bienvenida con símbolo fanned
/// Paso 2: Cómo funciona con tarjeta que se mece
/// Paso 3: Práctica interactiva con 3 tarjetas simuladas
/// Paso 4: Nada se borra sin confirmación (explicación de Por borrar y 30 días)
/// Paso 5: Permiso de fototeca con PhotoLibrary.requestAccess()
struct OnboardingView: View {
    let onFinish: () -> Void

    @Environment(PhotoLibrary.self) private var library
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    @State private var currentStep: Int
    @State private var isMovingForward = true

    // Estado del paso 3 (Práctica)
    @State private var isPracticeCompleted = false
    @State private var practiceHint = "Foto para conservar: deslizar a la derecha"

    // Estado del paso 5 (Permiso)
    @State private var isRequestingAccess = false

    init(initialStep: Int = 1, onFinish: @escaping () -> Void = {}) {
        _currentStep = State(initialValue: initialStep)
        self.onFinish = onFinish
    }

    var body: some View {
        VStack(spacing: 0) {
            topNavigationBar
                .padding(.horizontal, Spacing.xl)
                .padding(.top, Spacing.md)
                .padding(.bottom, Spacing.lg)

            // Contenido del paso actual
            ZStack {
                stepContent
                    .id(currentStep)
                    .transition(stepTransition)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            // Botón principal anclado abajo
            bottomButton
                .padding(.horizontal, Spacing.xl)
                .padding(.bottom, Spacing.xl)
        }
        .background(Color.canvasBackground.ignoresSafeArea())
    }

    // MARK: - Barra superior (Atrás, Indicador de 5 cápsulas, Saltar)

    private var topNavigationBar: some View {
        HStack {
            // Botón Atrás (pasos 2 a 4)
            if currentStep >= 2 && currentStep <= 4 {
                Button("Atrás") {
                    navigateBackward()
                }
                .font(.body.weight(.bold))
                .foregroundStyle(.accent)
                .frame(width: 64, alignment: .leading)
            } else {
                Color.clear.frame(width: 64, height: 20)
            }

            Spacer()

            // Indicador de 5 cápsulas
            HStack(spacing: Spacing.xs) {
                ForEach(1...5, id: \.self) { step in
                    Capsule()
                        .fill(step == currentStep ? Color.accentFill : Color.neutralSoft)
                        .frame(width: step == currentStep ? 24 : 8, height: 6)
                        .animation(.spring(response: 0.35, dampingFraction: 0.7), value: currentStep)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Paso \(currentStep) de 5")

            Spacer()

            // Botón Saltar (pasos 1 a 4, lleva directo al paso 5)
            if currentStep >= 1 && currentStep <= 4 {
                Button("Saltar") {
                    skipToStep5()
                }
                .font(.body.weight(.bold))
                .foregroundStyle(.accent)
                .frame(width: 64, alignment: .trailing)
            } else {
                Color.clear.frame(width: 64, height: 20)
            }
        }
    }

    // MARK: - Contenido por paso

    @ViewBuilder
    private var stepContent: some View {
        if dynamicTypeSize.isAccessibilitySize {
            ScrollView(showsIndicators: false) {
                stepBody
                    .padding(.horizontal, Spacing.xl)
                    .padding(.vertical, Spacing.md)
            }
        } else {
            stepBody
                .padding(.horizontal, Spacing.xl)
        }
    }

    @ViewBuilder
    private var stepBody: some View {
        switch currentStep {
        case 1:
            stepLayout(
                illustration: AnyView(step1Illustration),
                title: "Cómo limpiar la fototeca",
                description: "Una guía de un minuto para ordenar las fotos poco a poco y sin riesgos."
            )
        case 2:
            stepLayout(
                illustration: AnyView(step2Illustration),
                title: "Deslizar para decidir",
                description: "A la derecha, la foto se conserva. A la izquierda, pasa a Por borrar."
            )
        case 3:
            step3PracticeBody
        case 4:
            stepLayout(
                illustration: AnyView(step4Illustration),
                title: "Nada se borra sin confirmación",
                description: "Las fotos deslizadas a la izquierda esperan en Por borrar. Se eliminan solo con Borrar todas y se pueden recuperar en Fotos durante 30 días."
            )
        case 5:
            stepLayout(
                illustration: AnyView(step5Illustration),
                title: "Las fotos se quedan en el teléfono",
                description: "Para empezar se necesita acceso a las fotos. Nada se sube a internet."
            )
        default:
            EmptyView()
        }
    }

    // MARK: - Layout general de pasos (1, 2, 4, 5)

    private func stepLayout(
        illustration: AnyView,
        title: String,
        description: String
    ) -> some View {
        VStack(spacing: Spacing.section) {
            Spacer(minLength: Spacing.md)

            illustration
                .frame(maxHeight: dynamicTypeSize.isAccessibilitySize ? 160 : 240)

            VStack(spacing: Spacing.sm) {
                Text(title)
                    .font(.title.weight(.heavy))
                    .foregroundStyle(.inkPrimary)
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)

                Text(description)
                    .font(.body)
                    .foregroundStyle(.inkMuted)
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
            }

            Spacer(minLength: Spacing.md)
        }
    }

    // MARK: - Ilustraciones

    // Paso 1: Mismo símbolo del splash en abanico
    private var step1Illustration: some View {
        SplashSymbolView()
            .padding(.vertical, Spacing.md)
    }

    // Paso 2: Tarjeta que se mece con flechas y DecisionChips
    private var step2Illustration: some View {
        HowItWorksIllustration()
    }

    // Paso 3: Práctica
    private var step3PracticeBody: some View {
        VStack(spacing: Spacing.md) {
            // Línea de pista en .headline
            Text(practiceHint)
                .font(.headline)
                .foregroundStyle(.inkPrimary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .frame(minHeight: 44)
                .animation(.easeInOut(duration: 0.2), value: practiceHint)

            OnboardingPracticeCardView(
                isCompleted: $isPracticeCompleted,
                hintText: $practiceHint
            )

            Spacer(minLength: Spacing.xs)
        }
    }

    // Paso 4: Tres pasos en columna unidos por una línea borderLine
    private var step4Illustration: some View {
        VStack(spacing: 0) {
            Chip("Por borrar", tone: .flagged, systemImage: "xmark")

            Rectangle()
                .fill(.borderLine)
                .frame(width: 2, height: 28)

            Chip("Borrar todas", tone: .danger, systemImage: "trash")

            Rectangle()
                .fill(.borderLine)
                .frame(width: 2, height: 28)

            Chip("Eliminado recientemente · 30 días", tone: .neutral, systemImage: "clock.arrow.circlepath")
        }
        .padding(.vertical, Spacing.md)
    }

    // Paso 5: lock.fill dentro de un círculo .accentSoft
    private var step5Illustration: some View {
        ZStack {
            Circle()
                .fill(.accentSoft)
                .frame(width: 96, height: 96)

            Image(systemName: "lock.fill")
                .font(.largeTitle.weight(.bold))
                .foregroundStyle(.accentInk)
        }
        .padding(.vertical, Spacing.md)
    }

    // MARK: - Botón inferior

    @ViewBuilder
    private var bottomButton: some View {
        switch currentStep {
        case 1:
            Button("Empezar") {
                navigateForward()
            }
            .buttonStyle(.photosPrimary)
        case 2:
            Button("Probar") {
                navigateForward()
            }
            .buttonStyle(.photosPrimary)
        case 3:
            Button("Siguiente") {
                navigateForward()
            }
            .buttonStyle(.photosPrimary)
            .disabled(!isPracticeCompleted)
        case 4:
            Button("Entendido") {
                navigateForward()
            }
            .buttonStyle(.photosPrimary)
        case 5:
            Button {
                guard !isRequestingAccess else { return }
                isRequestingAccess = true
                Task {
                    await library.requestAccess()
                    onFinish()
                }
            } label: {
                if isRequestingAccess {
                    ProgressView()
                        .tint(.accentInk)
                } else {
                    Text("Permitir acceso a Fotos")
                }
            }
            .buttonStyle(.photosPrimary)
            .disabled(isRequestingAccess)
        default:
            EmptyView()
        }
    }

    // MARK: - Navegación

    private func navigateForward() {
        guard currentStep < 5 else { return }
        isMovingForward = true
        withAnimation(.smooth(duration: 0.35)) {
            currentStep += 1
        }
    }

    private func navigateBackward() {
        guard currentStep > 1 else { return }
        isMovingForward = false
        withAnimation(.smooth(duration: 0.35)) {
            currentStep -= 1
        }
    }

    private func skipToStep5() {
        isMovingForward = true
        withAnimation(.smooth(duration: 0.35)) {
            currentStep = 5
        }
    }

    private var stepTransition: AnyTransition {
        if reduceMotion {
            return .opacity
        }
        if isMovingForward {
            return .asymmetric(
                insertion: .move(edge: .trailing).combined(with: .opacity),
                removal: .move(edge: .leading).combined(with: .opacity)
            )
        } else {
            return .asymmetric(
                insertion: .move(edge: .leading).combined(with: .opacity),
                removal: .move(edge: .trailing).combined(with: .opacity)
            )
        }
    }
}

// MARK: - Ilustración del paso 2

private struct HowItWorksIllustration: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isRocking = false

    @ScaledMetric(relativeTo: .body) private var cardWidth: CGFloat = 130
    @ScaledMetric(relativeTo: .body) private var cardHeight: CGFloat = 170

    var body: some View {
        HStack(spacing: Spacing.md) {
            // Izquierda: Por borrar
            VStack(spacing: Spacing.xs) {
                Image(systemName: "arrow.left")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.warningText)
                DecisionChip(decision: .flagged)
            }

            // Tarjeta central que se mece
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(
                        LinearGradient(
                            colors: [.surfaceInput, .accentSoft],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .overlay {
                        RoundedRectangle(cornerRadius: 20)
                            .strokeBorder(.borderInput, lineWidth: 1.5)
                    }

                Image(systemName: "photo.on.rectangle.angled")
                    .font(.largeTitle.weight(.semibold))
                    .foregroundStyle(.accent)
            }
            .frame(width: cardWidth, height: cardHeight)
            .shadow(color: .inkPrimary.opacity(0.06), radius: 12, y: 3)
            .rotationEffect(reduceMotion ? .zero : (isRocking ? .degrees(4) : .degrees(-4)))
            .offset(x: reduceMotion ? 0 : (isRocking ? 8 : -8))
            .animation(
                reduceMotion ? nil : .easeInOut(duration: 1.5).repeatForever(autoreverses: true),
                value: isRocking
            )
            .onAppear {
                if !reduceMotion {
                    isRocking = true
                }
            }

            // Derecha: Se queda
            VStack(spacing: Spacing.xs) {
                Image(systemName: "arrow.right")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.successText)
                DecisionChip(decision: .kept)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Previews

#Preview("Paso 1: Bienvenida") {
    OnboardingView(initialStep: 1) {}
        .environment(PhotoLibrary(previewIDs: [], access: .notDetermined))
        .fontDesign(.rounded)
        .foregroundStyle(.inkPrimary)
}

#Preview("Paso 2: Cómo funciona") {
    OnboardingView(initialStep: 2) {}
        .environment(PhotoLibrary(previewIDs: [], access: .notDetermined))
        .fontDesign(.rounded)
        .foregroundStyle(.inkPrimary)
}

#Preview("Paso 3: Práctica") {
    OnboardingView(initialStep: 3) {}
        .environment(PhotoLibrary(previewIDs: [], access: .notDetermined))
        .fontDesign(.rounded)
        .foregroundStyle(.inkPrimary)
}

#Preview("Paso 4: Nada se borra sin confirmación") {
    OnboardingView(initialStep: 4) {}
        .environment(PhotoLibrary(previewIDs: [], access: .notDetermined))
        .fontDesign(.rounded)
        .foregroundStyle(.inkPrimary)
}

#Preview("Paso 5: Permiso") {
    OnboardingView(initialStep: 5) {}
        .environment(PhotoLibrary(previewIDs: [], access: .notDetermined))
        .fontDesign(.rounded)
        .foregroundStyle(.inkPrimary)
}

#Preview("Tutorial completo - Letra grande") {
    OnboardingView {}
        .environment(PhotoLibrary(previewIDs: [], access: .notDetermined))
        .fontDesign(.rounded)
        .foregroundStyle(.inkPrimary)
        .dynamicTypeSize(.accessibility3)
}
