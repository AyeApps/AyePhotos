import SwiftUI

/// Tarjeta "Primeros pasos" de Estadísticas. Desaparece al cerrarla o al completar todos los pasos.
struct FirstStepsCard: View {
    @Environment(DecisionStore.self) private var decisions
    @AppStorage(FirstSteps.dismissedKey) private var isDismissed = false

    @ScaledMetric(relativeTo: .body) private var minRowHeight: CGFloat = 44

    var body: some View {
        let steps = FirstSteps.steps(for: decisions.stats)

        if !isDismissed && steps.contains(where: { !$0.isDone }) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                header

                ForEach(steps) { step in
                    row(for: step)
                }
            }
            .softCard()
        }
    }

    private var header: some View {
        HStack(spacing: Spacing.sm) {
            Text("Primeros pasos")
                .font(.headline.weight(.heavy))
                .foregroundStyle(.accentTextDeep)
                .accessibilityAddTraits(.isHeader)

            Spacer(minLength: Spacing.sm)

            Button {
                withAnimation { isDismissed = true }
            } label: {
                Image(systemName: "xmark")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.inkOnSoft)
                    .frame(minWidth: minRowHeight, minHeight: minRowHeight, alignment: .trailing)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Cerrar primeros pasos")
        }
    }

    private func row(for step: FirstSteps.Step) -> some View {
        Button {
            RemoteRoutes.shared.pending = step.route
        } label: {
            HStack(spacing: Spacing.md) {
                Image(systemName: step.isDone ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(step.isDone ? .accentTextDeep : .inkOnSoft)
                    .accessibilityHidden(true)

                Text(step.title)
                    .font(.body)
                    .foregroundStyle(step.isDone ? .inkOnSoft : .inkPrimary)
                    .multilineTextAlignment(.leading)

                Spacer(minLength: Spacing.sm)

                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(.inkOnSoft)
                    .accessibilityHidden(true)
            }
            .frame(minHeight: minRowHeight)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(step.title)
        .accessibilityValue(step.isDone ? "Completado" : "Pendiente")
    }
}

// MARK: - Previews

#Preview("Primeros pasos") {
    FirstStepsCard()
        .padding(Spacing.xl)
        .appEnvironment(.preview(stats: LifetimeStats()))
}

#Preview("Primeros pasos - Letra grande") {
    ScrollView {
        FirstStepsCard()
            .padding(Spacing.xl)
    }
    .appEnvironment(.preview(stats: LifetimeStats()))
    .dynamicTypeSize(.accessibility3)
}
