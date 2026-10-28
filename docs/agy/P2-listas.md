### `PROMPT PARA GEMINI — copiar desde aquí`

**Bloque P2 de AyePhotos iOS: las listas Se quedan y Por borrar, con su visor y el botón de borrar.** El esqueleto ya está hecho y compila. Antes de empezar lee `GEMINI.md` completo (sobre todo las reglas 2 y 3), en `DESIGN.md` "Cuadrícula de fotos", "Visor", "Tarjeta de borrar todas" y "Colors" (el rojo solo donde se borra), y `PRODUCT.md` (reglas 1 a 3). Lee también `Core/AppModel.swift` (`deleteFlagged`), `Core/Decisions/DecisionStore.swift` (`ids`, `count`, `move`, `sendBackToReview`), `Core/Photos/AssetImage.swift`, `Core/Photos/AssetBytes.swift`, `Core/Format/Storage.swift` (`Bytes.format`) y `Design/`.

**Alcance: solo las carpetas `ios/aye-photos/aye-photos/Features/Kept/`, `Features/Flagged/` y una nueva `Features/Shared/`.** Hoy `KeptView.swift` y `FlaggedView.swift` tienen un marcador; reemplázalos y conserva esos dos nombres de vista, que usa `App/MainTabView.swift`. Lo que usan las dos listas (cuadrícula y visor) va en `Features/Shared/`. Otros agentes trabajan al mismo tiempo en `Features/Review/` y `Features/Stats/`: no toques nada fuera de tus tres carpetas.

**1. Cuadrícula compartida (`PhotoGrid`, en `Features/Shared/`).** Recibe una lista de ids, la decisión de la lista (`Decision`) y qué hacer al tocar una foto. `LazyVGrid` de 3 columnas flexibles con 2 pt de separación, celdas cuadradas con `AssetImage(id:, mode: .fill)`, sin radio; con tamaños de accesibilidad, 2 columnas. Cada celda tiene `contextMenu` con las acciones de mover del punto 3 y etiqueta de accesibilidad "Foto del <fecha>" (fecha larga es-MX de `library.creationDate(for:)`) con esas mismas acciones como acciones de accesibilidad. Mover desde la cuadrícula anima la salida de la celda.

**2. Visor compartido (`PhotoViewer`, en `Features/Shared/`).** Se abre con `.fullScreenCover` desde la cuadrícula, en la foto tocada. `TabView` con estilo de páginas (sin puntos) sobre los ids de esa lista, cada página con `AssetImage(id:, mode: .fit)`; deslizar de lado pasa de foto. Arriba, botón "Cerrar" de texto a la izquierda y la fecha de la foto actual en el centro (`.headline`). Abajo, las acciones de la foto actual como botones grandes (punto 3). Al mover o borrar la foto actual, el visor pasa a la siguiente; si la lista se queda vacía, se cierra solo. Los ids salen siempre de `decisions.ids(...)` en vivo, no de una copia, para que el visor no muestre una foto que ya se movió.

**3. Acciones por foto.**
- En Se quedan: "Mover a Por borrar" (`decisions.move(id, to: .flagged)`, botón `.photosSecondary` con ícono `xmark`) y "Regresar a Revisar" (`decisions.sendBackToReview(id)`, botón de texto en `.tint`).
- En Por borrar: "Se queda" (`decisions.move(id, to: .kept)`, botón `.photosPrimary` con ícono corazón), "Regresar a Revisar" (botón de texto) y, solo en el visor, "Borrar esta foto" (`.photosDestructive`), que pide la misma confirmación del punto 5 en singular y luego llama `appModel.deleteFlagged([id])`.
- Ninguna acción de Se quedan borra nada.

**4. `KeptView`.** `NavigationStack` con título grande "Se quedan". Arriba, `.subheadline` `.inkMuted`: "N fotos se quedan" (singular "1 foto se queda"). Después `PhotoGrid` con `decisions.ids(.kept)`. Vacío: `ContentUnavailableView` con ícono `heart`, "Todavía no hay fotos aquí" y "Desliza a la derecha en Revisar las que quieras conservar."

