### `PROMPT PARA GEMINI — copiar desde aquí`

**Bloque P1 de AyePhotos iOS: Revisar (el swipe).** El esqueleto ya está hecho y compila. Antes de empezar lee `GEMINI.md` completo, en `DESIGN.md` las secciones "Tarjeta de Revisar", "Colors" y "Motion", y `PRODUCT.md` (regla 1: nada se borra al deslizar). Lee también `Core/AppModel.swift`, `Core/Decisions/DecisionStore.swift`, `Core/Photos/AssetImage.swift` y `Design/Buttons.swift` y `Design/Chip.swift` para usar lo que ya existe.

**Alcance: solo la carpeta `ios/aye-photos/aye-photos/Features/Review/`.** Hoy tiene `ReviewView.swift` con un marcador. Reemplázalo. Puedes crear más archivos dentro de esa carpeta (por ejemplo la tarjeta en su propio archivo). Otros agentes trabajan al mismo tiempo en `Features/Kept/`, `Features/Flagged/` y `Features/Stats/`: no toques nada fuera de `Features/Review/`.

**1. Modelo de la pantalla (`ReviewModel`, `@Observable`, en la misma carpeta).** Recibe el `AppModel` del entorno. Mantiene la "pila": los siguientes ids pendientes, pidiendo `appModel.pendingIDs(limit: 12)`. La pila se recalcula cuando cambia `library.revision` (la fototeca cambió), cuando se deshace un swipe y cuando quedan menos de 4 tarjetas. La primera tarjeta es la de arriba. Precarga las imágenes de las siguientes 6 con `ImageLoader.prefetch` (los `PHAsset` salen de `library.asset(for:)`; es la única excepción a "solo ids" y vive solo dentro del modelo) y detiene la precarga de las que ya salieron.

**2. Decidir.** Deslizar a la derecha o tocar el botón del corazón llama `decisions.swipe(id, as: .kept)`; a la izquierda o el botón ✕, `decisions.swipe(id, as: .flagged)`. Nunca borra nada ni llama a nada de borrar.

**3. Deshacer.** En la barra de navegación, a la izquierda, un botón de texto "Deshacer" con ícono `arrow.uturn.backward`, deshabilitado si `decisions.canUndo` es falso. Llama `decisions.undoLastSwipe()` y la foto devuelta vuelve a ser la tarjeta de arriba (entra con una animación corta desde el lado por el que salió, o desvanecida con Reducir movimiento).

**4. La tarjeta** (componente firma de `DESIGN.md`). `AssetImage(id:, mode: .fill)` llenando una tarjeta de radio 24 con márgenes de 20 pt, alto disponible menos la fila de botones. Franja inferior con material del sistema (`.regularMaterial`) con la fecha de `library.creationDate(for:)` en formato largo es-MX ("12 de marzo de 2024", `.headline`) y, si aplica, `Chip("Favorita", tone: .kept, systemImage: "star.fill")` o `Chip("Captura de pantalla", tone: .neutral, systemImage: "camera.viewfinder")` (`isFavorite`, `isScreenshot`). Sombra suave única de `DESIGN.md`. Detrás, las 2 siguientes tarjetas asomándose (escala 0.95 y 0.90, desplazadas hacia abajo unos puntos); al arrastrar la de arriba, la siguiente crece un poco hacia escala 1 según la distancia.

**5. El gesto.** `DragGesture` sobre la tarjeta de arriba: la tarjeta sigue al dedo, gira proporcional al desplazamiento horizontal (máx. 12°). Umbral: 110 pt horizontales, o una velocidad horizontal alta (predicción del gesto más allá de 300 pt). Al cruzarlo aparece el sello: `DecisionChip` en tamaño `.title3` con la decisión correspondiente, en la esquina superior contraria al movimiento, opacidad según la distancia. Al soltar después del umbral la tarjeta sale volando hacia ese lado (resorte), y al terminar se registra la decisión; si no llega al umbral, regresa al centro con resorte. Háptico con `.sensoryFeedback`: `.selection` al cruzar el umbral y `.impact` al decidir. Mientras una tarjeta va saliendo no se acepta otro gesto ni botón (evita decidir dos veces la misma foto). Con `accessibilityReduceMotion`: sin giro ni vuelo; la tarjeta se desvanece.

**6. Botones.** Debajo de la tarjeta una fila: `DecisionCircleButton(decision: .flagged)` a la izquierda, `DecisionCircleButton(decision: .kept)` a la derecha, y en medio "Te faltan N" (`.subheadline` heavy, `.inkMuted`, N = `appModel.pendingCount` con separador de miles es-MX). Tocar un botón hace la misma animación de salida que el gesto. Con tamaños de accesibilidad los botones siguen en fila pero el texto va arriba de ellos.

**7. Accesibilidad.** La tarjeta tiene etiqueta "Foto del <fecha>" y dos acciones de accesibilidad: "Se queda" y "Por borrar", que deciden igual que los botones.

**8. Estados.**
- Sin pendientes: `ContentUnavailableView` con ícono `checkmark.seal`, título "Revisaste todo" y texto "Cuando tomes más fotos aparecerán aquí." Si hay algo en Por borrar, debajo un texto "Tienes N fotos en Por borrar." (no navega; el badge de la pestaña ya lo muestra).
- Si `library.access == .limited`: una fila arriba, `.footnote` `.inkMuted`: "Solo ves las fotos que elegiste compartir." No bloquea.
- La primera vez (si `decisions.stats.swipeCount == 0`) una línea de ayuda sobre la tarjeta: "Derecha se queda. Izquierda va a Por borrar." que desaparece tras el primer swipe.

**9. Navegación.** `NavigationStack` con título grande "Revisar" (o inline si el alto no alcanza; tu decisión, pero la tarjeta debe ser la protagonista).

**Criterios de aceptación.**
1. En el simulador, con fotos, deslizar 5 a la derecha y 5 a la izquierda deja 5 en `decisions.ids(.kept)` y 5 en `decisions.ids(.flagged)`, y ninguna foto se borra de la app Fotos.
2. "Deshacer" tres veces regresa las últimas tres fotos a la pila, en orden inverso, y los contadores de `decisions.stats` bajan.
3. Un swipe corto que no cruza el umbral regresa la tarjeta al centro y no decide nada.
4. Tocar dos veces muy rápido el botón del corazón decide una sola foto por toque, nunca la misma dos veces.
5. `grep -rn "delete\|PHAssetChangeRequest\|PHPhotoLibrary" Features/Review/` no encuentra nada.
6. Previews: con fotos (`.appEnvironment(.preview())`), sin pendientes (`.preview(pending: 0)`) y en `.accessibility3`.
7. El build de la regla 10 de `GEMINI.md` termina en `BUILD SUCCEEDED` sin advertencias en tus archivos, y `git status` solo muestra cambios dentro de `ios/aye-photos/aye-photos/Features/Review/`.

Si algo choca con el alcance (un método que no existe en `Core/`, un componente que falta en `Design/`, un error de compilación fuera de tu carpeta), detente y pregunta; no modifiques código fuera de alcance para satisfacerlo. No dejes scripts auxiliares en el repo; si usas uno, bórralo al terminar.

### `FIN DEL PROMPT PARA GEMINI`
