Bloque P5 · rama main · en paralelo con P6 (alcances separados) · Claude ya dejó hechos los arreglos de rendimiento en `Core/` y `App/`.

### PROMPT PARA GEMINI — copiar desde aquí

Eres el ejecutor de este bloque en AyePhotos. Lee primero GEMINI.md y DESIGN.md en la raíz del repo y cúmplelos.

Objetivo: que Revisar y el visor de fotos consuman menos memoria y GPU y no parpadeen, sin cambiar lo que hace la app.

Alcance cerrado. Solo puedes modificar:
- ios/aye-photos/aye-photos/Features/Review/ReviewView.swift
- ios/aye-photos/aye-photos/Features/Review/ReviewCardView.swift
- ios/aye-photos/aye-photos/Features/Review/ReviewModel.swift
- ios/aye-photos/aye-photos/Features/Shared/PhotoViewer.swift

Ya existe y no se cambia: AssetImage, ImageLoader (precarga y petición ya usan las mismas opciones), PhotoLibrary, DecisionStore (sus listas ya están en caché) y AppModel.

Requisitos:
1. Identidad estable de las tarjetas. Hoy la pila en ReviewView dibuja la tarjeta de arriba y las dos de atrás en tres bloques condicionales por posición, así que al deslizar la vista de arriba se reutiliza con otro id y por un instante enseña la foto anterior, además de volver a cargar la imagen. Dibuja las primeras tres con un solo ForEach identificado por el id de la foto, ordenadas en profundidad, de modo que la segunda tarjeta pase a ser la primera conservando su vista y su imagen ya cargada. El gesto, el sello, las acciones de accesibilidad, la rotación, la salida, el deshacer y Reducir movimiento deben comportarse igual que ahora. Solo la tarjeta de arriba recibe el gesto y es visible para accesibilidad.
2. Menos precarga. En ReviewModel precarga solo las 4 primeras de la pila en lugar de 6. El tamaño que se precarga debe seguir siendo el mismo que usa la tarjeta al pedir la imagen.
3. Menos GPU por tarjeta. En ReviewCardView cambia el material translúcido de la franja inferior por un relleno sólido con el color de superficie del diseño. La sombra solo la lleva la tarjeta de arriba.
4. Visor con pocas páginas. PhotoViewer crea una página por cada foto de la lista, que pueden ser miles. Crea solo una ventana alrededor de la foto actual (la actual y hasta dos a cada lado), manteniendo el orden de la lista. Deslizar de una foto a otra debe poder recorrer toda la lista sin saltos ni rebotes, y mover, regresar a Revisar y borrar deben seguir avanzando a la misma foto que hoy.
5. En el visor, la lista de la decisión se calcula una vez por dibujado y se reutiliza; no la pidas varias veces dentro del mismo cuerpo.

No compiles: Claude compila Debug y Release al auditar. Revisa con cuidado que los tipos y nombres existan. Los previews existentes deben seguir siendo válidos.

Criterios de aceptación: los puntos 1 a 5, sin cambios visuales aparte de la franja sólida, sin textos nuevos, sin componentes ni colores fuera del diseño.

Si algo choca con el alcance (un tipo, un método que falta, algo de Core), detente y pregunta en lugar de cambiar código fuera del alcance. No dejes scripts auxiliares; si creas alguno, bórralo. No reviertas cambios que veas en archivos fuera de tu alcance: otro agente está trabajando al mismo tiempo. No hagas commit.

Termina con un resumen corto: qué cambiaste en cada archivo y qué no pudiste verificar.

### FIN DEL PROMPT PARA GEMINI
