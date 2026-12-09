# AyePhotos

Limpiar la fototeca del iPhone deslizando, como en una app de citas: **derecha se queda, izquierda va a Por borrar**. Parte del ecosistema Aye; colores y forma de AyeKitchen.

## Para quién

Cualquiera con miles de fotos y el teléfono lleno, que quiere limpiar en ratitos sin miedo a borrar algo importante.

## Reglas de producto

1. **Nada se borra al deslizar.** Izquierda solo manda la foto a la lista Por borrar. El único lugar donde se borra es el botón "Borrar todas" de Por borrar (y "Borrar esta foto" en su visor), siempre con confirmación propia y luego la de iOS. Así se evitan falsos positivos.
2. **Todo se puede corregir.** Deshacer el último swipe en Revisar; mover cualquier foto entre Se quedan y Por borrar, o regresarla a Revisar, desde su lista.
3. **Lo borrado va a "Eliminado recientemente"** de Fotos (30 días). La app lo dice antes de borrar.
4. **Nada sale del teléfono.** Sin cuentas, sin servidor, sin analítica. Las decisiones se guardan en un JSON local.
5. **Solo fotos** (no videos) en la versión 1. Orden de Revisar: la más nueva primero.

## Arranque

- **Splash** muy corto (menos de un segundo) con el símbolo, "AyePhotos" y "Limpieza de fotos al deslizar". La app es para cualquiera y se publica gratis en la App Store (antes llevaba una dedicatoria; se quitó el 2026-12-09, bloque P6).
- **Tutorial** solo la primera vez: cómo se desliza, práctica con una tarjeta de ejemplo, "nada se borra sin ti", y al final el permiso de Fotos. Bloque P4.

## Secciones (pestañas)

| Pestaña | Qué hace | Bloque |
|---|---|---|
| Revisar | Pila de tarjetas; deslizar o tocar los botones; deshacer | P1 |
| Se quedan | Cuadrícula de las que se quedan; visor; mover a Por borrar o a Revisar | P2 |
| Por borrar | Cuadrícula de las marcadas; visor; mover a Se quedan; **Borrar todas** | P2 |
| Estadísticas | Espacio liberado, espacio del teléfono, lo que falta, conteos y datos divertidos | P3 |

## Estadísticas que se muestran

- Espacio liberado (total de lo borrado) y su equivalencia divertida (canciones, minutos de video 4K, apps).
- Espacio del teléfono: usado y libre.
- Lo que falta: fotos por revisar y cuánto ocupan; lo que ocupa Por borrar ahora.
- Fotos eliminadas, fotos que se quedan, fotos rescatadas (de Por borrar a Se quedan), swipes totales, swipes hoy, racha de días, % de la fototeca revisado, limpieza más grande.
