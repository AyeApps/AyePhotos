import SwiftUI

/// Tarjeta principal de Revisar: foto en proporción completa, franja con fecha y chips, y sello al arrastrar.
struct ReviewCardView: View {
    let id: String
    var isTopCard: Bool = false
    var dragTranslationX: CGFloat = 0
    var onDecide: ((Decision) -> Void)?

    @Environment(PhotoLibrary.self) private var library

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "es_MX")
        formatter.dateFormat = "d 'de' MMMM 'de' yyyy"
        return formatter
    }()

    var body: some View {
        ZStack(alignment: .bottom) {
            AssetImage(id: id, mode: .fill)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            bottomBar
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(alignment: stampAlignment) {
            if isTopCard, let stampDecision, stampOpacity > 0 {
                DecisionChip(decision: stampDecision)
                    .scaleEffect(1.25)
                    .padding(Spacing.xl)
                    .opacity(stampOpacity)
                    .accessibilityHidden(true)
            }
        }
        // Solo la de arriba lleva sombra. Sin `if`, para que la vista no cambie de identidad al subir.
        .shadow(
            color: isTopCard ? Color.inkPrimary.opacity(0.12) : .clear,
            radius: isTopCard ? 16 : 0,
            x: 0,
            y: isTopCard ? 8 : 0
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityAction(named: "Se queda") {
            onDecide?(.kept)
        }
        .accessibilityAction(named: "Por borrar") {
            onDecide?(.flagged)
        }
    }

    @ViewBuilder
    private var bottomBar: some View {
        let isFav = library.isFavorite(id)
        let isScreenshot = library.isScreenshot(id)
        let hasChips = isFav || isScreenshot
        let dateText = formattedDate

        if hasChips || dateText != nil {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                if hasChips {
                    HStack(spacing: Spacing.xs) {
                        if isFav {
                            Chip("Favorita", tone: .kept, systemImage: "star.fill")
                        }
                        if isScreenshot {
                            Chip("Captura de pantalla", tone: .neutral, systemImage: "camera.viewfinder")
                        }
                    }
                }

                if let dateText {
                    Text(dateText)
                        .font(.headline)
                        .foregroundStyle(.inkPrimary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(Spacing.lg)
            .background(.surfaceCard)
        }
    }

    private var formattedDate: String? {
        if let date = library.creationDate(for: id) {
            return Self.dateFormatter.string(from: date)
        }
        return nil
    }

    private var accessibilityLabel: String {
        if let formattedDate {
            return "Foto del \(formattedDate)"
        }
        return "Foto sin fecha"
    }

    private var stampDecision: Decision? {
        if dragTranslationX > 20 {
            return .kept
        } else if dragTranslationX < -20 {
            return .flagged
        }
        return nil
    }

    private var stampAlignment: Alignment {
        dragTranslationX > 0 ? .topLeading : .topTrailing
    }

    private var stampOpacity: Double {
        let distance = abs(dragTranslationX)
        guard distance > 20 else { return 0 }
        return min(1.0, max(0.0, Double((distance - 20) / (110 - 20))))
    }
}
