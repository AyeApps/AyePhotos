import SwiftUI

/// Botón principal: relleno naranja, texto `accentInk`. Uno por pantalla.
struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    @ScaledMetric(relativeTo: .headline) private var minHeight: CGFloat = 56

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline.weight(.heavy))
            .multilineTextAlignment(.center)
            .foregroundStyle(.accentInk)
            .frame(maxWidth: .infinity, minHeight: minHeight)
            .padding(.horizontal, Spacing.lg)
            .background(.accentFill, in: .rect(cornerRadius: Radius.primaryButton))
            .opacity(isEnabled ? (configuration.isPressed ? 0.8 : 1) : 0.45)
    }
}

/// Botón secundario: fondo de tarjeta con borde.
struct SecondaryButtonStyle: ButtonStyle {
    @ScaledMetric(relativeTo: .body) private var minHeight: CGFloat = 54

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.bold))
            .multilineTextAlignment(.center)
            .foregroundStyle(.inkPrimary)
            .frame(maxWidth: .infinity, minHeight: minHeight)
            .padding(.horizontal, Spacing.lg)
            .background(.surfaceCard, in: .rect(cornerRadius: Radius.card))
            .overlay {
                RoundedRectangle(cornerRadius: Radius.card)
                    .strokeBorder(.borderInput, lineWidth: 1.5)
            }
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

/// Botón de borrar: crema roja con texto rojo. Solo existe en "Por borrar".
struct DestructiveButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    @ScaledMetric(relativeTo: .headline) private var minHeight: CGFloat = 56

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline.weight(.heavy))
            .multilineTextAlignment(.center)
            .foregroundStyle(.dangerText)
            .frame(maxWidth: .infinity, minHeight: minHeight)
            .padding(.horizontal, Spacing.lg)
            .background(.dangerSoft, in: .rect(cornerRadius: Radius.primaryButton))
            .opacity(isEnabled ? (configuration.isPressed ? 0.8 : 1) : 0.45)
    }
}

extension ButtonStyle where Self == PrimaryButtonStyle {
    static var photosPrimary: PrimaryButtonStyle { PrimaryButtonStyle() }
}

extension ButtonStyle where Self == SecondaryButtonStyle {
    static var photosSecondary: SecondaryButtonStyle { SecondaryButtonStyle() }
}

extension ButtonStyle where Self == DestructiveButtonStyle {
    static var photosDestructive: DestructiveButtonStyle { DestructiveButtonStyle() }
}

/// Botón redondo grande debajo de la tarjeta de Revisar ("Se queda" / "Por borrar"),
/// para quien no quiera deslizar. El ícono y la etiqueta salen de `Decision`.
struct DecisionCircleButton: View {
    let decision: Decision
    let action: () -> Void

    @ScaledMetric(relativeTo: .title) private var size: CGFloat = 72

    var body: some View {
        Button(action: action) {
            Image(systemName: decision.symbol)
                .font(.title.weight(.bold))
                .foregroundStyle(decision.ink)
                .frame(width: size, height: size)
                .background(decision.soft, in: .circle)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(decision.actionLabel)
    }
}
