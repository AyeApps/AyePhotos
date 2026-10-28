import SwiftUI

enum ChipTone {
    case neutral
    /// Se queda.
    case kept
    /// Por borrar. No es rojo: todavía no se borra nada.
    case flagged
    /// Solo para lo que ya se borró o se va a borrar en este momento.
    case danger

    var background: Color {
        switch self {
        case .neutral: .neutralSoft
        case .kept: .successSoft
        case .flagged: .warningSoft
        case .danger: .dangerSoft
        }
    }

    var foreground: Color {
        switch self {
        case .neutral: .inkSecondary
        case .kept: .successText
        case .flagged: .warningText
        case .danger: .dangerText
        }
    }
}

struct Chip: View {
    let text: String
    let tone: ChipTone
    var systemImage: String?

    init(_ text: String, tone: ChipTone, systemImage: String? = nil) {
        self.text = text
        self.tone = tone
        self.systemImage = systemImage
    }

    var body: some View {
        HStack(spacing: Spacing.xs) {
            if let systemImage {
                Image(systemName: systemImage)
                    .imageScale(.small)
                    .accessibilityHidden(true)
            }
            Text(text)
        }
        .font(.footnote.weight(.heavy))
        .foregroundStyle(tone.foreground)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(tone.background, in: .capsule)
    }
}

extension Decision {
    /// "Se queda" / "Por borrar", el nombre de la lista y del sello de la tarjeta.
    var label: String {
        switch self {
        case .kept: "Se queda"
        case .flagged: "Por borrar"
        }
    }

    /// Lo que dice el botón o la acción de accesibilidad.
    var actionLabel: String {
        switch self {
        case .kept: "Conservar"
        case .flagged: "Mandar a Por borrar"
        }
    }

    var symbol: String {
        switch self {
        case .kept: "heart.fill"
        case .flagged: "xmark"
        }
    }

    var tone: ChipTone {
        switch self {
        case .kept: .kept
        case .flagged: .flagged
        }
    }

    var soft: Color { tone.background }
    var ink: Color { tone.foreground }
}

struct DecisionChip: View {
    let decision: Decision

    var body: some View {
        Chip(decision.label, tone: decision.tone, systemImage: decision.symbol)
    }
}
