Bloque P10 · rama main · va solo, después de P9 (ya está hecho). Textos aprobados por el usuario el 2026-12-09; la reseña se pide a los 5 deslizamientos por decisión suya.

### PROMPT PARA GEMINI — copiar desde aquí

Eres el ejecutor de este bloque en AyePhotos. Lee primero GEMINI.md y DESIGN.md en la raíz del repo. Los textos van en español de México, impersonales, como una guía escrita (regla 9 de GEMINI.md).

Objetivo: agregar las ayudas: consejos en contexto con TipKit, tarjeta de primeros pasos, botones en pantallas vacías y petición de reseña.

Referencias, solo lectura, nunca modificar. La especificación es "/Volumes/External Disk Sn-001/01-Tech/Code/aye/aye-kitchen/docs/specs-reutilizables/avisos-ajustes-y-ayudas.md", Parte 3. Código de ejemplo en "/Volumes/External Disk Sn-001/01-Tech/Code/aye/aye-kitchen/ios/aye-kitchen/aye-kitchen/": Core/Tips/KitchenTips.swift, Core/Tips/FirstSteps.swift, Core/Support/ReviewPrompt.swift, y cómo se usan (busca TipKit, "Volver a ver los consejos" y requestReview). No copies textos de AyeKitchen.

Alcance cerrado, dentro de ios/aye-photos/aye-photos/:
- Nuevos: Core/Tips/PhotoTips.swift, Core/Tips/FirstSteps.swift, Core/Support/ReviewPrompt.swift, Features/Stats/FirstStepsCard.swift.
- Modificables: App/AyePhotosApp.swift, Features/Review/ReviewView.swift, Features/Kept/KeptView.swift, Features/Flagged/FlaggedView.swift, Features/Stats/StatsView.swift, Features/Settings/SettingsView.swift. En este bloque tienes permiso para tocar Core y App solo en lo listado.
No toques project.pbxproj ni PrivacyInfo.xcprivacy.

Ya existe: para cambiar de pestaña desde una pantalla se asigna la ruta ("review", "flagged") a la propiedad pending de RemoteRoutes.shared; MainTabView la atiende. Los contadores están en DecisionStore (stats.swipeCount, stats.flaggedSwipes, stats.cleanupCount). Los previews usan appEnvironment con AppModel.preview().

Consejos (todos en un solo archivo, máximo uno visible por pantalla, cerrado una vez no vuelve):
1. Revisar, globo sobre el botón Deshacer. Aparece cuando ya hubo al menos un deslizamiento y hay algo que deshacer; deja de salir al usar Deshacer. Título "Deshacer", mensaje "El último deslizamiento se puede revertir aquí."
2. Se quedan, en línea, cuando hay fotos; deja de salir al usar una acción del menú o del visor. Título "Más opciones", mensaje "Al mantener presionada una foto, se puede mover sin abrirla." Si para detectar el uso necesitaras tocar PhotoGrid o PhotoViewer, no lo hagas: basta con que se pueda cerrar o que deje de salir al abrir una foto.
3. Por borrar, en línea, cuando hay fotos; deja de salir al abrir una foto. Título "Última revisión", mensaje "Al tocar una foto se ve en grande, antes de borrarla."

Primeros pasos: tarjeta arriba en Estadísticas con título "Primeros pasos" y tres pasos que se marcan solos con los datos reales: "Revisar 10 fotos" (10 deslizamientos, lleva a Revisar), "Marcar una foto para borrar" (al menos un deslizamiento a la izquierda, lleva a Revisar), "Hacer la primera limpieza" (al menos una limpieza, lleva a Por borrar). Se puede cerrar y desaparece al completar todo.

Pantallas vacías: las de Se quedan y Por borrar ganan un botón "Ir a Revisar".

Ajustes: en la sección Ayuda, "Volver a ver los consejos". Reinicia los consejos en el siguiente arranque (TipKit solo se puede reiniciar antes de configurarse) y lo avisa con una alerta que dice que aparecerán la próxima vez que se abra la app.

Reseña: una sola vez en la vida de la instalación. Cuando en Revisar un deslizamiento deja el total en 5 o más y todavía no se ha pedido, espera 1.5 segundos y usa la petición nativa requestReview del entorno. Se marca como pedida en ese momento. No se pide si en ese momento hay una hoja abierta, ni al abrir la app, ni al deshacer. El tutorial no cuenta.

No compiles: Claude compila Debug y Release al auditar. Revisa con cuidado que cada tipo, color y estilo que uses exista en AyePhotos. El proyecto usa Swift 6 con MainActor por defecto. Los previews compilan también en Release y no deben depender de que TipKit esté configurado.

Si algo choca con el alcance, detente y pregunta en lugar de cambiar otro código. No dejes scripts auxiliares. No hagas commit. Termina con un resumen corto y lo que no pudiste verificar.

### FIN DEL PROMPT PARA GEMINI
