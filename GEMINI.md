# Reglas del proyecto AyePhotos

Limpiar la fototeca del iPhone deslizando: derecha se queda, izquierda va a Por borrar. Parte del ecosistema Aye. App solo iOS, sin backend.

## Estructura

| Carpeta | Qué hay | Quién la mantiene |
|---|---|---|
| `ios/aye-photos/aye-photos/App/` | Entrada, entorno, `RootView` (permiso), `MainTabView` (4 pestañas) | Claude |
| `ios/aye-photos/aye-photos/Core/` | `PhotoLibrary` (fototeca), `DecisionStore` (decisiones y estadísticas), `AppModel` (une todo y borra), `AssetImage`, `AssetBytes`, `DeviceStorage`, `Bytes` | Claude |
| `ios/aye-photos/aye-photos/Design/` | Tokens, botones, `Chip`, `DecisionChip`, `DecisionCircleButton`, `softCard`, `RowGroup`, `ErrorStateView` | Claude |
| `ios/aye-photos/aye-photos/Features/<Sección>/` | Las pantallas | Gemini, por bloque (`docs/agy/P…`) |

SwiftUI, Swift 6, iOS 18+, MainActor por defecto, `@Observable`. Los archivos nuevos dentro de `aye-photos/` entran solos al target.

## Reglas que no se rompen

1. **El esqueleto no se reescribe.** `App/`, `Core/` y `Design/` los mantiene Claude. Si necesitas algo ahí (un método nuevo, un campo, un componente), detente y pregunta. Tu trabajo vive en `Features/<Sección>/`.
2. **Solo se borra con `AppModel.deleteFlagged(_:)`.** Nunca llames a `PhotoLibrary.delete`, a `PHPhotoLibrary` ni a `PHAssetChangeRequest` desde una pantalla. Nada se borra al deslizar. El único botón que borra vive en Por borrar.
3. **Decisiones solo por `DecisionStore`:** `swipe(_:as:)` en Revisar (cuenta en estadísticas y se puede deshacer), `undoLastSwipe()`, `move(_:to:)` y `sendBackToReview(_:)` en las listas. No guardes decisiones en otro lado (`UserDefaults`, `@AppStorage`, archivos propios).
4. **Las pantallas trabajan con ids** (`String`, el `localIdentifier`), nunca con `PHAsset`. Las fotos se dibujan con `AssetImage(id:mode:)`. Los datos de cada foto salen de `PhotoLibrary` (`creationDate(for:)`, `isFavorite(_:)`, `isScreenshot(_:)`). Tamaños con `AssetBytes.sizes(of:)` / `total(of:)` (es lento: corre en `.task`, nunca en `body`) y siempre se muestran con `Bytes.format(_:)`.
5. **Entorno:** `@Environment(AppModel.self)`, `@Environment(PhotoLibrary.self)` y `@Environment(DecisionStore.self)` ya están inyectados en la raíz. No crees otra instancia de ninguno.
6. **Solo componentes y tokens del diseño** (`DESIGN.md`). Colores con los símbolos de Assets (`.accentFill`, `.accentInk`, `.inkPrimary`, `.inkMuted`, `.accentSoft`, `.successSoft`, `.successText`, `.warningSoft`, `.warningText`, `.dangerSoft`, `.dangerText`, `.canvasBackground`, `.surfaceCard`…) y `.tint`; para lo de una decisión, `decision.soft` / `decision.ink`. Nunca `Color(red:…)`, hex, `.red`, `.green`, `.orange` ni `.white`/`.black` sueltos. Espacios y radios con `Spacing` y `Radius`. Botones con `.photosPrimary`, `.photosSecondary`, `.photosDestructive` y `DecisionCircleButton`.
7. **Controles nativos:** `NavigationStack` con título grande en cada pestaña, `.sheet` / `.fullScreenCover`, `confirmationDialog`, `contextMenu`, `ContentUnavailableView` para vacíos. Nada de botones flotantes ni barras de pestañas propias.
8. **Letra grande obligatoria.** Solo estilos de Dynamic Type (`.font(.headline)`, `.body`…), nunca `.font(.system(size:))`. Medidas que deban crecer con el texto, con `@ScaledMetric`. Con `dynamicTypeSize.isAccessibilitySize`, lo que va lado a lado pasa a ir uno debajo del otro. Respeta `accessibilityReduceMotion`. Toda acción que se hace con un gesto también existe como botón o acción de accesibilidad.
9. **Textos en español de México, impersonales, como una guía escrita:** sin hablarle a la persona (nada de tú, tus, te) y sin que la app hable en primera persona. "Deslizar para decidir", no "Desliza para decidir"; "Las fotos nunca salen del teléfono", no "Tus fotos nunca salen de tu teléfono". Cortos y claros. Sin emojis.
10. **Verificación antes de terminar**, desde `ios/aye-photos/`: `xcodebuild -project aye-photos.xcodeproj -scheme aye-photos -destination 'generic/platform=iOS Simulator' build` termina en `BUILD SUCCEEDED` sin advertencias en tus archivos, y también en Release (lo que usa Archive para TestFlight): `xcodebuild -project aye-photos.xcodeproj -scheme aye-photos -configuration Release -destination 'generic/platform=iOS' CODE_SIGNING_ALLOWED=NO build`. Los `#Preview` se compilan también en Release: no uses en ellos nada que solo exista en `#if DEBUG`. No toques `project.pbxproj`.
11. **Previews:** cada pantalla nueva tiene un `#Preview` con `.appEnvironment(.preview())` (fotos inventadas, sin fototeca) y otro con `.dynamicTypeSize(.accessibility3)`. Hay estados vacíos con `AppModel.preview(pending: 0, kept: 0, flagged: 0)`.
12. **No dejes scripts auxiliares** (`fix_*.py`, `update_*.sh`…) en el repo; si usas uno, bórralo al terminar.
13. **Alcance cerrado.** Si algo choca con el alcance (el build, un tipo, un método que no existe en `Core/`), detente y pregunta; no modifiques código fuera de tu carpeta para satisfacerlo.
