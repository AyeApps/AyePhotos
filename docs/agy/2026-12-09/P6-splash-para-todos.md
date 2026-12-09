Bloque P6 · rama main · en paralelo con P5 (alcances separados) · Claude ya actualizó PRODUCT.md.

### PROMPT PARA GEMINI — copiar desde aquí

Eres el ejecutor de este bloque en AyePhotos. Lee primero GEMINI.md, DESIGN.md y PRODUCT.md en la raíz del repo y cúmplelos.

Objetivo: la app se va a publicar gratis en la App Store para cualquier persona. El splash tiene una dedicatoria personal que hay que quitar, y además dura demasiado.

Alcance cerrado. Solo puedes modificar:
- ios/aye-photos/aye-photos/Features/Splash/SplashView.swift
- ios/aye-photos/aye-photos/Features/Splash/SplashSymbolView.swift

Ya existe y no se cambia: RootView muestra SplashView y le pasa la acción de terminar; la firma de SplashView (solo la acción de terminar) se mantiene. OnboardingView usa SplashSymbolView sin argumentos en su paso 1; ese uso debe seguir funcionando y viéndose igual.

Requisitos:
1. Quita toda la dedicatoria: el texto visible, la etiqueta de accesibilidad y los comentarios que la mencionen.
2. El texto pasa a ser "AyePhotos" como título y debajo, más pequeño y en el color de texto secundario, "Limpia tus fotos deslizando". La etiqueta de accesibilidad dice lo mismo.
3. El splash completo dura como máximo 0.9 segundos con animación y 0.6 segundos con Reducir movimiento. Se sigue pudiendo saltar con un toque y la acción de terminar se llama una sola vez.
4. Simplifica la animación para que sea ligera: una sola entrada en la que las dos tarjetas se abren en abanico y aparece el corazón con un solo latido, y el texto entra con un fundido. Nada de animadores con muchas pistas de fotogramas clave; usa animaciones de resorte normales de SwiftUI. Elimina el código que quede sin uso. Como máximo una vibración ligera.
5. Si la tarea que espera para terminar se cancela, no debe llamar a la acción de terminar antes de tiempo.
6. Mantén los tres previews (claro, oscuro, letra grande).

No compiles: Claude compila Debug y Release al auditar. Revisa con cuidado que los tipos y nombres existan.

Criterios de aceptación: los puntos 1 a 6; solo colores, espacios y tipografías del diseño; textos en español de México, sin emojis.

Si algo choca con el alcance, detente y pregunta en lugar de cambiar código fuera del alcance. No dejes scripts auxiliares; si creas alguno, bórralo. No reviertas cambios que veas en archivos fuera de tu alcance: otro agente está trabajando al mismo tiempo. No hagas commit.

Termina con un resumen corto: qué cambiaste en cada archivo y qué no pudiste verificar.

### FIN DEL PROMPT PARA GEMINI
