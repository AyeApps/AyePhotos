import SwiftUI

/// Símbolo de AyePhotos: dos tarjetas en abanico; la de adelante lleva una foto, como el ícono.
/// Se usa animado en `SplashView` y estático en el paso 1 de `OnboardingView`.
struct SplashSymbolView: View {
    /// Cerrado: las tarjetas van apiladas.
    var isOpen: Bool = true

    @ScaledMetric(relativeTo: .body) private var cardWidth: CGFloat = 92
    @ScaledMetric(relativeTo: .body) private var cardHeight: CGFloat = 120

    var body: some View {
        ZStack {
            // Tarjeta de atrás
            RoundedRectangle(cornerRadius: 22)
                .fill(.accentSoftStrong)
                .frame(width: cardWidth, height: cardHeight)
                .rotationEffect(.degrees(isOpen ? -12 : 0))
                .offset(x: isOpen ? -24 : 0)

            // Tarjeta de adelante
            RoundedRectangle(cornerRadius: 22)
                .fill(.accentFill)
                .frame(width: cardWidth, height: cardHeight)
                .overlay {
                    Image(systemName: "photo")
                        .font(.largeTitle.weight(.bold))
                        .foregroundStyle(.accentInk)
                }
                .rotationEffect(.degrees(isOpen ? 12 : 0))
                .offset(x: isOpen ? 24 : 0)
        }
        .frame(width: cardWidth + 60, height: cardHeight + 20)
    }
}

#Preview {
    SplashSymbolView()
        .padding()
        .background(.canvasBackground)
}
