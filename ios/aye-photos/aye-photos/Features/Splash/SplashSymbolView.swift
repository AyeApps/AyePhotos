import SwiftUI

/// Símbolo de AyePhotos: dos tarjetas en abanico con un corazón en medio sobre un brillo suave.
/// Se usa animado en `SplashView` y estático en el paso 1 de `OnboardingView`.
struct SplashSymbolView: View {
    /// Cerrado: las tarjetas van apiladas y el corazón no se ve.
    var isOpen: Bool = true
    var heartScale: CGFloat = 1.0

    @ScaledMetric(relativeTo: .body) private var cardWidth: CGFloat = 92
    @ScaledMetric(relativeTo: .body) private var cardHeight: CGFloat = 120
    @ScaledMetric(relativeTo: .body) private var glowSize: CGFloat = 84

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
                .rotationEffect(.degrees(isOpen ? 12 : 0))
                .offset(x: isOpen ? 24 : 0)

            // Brillo y corazón sobre las dos tarjetas
            ZStack {
                Circle()
                    .fill(.loveSoft)
                    .frame(width: glowSize, height: glowSize)
                    .opacity(0.85)

                Image(systemName: "heart.fill")
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(.love)
            }
            .scaleEffect(isOpen ? heartScale : 0.4)
            .opacity(isOpen ? 1 : 0)
        }
        .frame(width: cardWidth + 60, height: cardHeight + 20)
    }
}

#Preview {
    SplashSymbolView()
        .padding()
        .background(.canvasBackground)
}
