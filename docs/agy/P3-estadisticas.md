### `PROMPT PARA GEMINI — copiar desde aquí`

**Bloque P3 de AyePhotos iOS: Estadísticas.** El esqueleto ya está hecho y compila. Antes de empezar lee `GEMINI.md` completo, en `DESIGN.md` "Estadísticas", "Colors" y "Typography", y en `PRODUCT.md` "Estadísticas que se muestran". Lee también `Core/AppModel.swift` (`pendingCount`, `reviewedFraction`), `Core/Decisions/DecisionStore.swift` (`stats`, `count`, `swipesToday`, `streakDays`), `Core/Photos/AssetBytes.swift`, `Core/Format/Storage.swift` (`DeviceStorage.current()`, `Bytes.format`, `Bytes.Equivalent`) y `Design/` (`softCard`, `sectionTitleStyle`, `RowGroup`, `Chip`).

**Alcance: solo la carpeta `ios/aye-photos/aye-photos/Features/Stats/`.** Hoy tiene `StatsView.swift` con un marcador; reemplázalo y conserva el nombre `StatsView`, que usa `App/MainTabView.swift`. Otros agentes trabajan al mismo tiempo en `Features/Review/`, `Features/Kept/`, `Features/Flagged/` y `Features/Shared/`: no toques nada fuera de `Features/Stats/`.

**1. Modelo (`StatsModel`, `@Observable`, en la misma carpeta).** Lo que sale de `decisions` y `appModel` se lee en vivo. Lo lento se calcula en un `.task` al aparecer la pantalla y se recalcula con `.refreshable` y cuando cambia `library.revision`: el tamaño de las fotos pendientes (`AssetBytes.total(of:)` con todos los ids pendientes, es decir `library.allIDs` sin decisión), el tamaño de Por borrar (`AssetBytes.total(of: decisions.ids(.flagged))`) y `DeviceStorage.current()`. Mientras calcula, esos números muestran "Calculando…" en `.inkMuted` y el resto de la pantalla ya se ve. Si cambia la revisión mientras calcula, se cancela el cálculo viejo.

**2. Tarjeta protagonista (`.softCard()`, la única crema de la pantalla).** "Liberaste" en `.subheadline` heavy `.accentTextDeep`; debajo `Bytes.format(stats.deletedBytes)` en `.largeTitle` heavy `.monospacedDigit()`; debajo una equivalencia divertida en `.callout` `.inkOnSoft`, eligiendo el primer caso de `Bytes.Equivalent` cuyo `count(in:)` sea al menos 1, en este orden: minutos de video 4K ("Es como 4 minutos de video en 4K"), apps ("Es como 12 apps"), canciones ("Es como 460 canciones"); con singular cuando sea 1. Si `deletedBytes` es 0: "Todavía no liberas espacio" y "Cuando borres lo de Por borrar, aquí verás cuánto te ahorraste."

**3. Sección "Tu teléfono"** (`.sectionTitleStyle()`). Una barra horizontal de 14 pt de alto escalable, radio píldora: fondo `.neutralSoft` y la parte usada en `.accentFill`, proporcional a `usedFraction`. Debajo, en dos textos (lado a lado, apilados con letra de accesibilidad): "Usado <tamaño>" y "Libre <tamaño>" (`.subheadline`, el libre en heavy). Si `DeviceStorage.current()` es nil, la sección se oculta. Debajo de la barra un `RowGroup` con dos filas: "Fotos por revisar" con el tamaño de pendientes y "En Por borrar ahora" con el tamaño de Por borrar (este con `Chip("Puedes liberarlo", tone: .flagged)` si es mayor a 0).

**4. Sección "Lo que llevas"** (`.sectionTitleStyle()`, `RowGroup`). Cada fila: ícono SF Symbol en un cuadro de 32 pt escalable con fondo crema del tono (`.successSoft`, `.warningSoft`, `.dangerSoft`, `.accentSoft` o `.neutralSoft`) y el ícono en su tinta, el texto en `.body`, y el número a la derecha en `.headline` heavy `.monospacedDigit()` (con separador de miles es-MX). Con letra de accesibilidad el número va debajo del texto. Filas, en este orden:
- "Fotos eliminadas" — `stats.deletedCount` — `trash` en tono peligro.
- "Fotos que se quedan" — `decisions.count(.kept)` — `heart.fill` en tono éxito.
- "Fotos en Por borrar" — `decisions.count(.flagged)` — `xmark` en tono advertencia.
- "Rescatadas de Por borrar" — `stats.rescuedCount` — `lifepreserver` en tono éxito.
- "Te faltan por revisar" — `appModel.pendingCount` — `rectangle.stack` en tono neutro.
- "Revisado" — `reviewedFraction` como porcentaje entero ("37 %") — `chart.pie` en tono acento.

**5. Sección "Datos curiosos"** (`.sectionTitleStyle()`, `RowGroup`, mismas filas). Solo las que tengan dato:
- "Swipes en total" — `stats.swipeCount` — `hand.draw`.
- "Swipes hoy" — `decisions.swipesToday` — `sun.max`.
- "Racha" — `decisions.streakDays` días ("3 días", "1 día") — `flame`. Se oculta si es 0.
- "Tu limpieza más grande" — `Bytes.format(stats.biggestCleanupBytes)` — `sparkles`. Se oculta si es 0.
- "Te quedas con" — porcentaje de `keptSwipes` sobre `swipeCount` ("Te quedas con 61 % de lo que ves") — `heart.text.square`. Se oculta si no hay swipes.
- "Limpiando desde" — `stats.firstSwipeAt` en fecha larga es-MX — `calendar`. Se oculta si es nil.

**6. Navegación.** `NavigationStack` con título grande "Estadísticas", `ScrollView` con márgenes de 20 pt y 26–28 pt entre secciones, `.refreshable` que recalcula lo del punto 1. Nada de cuadrículas de cuatro números grandes tipo tablero.

**Criterios de aceptación.**
1. Con `.preview()` la tarjeta dice "Liberaste 1.84 GB" (o como lo escriba `Bytes.format`) con su equivalencia de video 4K, y las filas muestran 297 eliminadas, 8 se quedan, 6 en Por borrar, 12 rescatadas.
2. Con `LifetimeStats()` vacío la tarjeta muestra el texto de "Todavía no liberas espacio" y se ocultan Racha, Limpieza más grande, Te quedas con y Limpiando desde.
3. Ningún cálculo de `AssetBytes` corre dentro de `body`; solo en `.task` / `.refreshable`.
4. Todos los tamaños salen de `Bytes.format` (`grep -rn "ByteCountFormatter\|1024\|1_000_000" Features/Stats/` no encuentra nada).
5. Previews con datos (`.appEnvironment(.preview())`), sin datos (`.preview(pending: 0, kept: 0, flagged: 0, stats: LifetimeStats())`) y en `.accessibility3`.
6. El build de la regla 10 de `GEMINI.md` termina en `BUILD SUCCEEDED` sin advertencias en tus archivos, y `git status` solo muestra cambios dentro de `ios/aye-photos/aye-photos/Features/Stats/`.

Si algo choca con el alcance (un método o dato que no existe en `Core/`, un componente que falta en `Design/`, un error de compilación fuera de tu carpeta), detente y pregunta; no modifiques código fuera de alcance para satisfacerlo. No dejes scripts auxiliares en el repo; si usas uno, bórralo al terminar.

### `FIN DEL PROMPT PARA GEMINI`
