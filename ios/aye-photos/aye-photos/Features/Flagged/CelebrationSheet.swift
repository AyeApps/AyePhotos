import SwiftUI

/// Datos del resultado de un borrado para la hoja de celebración.
struct DeletionCelebration: Identifiable, Sendable {
    let id = UUID()
    let count: Int
    let bytes: Int64
}

/// Hoja de celebración después de borrar fotos con éxito.
struct CelebrationSheet: View {
    let count: Int
    let bytes: Int64

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: Spacing.xl) {
            Spacer()

            Image(systemName: "sparkles")
                .font(.largeTitle.weight(.bold))
                .foregroundStyle(.accentFill)
                .accessibilityHidden(true)

            VStack(spacing: Spacing.sm) {
                Text("Espacio liberado: \(Bytes.format(bytes))")
                    .font(.largeTitle.weight(.heavy))
                    .monospacedDigit()
                    .foregroundStyle(.inkPrimary)
                    .multilineTextAlignment(.center)

                Text(count == 1 ? "1 foto borrada." : "\(count) fotos borradas.")
                    .font(.body)
                    .foregroundStyle(.inkSecondary)
                    .multilineTextAlignment(.center)
            }

            Spacer()

            Button("Listo") {
                dismiss()
            }
            .buttonStyle(.photosPrimary)
        }
        .padding(.horizontal, Spacing.xl)
        .padding(.vertical, Spacing.xxl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.canvasBackground)
    }
}

#Preview("Celebración") {
    CelebrationSheet(count: 3, bytes: 24_500_000)
}

#Preview("Celebración 1 foto") {
    CelebrationSheet(count: 1, bytes: 4_200_000)
}

#Preview("Celebración Accesibilidad") {
    CelebrationSheet(count: 8, bytes: 142_000_000)
        .dynamicTypeSize(.accessibility3)
}