**5. `FlaggedView`.** `NavigationStack` con título grande "Por borrar".
- Arriba de la cuadrícula, la tarjeta de borrar todas (`.softCard()`): "N fotos" en `.title2` heavy y a su lado o debajo el tamaño total en `.title3` heavy `.monospacedDigit()`, calculado con `AssetBytes.total(of:)` en un `.task` que se recalcula cuando cambia la lista (mientras calcula, "Calculando…" en `.inkMuted`; no bloquea la pantalla). Luego el botón `.photosDestructive` "Borrar todas" con ícono `trash`. Debajo, `.footnote` `.inkMuted`: "Se van a Eliminado recientemente de Fotos por 30 días. Ahí puedes recuperarlas."
- Tocar "Borrar todas" abre un `confirmationDialog` con título "¿Borrar N fotos?", mensaje "Liberas aproximadamente <tamaño>. Después iOS te pedirá confirmar." y botón destructivo "Borrar N fotos" (más "Cancelar"). Al confirmar llama `appModel.deleteFlagged()` (sin ids). Mientras corre, el botón muestra un `ProgressView` y la pantalla no acepta otra acción de borrar.
- Resultado `.deleted(count:bytes:)` con count mayor a 0: una hoja (`.sheet`, detente `.medium`) de celebración: ícono `sparkles` en `.accentFill`, "Liberaste <tamaño>" en `.largeTitle` heavy, "Borraste N fotos." y botón `.photosPrimary` "Listo". Resultado `.cancelled`: nada, sin mensaje. Si lanza error: `alert` "No se pudieron borrar" con `error.localizedDescription`.
- Después la cuadrícula `PhotoGrid` con `decisions.ids(.flagged)`.
- Vacío: `ContentUnavailableView` con ícono `trash`, "Nada por borrar" y "Lo que deslices a la izquierda en Revisar llega aquí. Nada se borra hasta que tú lo decidas." Sin tarjeta ni botón.

**6. Reglas del bloque.** Las únicas llamadas a borrar en todo el bloque son `appModel.deleteFlagged()` en "Borrar todas" y `appModel.deleteFlagged([id])` en "Borrar esta foto", las dos dentro de `Features/Flagged/` o del visor en modo Por borrar, y las dos detrás de un `confirmationDialog`. El rojo (`.dangerSoft`, `.dangerText`, `.photosDestructive`) solo aparece en esos dos botones y su confirmación.

**Criterios de aceptación.**
1. Mover una foto de Por borrar a Se queda la quita de una cuadrícula y la pone en la otra al instante, y sube `decisions.stats.rescuedCount`.
2. "Regresar a Revisar" deja la foto sin decisión (vuelve a aparecer en Revisar).
3. En el simulador, "Borrar todas" con 3 fotos, confirmar en la app y luego en iOS: las 3 desaparecen de Fotos (quedan en Eliminado recientemente), sale la hoja con el tamaño y `decisions.stats.deletedCount` sube 3. Si en la confirmación de iOS se toca "No permitir", no pasa nada y las 3 siguen en Por borrar.
4. En el visor de Por borrar, mover la foto actual pasa a la siguiente; mover la última cierra el visor.
5. `grep -rn "deleteFlagged" Features/` solo encuentra resultados en `Features/Flagged/` o `Features/Shared/`; `grep -rn "PHAssetChangeRequest\|PHPhotoLibrary\|library.delete" Features/` no encuentra nada.
6. Previews de las dos listas con fotos (`.appEnvironment(.preview())`), vacías (`.preview(pending: 0, kept: 0, flagged: 0)`), y en `.accessibility3`; preview del visor y de la hoja de celebración.
7. El build de la regla 10 de `GEMINI.md` termina en `BUILD SUCCEEDED` sin advertencias en tus archivos, y `git status` solo muestra cambios dentro de `Features/Kept/`, `Features/Flagged/` y `Features/Shared/`.

Si algo choca con el alcance (un método que no existe en `Core/`, un componente que falta en `Design/`, un error de compilación fuera de tus carpetas), detente y pregunta; no modifiques código fuera de alcance para satisfacerlo. No dejes scripts auxiliares en el repo; si usas uno, bórralo al terminar.

### `FIN DEL PROMPT PARA GEMINI`
