Bloque P8 · rama main · va solo. Después vienen P9 (avisos remotos) y P10 (ayudas).

### PROMPT PARA GEMINI — copiar desde aquí

Eres el ejecutor de este bloque en AyePhotos. Lee primero GEMINI.md y DESIGN.md en la raíz del repo. Los textos van en español de México, impersonales, como una guía escrita (regla 9 de GEMINI.md).

Objetivo: agregar Ajustes (soporte por correo, privacidad, tema, acerca de y hoja de Novedades), portando lo que ya funciona en AyeKitchen.

Referencias, solo lectura, nunca modificar. La especificación es "/Volumes/External Disk Sn-001/01-Tech/Code/aye/aye-kitchen/docs/specs-reutilizables/avisos-ajustes-y-ayudas.md", solo la Parte 2. El código de ejemplo está en "/Volumes/External Disk Sn-001/01-Tech/Code/aye/aye-kitchen/ios/aye-kitchen/aye-kitchen/": Core/Support/SupportMail.swift, Core/Support/AppTheme.swift, Core/Support/AppInfo.swift, Core/WhatsNew/WhatsNewStore.swift, Core/WhatsNew/WhatsNew.json, Features/Shared/WhatsNewView.swift, Features/Settings/AboutSection.swift, Features/Settings/SettingsView.swift (soporte, privacidad y tema) y App/RootView.swift (cuándo se aplica el tema y cuándo sale Novedades). Pórtalo usando los tipos, componentes y colores de AyePhotos, no los de AyeKitchen. No hay paquete KitchenDomain aquí.

Alcance cerrado, dentro de ios/aye-photos/aye-photos/:
- Nuevos: Core/Support/AppInfo.swift, Core/Support/AppTheme.swift, Core/Support/SupportMail.swift, Core/WhatsNew/WhatsNewStore.swift, Core/WhatsNew/WhatsNew.json, Features/Settings/SettingsView.swift, Features/Settings/AboutSection.swift, Features/Settings/WhatsNewView.swift.
- Modificables: App/RootView.swift y Features/Review/ReviewView.swift. En este bloque tienes permiso para tocar Core y App solo en lo listado aquí.
Los archivos nuevos entran solos al target; no toques project.pbxproj ni PrivacyInfo.xcprivacy.

Requisitos:
1. Entrada: un botón de engrane en la esquina superior derecha de Revisar, con etiqueta de accesibilidad "Ajustes", abre Ajustes en una hoja con NavigationStack, título "Ajustes" y botón "Listo". El botón existe también cuando Revisar está vacío.
2. Secciones, en este orden: Apariencia, Ayuda, Acerca de (la última).
3. Apariencia: selector Sistema, Claro, Oscuro; segmentado, y como menú con letra muy grande. Se aplica a la ventana completa con disolución, al arrancar y al cambiar.
4. Ayuda: "Contactar soporte" y "Política de privacidad". El correo va a soporte@ayeapps.com con asunto "Soporte AyePhotos". El cuerpo empieza con "Escribir el problema arriba de esta línea." y luego el diagnóstico: versión y compilación, versión de iOS, modelo, idioma y región, tema elegido y efectivo, tamaño de texto, tipo de acceso a Fotos, cuántas fotos hay visibles, cuántas se quedan, cuántas están por borrar, cuántas se han borrado, y fecha. Solo números y versiones: nunca identificadores ni datos de las fotos. El signo más se codifica como %2B. Si no se puede abrir el correo, una alerta muestra la dirección con el botón "Copiar dirección". La privacidad abre https://ayeapps.com/es/photos/privacy con icono de enlace externo.
5. Acerca de: versión y compilación, fecha de instalación, fecha de última actualización, "Novedades de esta versión" (abre el historial completo) y enlace a ayeapps.com con los derechos reservados. Sin fila de estado de actualización: llega en P9.
6. Novedades: archivo JSON dentro de la app con una sola entrada, versión 1.0, fecha 2026-12-09, título "Primera versión", que se muestra al actualizar, con tres puntos: limpiar deslizando (derecha se queda, izquierda por borrar); nada se borra sin confirmación y hay 30 días para recuperar; todo se queda en el teléfono, sin cuentas ni internet. La hoja sale sola una vez al abrir después de actualizar, nunca en una instalación nueva (tutorial sin ver), nunca encima del splash, del tutorial ni de la pantalla de permiso, y se marca como vista al presentarla. Compara versiones tratando "1.0" y "1.0.0" como iguales. La hoja se pone fuera de cualquier Section de una lista.
7. La fecha de última actualización se registra al arrancar.
8. Previews de Ajustes (claro y letra grande) y de Novedades, con el entorno de previews del proyecto.

No compiles: Claude compila Debug y Release al auditar. Revisa con cuidado que cada tipo, método, color y estilo de botón que uses exista en AyePhotos (Design/ y Core/). El proyecto usa Swift 6 con MainActor por defecto.

Criterios de aceptación: los puntos 1 a 8; la app se comporta igual en todo lo demás.

Si algo choca con el alcance, detente y pregunta en lugar de cambiar otro código. No dejes scripts auxiliares. No hagas commit. Termina con un resumen corto y lo que no pudiste verificar.

### FIN DEL PROMPT PARA GEMINI
