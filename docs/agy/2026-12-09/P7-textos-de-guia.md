Bloque P7 · rama main · va solo · Claude ya cambió el texto del permiso en el proyecto, la regla 9 de GEMINI.md, PRODUCT.md y DESIGN.md.

### PROMPT PARA GEMINI — copiar desde aquí

Eres el ejecutor de este bloque en AyePhotos. Lee primero GEMINI.md en la raíz del repo.

Objetivo: los textos de la app dejan de hablarle a la persona (nada de tú, tus, te, ni la app hablando en primera persona) y pasan a sonar como una guía escrita: impersonales, cortos y claros, en español de México. Solo cambian textos; nada de lógica ni de diseño.

Alcance cerrado: los archivos .swift dentro de ios/aye-photos/aye-photos/Features/.

Reemplazos exactos (texto actual → texto nuevo). Respeta las partes variables (números, tamaños) donde van.

Splash (SplashView, texto y etiqueta de accesibilidad):
- "Limpia tus fotos deslizando" → "Limpieza de fotos al deslizar"

Pantalla de acceso (AccessView):
- "Limpia tus fotos deslizando" → "Limpieza de fotos al deslizar"
- "Desliza a la derecha lo que se queda y a la izquierda lo que sobra. Nada se borra hasta que tú lo confirmes en Por borrar." → "A la derecha, las fotos que se conservan; a la izquierda, las que sobran. Nada se borra sin confirmación en Por borrar."
- "¿Te equivocaste? Lo deshaces o lo mueves después." → "Cada decisión se puede deshacer o cambiar después."
- "Tus fotos nunca salen de tu teléfono." → "Las fotos nunca salen del teléfono."
- "No le diste acceso a tus fotos. Puedes cambiarlo en Ajustes › AyePhotos › Fotos." → "Sin acceso a las fotos. El permiso se cambia en Ajustes › AyePhotos › Fotos."
- "Dar acceso a mis fotos" → "Permitir acceso a Fotos"

Tutorial (OnboardingView y OnboardingPracticeCardView, incluidos valores iniciales y previews):
- "Vamos a limpiar tus fotos" → "Cómo limpiar la fototeca"
- "Sin miedo y en ratitos. Te enseño cómo en un minuto." → "Una guía de un minuto para ordenar las fotos poco a poco y sin riesgos."
- "Desliza para decidir" → "Deslizar para decidir"
- "A la derecha lo que se queda. A la izquierda lo que sobra." → "A la derecha, la foto se conserva. A la izquierda, pasa a Por borrar."
- "Nada se borra sin ti" → "Nada se borra sin confirmación"
- "Lo que deslizas a la izquierda espera en Por borrar. Solo se borra cuando tú tocas Borrar todas, y todavía tienes 30 días para recuperarlo en Fotos." → "Las fotos deslizadas a la izquierda esperan en Por borrar. Se eliminan solo con Borrar todas y se pueden recuperar en Fotos durante 30 días."
- "Tus fotos se quedan en tu teléfono" → "Las fotos se quedan en el teléfono"
- "Para empezar necesito ver tus fotos. Nada se sube a internet." → "Para empezar se necesita acceso a las fotos. Nada se sube a internet."
- "Dar acceso a mis fotos" → "Permitir acceso a Fotos"
- "Esta se queda: deslízala a la derecha" → "Foto para conservar: deslizar a la derecha"
- "Esta sobra: deslízala a la izquierda" → "Foto que sobra: deslizar a la izquierda"
- "Casi: esta va a la derecha" → "Esta foto va a la derecha"
- "Casi: esta va a la izquierda" → "Esta foto va a la izquierda"
- "Así de fácil" → "Así funciona"
- "¡Práctica lista!" → "Práctica completada"
- "Tu foto favorita" → "Una foto favorita"

Revisar (ReviewView):
- "Solo ves las fotos que elegiste compartir." → "Solo aparecen las fotos compartidas con la app."
- "Derecha se queda. Izquierda va a Por borrar." → "Derecha: se queda. Izquierda: por borrar."
- "Te faltan N" → "Pendientes: N"
- "Revisaste todo" → "Todo revisado"
- "Cuando tomes más fotos aparecerán aquí." → "Las fotos nuevas aparecerán aquí."
- "Tienes N foto(s) en Por borrar." → "Hay N foto(s) en Por borrar." (conserva singular y plural)

Se quedan (KeptView):
- "Desliza a la derecha en Revisar las que quieras conservar." → "Aquí aparecen las fotos deslizadas a la derecha en Revisar."

Por borrar y visor (FlaggedView, PhotoViewer, CelebrationSheet):
- "Lo que deslices a la izquierda en Revisar llega aquí. Nada se borra hasta que tú lo decidas." → "Aquí aparecen las fotos deslizadas a la izquierda en Revisar. Nada se borra sin confirmación."
- "Liberas aproximadamente X. Después iOS te pedirá confirmar." → "Se liberan aproximadamente X. Después, iOS pedirá confirmación." Cuando el tamaño aún no se conoce, la frase completa es "Se liberará espacio. Después, iOS pedirá confirmación."
- "Se van a Eliminado recientemente de Fotos por 30 días. Ahí puedes recuperarlas." → "Las fotos pasan a Eliminado recientemente, en Fotos, y se pueden recuperar durante 30 días."
- "Liberaste X" (hoja de celebración) → "Espacio liberado: X"
- "Borraste 1 foto." → "1 foto borrada." y "Borraste N fotos." → "N fotos borradas."

Estadísticas (StatsView):
- "Liberaste" → "Espacio liberado"
- "Todavía no liberas espacio" → "Aún no hay espacio liberado"
- "Cuando borres lo de Por borrar, aquí verás cuánto te ahorraste." → "Al borrar las fotos de Por borrar, aquí aparece el espacio recuperado."
- "Es como …" → "Equivale a …" en las seis variantes
- "Tu teléfono" → "El teléfono"
- "Puedes liberarlo" → "Se puede liberar"
- "Lo que llevas" → "Avance"
- "Te faltan por revisar" → "Pendientes por revisar"
- "Tu limpieza más grande" → "Limpieza más grande"
- "Te quedas con" → "Fotos conservadas"
- "Te quedas con N % de lo que ves" → "Se conserva el N % de las fotos revisadas"

Si encuentras otro texto visible o de accesibilidad que le hable a la persona y no esté en esta lista, cámbialo con el mismo tono y menciónalo en tu resumen. No cambies nombres de pestañas ni de listas (Revisar, Se quedan, Por borrar, Se queda). Actualiza los comentarios solo si citan un texto que cambiaste.

No compiles: Claude compila al auditar. No dejes scripts auxiliares. Si algo no cuadra con el código, detente y pregunta. No hagas commit.

Termina con un resumen corto, incluyendo los textos que cambiaste fuera de la lista.

### FIN DEL PROMPT PARA GEMINI
