Bloque P9 · rama main · va solo, después de P8 (ya está hecho). Los avisos quedan apagados: no hay servidor todavía.

### PROMPT PARA GEMINI — copiar desde aquí

Eres el ejecutor de este bloque en AyePhotos. Lee primero GEMINI.md y DESIGN.md en la raíz del repo. Los textos van en español de México, impersonales, como una guía escrita (regla 9 de GEMINI.md).

Objetivo: agregar el sistema de avisos remotos (avisos, versión nueva, actualización obligatoria e interruptores de funciones), portando lo que ya funciona en AyeKitchen.

Referencias, solo lectura, nunca modificar. La especificación es "/Volumes/External Disk Sn-001/01-Tech/Code/aye/aye-kitchen/docs/specs-reutilizables/avisos-ajustes-y-ayudas.md", Parte 1 completa. El código de ejemplo está en "/Volumes/External Disk Sn-001/01-Tech/Code/aye/aye-kitchen/ios/": KitchenKit/Sources/KitchenDomain/Remote/ (AppVersion, RemoteConfig, MessagePlanner), aye-kitchen/aye-kitchen/Core/Remote/ (AppConfigService, MessageStore, RemoteFlags, UpdateAvailability), aye-kitchen/aye-kitchen/Features/Shared/RemoteMessageViews.swift, y cómo lo usan aye-kitchen/aye-kitchen/App/RootView.swift y Features/Settings/AboutSection.swift. Aquí no hay paquete aparte: todo vive en la app. El proyecto usa Swift 6 con MainActor por defecto, así que los tipos de datos y funciones puras van marcados como nonisolated. No copies textos, direcciones ni nombres de AyeKitchen.

Alcance cerrado, dentro de ios/aye-photos/aye-photos/:
- Nuevos: Core/AppConfig.swift, archivos dentro de Core/Remote/, Features/Notices/ para las vistas.
- Modificables: App/RootView.swift, App/MainTabView.swift (solo para que un aviso pueda cambiar de pestaña), Features/Review/ReviewView.swift (solo la tarjeta de aviso), Features/Settings/AboutSection.swift (solo la fila de estado de actualización). En este bloque tienes permiso para tocar Core y App solo en lo listado.
No toques project.pbxproj ni PrivacyInfo.xcprivacy.

Valores de esta app: identificador "aye-photos". Dirección del servidor vacía (nil). Llaves públicas: ninguna. Dominios permitidos: ayeapps.com, www.ayeapps.com, config.ayeapps.com, apps.apple.com, itunes.apple.com. Rutas internas: review, kept, flagged, stats, settings, whats-new. Enlace de la tienda: todavía no existe (nil).

Requisitos:
1. Todo lo de la Parte 1 de la especificación, de 1.2 a 1.6.
2. Más estricto que la referencia: si no hay dirección o no hay llaves públicas, no se hace ninguna petición ni se usa copia guardada. Con llaves, una respuesta o copia sin firma válida se descarta.
3. Sin enlace de tienda en la configuración ni en la app, el botón "Actualizar" no aparece; la actualización obligatoria nunca se muestra sin un enlace para actualizar.
4. La tarjeta va en Revisar, arriba de la pila, compacta y con botón de cerrar si se puede; también visible cuando Revisar está vacío. Como la foto es lo principal, muestra solo una tarjeta a la vez.
5. Hojas: una sola función en RootView decide cuál sale, nunca dos a la vez (incluida la de Novedades que ya existe), solo con las pestañas a la vista y sin otra hoja abierta por la app al arrancar. Prioridad: aviso crítico, versión nueva, Novedades, aviso normal.
6. Fila de estado en Acerca de: "La app está al día", "Hay una versión nueva" con botón "Actualizar", o "No se pudo revisar". Mientras no haya servidor configurado, la fila no aparece.
7. Modo de depuración (solo DEBUG) con una configuración de ejemplo embebida con textos de AyePhotos, activado con la llave de preferencias "debug.remoteFixture". Los previews de las vistas nuevas compilan también en Release: no uses en ellos nada que solo exista en DEBUG.

No compiles: Claude compila Debug y Release al auditar. Revisa con cuidado que cada tipo, color y estilo que uses exista en AyePhotos.

Criterios de aceptación: con la configuración por omisión la app se ve y se comporta exactamente igual que antes y no hace ninguna petición de red.

Si algo choca con el alcance, detente y pregunta en lugar de cambiar otro código. No dejes scripts auxiliares. No hagas commit. Termina con un resumen corto y lo que no pudiste verificar.

### FIN DEL PROMPT PARA GEMINI
