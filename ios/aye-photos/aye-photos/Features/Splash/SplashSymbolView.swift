import SwiftUI

/// Símbolo de AyePhotos: dos tarjetas en abanico con un corazón en medio sobre un brillo suave.
/// Se usa animado en `SplashView` y estático en el paso 1 de `OnboardingView`.
struct SplashSymbolView: View {
    var cardsScale: CGFloat = 1.0
    var backCardAngle: Angle = .degrees(-12)
    var backCardOffsetX: CGFloat = -24
    var frontCardAngle: Angle = .degrees(12)
    var frontCardOffsetX: CGFloat = 24
    var heartScale: CGFloat = 1.0
    var glowScale: CGFloat = 1.0
    var glowOpacity: Double = 0.85

    @ScaledMetric(relativeTo: .body) private var cardWidth: CGFloat = 92
    @ScaledMetric(relativeTo: .body) private var cardHeight: CGFloat = 120
    @ScaledMetric(relativeTo: .body) private var glowSize: CGFloat = 72

    var body: some View {
        ZStack {
            // Tarjeta de atrás
            RoundedRectangle(cornerRadius: 22)
                .fill(.accentSoftStrong)
                .frame(width: cardWidth, height: cardHeight)
                .rotationEffect(backCardAngle)
                .offset(x: backCardOffsetX)

            // Brillo y corazón entre las tarjetas
            ZStack {
                Circle()
                    .fill(.loveSoft)
                    .frame(width: glowSize, height: glowSize)
                    .scaleEffect(glowScale)
                    .opacity(glowOpacity)

                Image(systemName: "heart.fill")
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(.love)
                    .scaleEffect(heartScale)
            }

            // Tarjeta de adelante
            RoundedRectangle(cornerRadius: 22)
                .fill(.accentFill)
                .frame(width: cardWidth, height: cardHeight)
                .rotationEffect(frontCardAngle)
                .offset(x: frontCardOffsetX)
        }
        .scaleEffect(cardsScale)
        .frame(width: cardWidth + 60, height: cardHeight + 20)
    }
}

#Preview {
    SplashSymbolView()
        .padding()
        .background(.canvasBackground)
}
