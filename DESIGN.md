---
name: AyePhotos
description: Limpiar fotos sin miedo — blanco y naranja Aye de AyeKitchen, redondo, claro y fácil de usar.
colors:
  accent: "#FE9D01"
  accent-ink: "#2A1700"
  accent-text: "#A35200"
  accent-text-deep: "#7A3D00"
  accent-soft: "#FFF4E3"
  accent-soft-strong: "#FFE3B8"
  accent-soft-track: "#F3E2C8"
  warning-soft: "#FFF0DC"
  warning-text: "#8A4500"
  success-soft: "#E6F4EA"
  success-text: "#21633B"
  neutral-soft: "#F2ECE5"
  bg: "#FFFFFF"
  bg-web: "#FBF8F4"
  surface-input: "#FFFCF8"
  text: "#24201B"
  text-secondary: "#4A433C"
  text-muted: "#6B6259"
  text-on-soft: "#5C4A36"
  border: "#EEE7DF"
  border-input: "#E8DFD5"
  divider: "#F2ECE5"
  dark-bg: "#17130F"
  dark-surface: "#221C16"
  dark-surface-raised: "#2B241D"
  dark-text: "#F5EFE8"
  dark-text-muted: "#B3A698"
  dark-accent-text: "#FFB547"
  dark-accent-soft: "#33261A"
  dark-border: "#3A3129"
  danger-soft: "#FDECEA"
  danger-text: "#A8261B"
  dark-danger-soft: "#3A1C18"
  dark-danger-text: "#FF8A7A"
  dark-success-soft: "#1D2E22"
  dark-success-text: "#8FD6A6"
  love: "#E0405E"
  love-soft: "#FDE8EC"
  dark-love: "#FF7A90"
  dark-love-soft: "#3A1A22"
typography:
  display:
    fontFamily: "Nunito, ui-rounded, system-ui, sans-serif"
    fontSize: "34px"
    fontWeight: 800
    lineHeight: 1.1
    letterSpacing: "-0.02em"
  title:
    fontFamily: "Nunito, ui-rounded, system-ui, sans-serif"
    fontSize: "21px"
    fontWeight: 800
    lineHeight: 1.25
    letterSpacing: "-0.01em"
  body:
    fontFamily: "Nunito, ui-rounded, system-ui, sans-serif"
    fontSize: "18px"
    fontWeight: 400
    lineHeight: 1.5
  body-strong:
    fontFamily: "Nunito, ui-rounded, system-ui, sans-serif"
    fontSize: "18px"
    fontWeight: 700
    lineHeight: 1.4
  secondary:
    fontFamily: "Nunito, ui-rounded, system-ui, sans-serif"
    fontSize: "16px"
    fontWeight: 400
    lineHeight: 1.45
  label:
    fontFamily: "Nunito, ui-rounded, system-ui, sans-serif"
    fontSize: "14px"
    fontWeight: 800
    lineHeight: 1.2
  amount:
    fontFamily: "Nunito, ui-rounded, system-ui, sans-serif"
    fontSize: "30px"
    fontWeight: 800
    lineHeight: 1.1
rounded:
  segment-inner: "9px"
  segment: "11px"
  control: "12px"
  card: "16px"
  button-ios: "18px"
  pill: "999px"
spacing:
  xs: "4px"
  sm: "8px"
  md: "12px"
  lg: "16px"
  xl: "20px"
  xxl: "28px"
components:
  button-primary:
    backgroundColor: "{colors.accent}"
    textColor: "{colors.accent-ink}"
    rounded: "{rounded.control}"
    height: "46px"
  button-primary-ios:
    backgroundColor: "{colors.accent}"
    textColor: "{colors.accent-ink}"
    rounded: "{rounded.button-ios}"
    height: "56px"
  button-secondary:
    backgroundColor: "{colors.bg}"
    textColor: "{colors.text}"
    rounded: "{rounded.control}"
    height: "46px"
  input:
    backgroundColor: "{colors.surface-input}"
    textColor: "{colors.text}"
    rounded: "{rounded.control}"
    height: "52px"
  card-soft:
    backgroundColor: "{colors.accent-soft}"
    textColor: "{colors.text}"
    rounded: "{rounded.card}"
    padding: "18px"
  chip-in-progress:
    backgroundColor: "{colors.accent-soft-strong}"
    textColor: "{colors.accent-text-deep}"
    rounded: "{rounded.pill}"
    padding: "5px 10px"
  chip-pending:
    backgroundColor: "{colors.neutral-soft}"
    textColor: "{colors.text-secondary}"
    rounded: "{rounded.pill}"
    padding: "5px 10px"
  chip-done:
    backgroundColor: "{colors.success-soft}"
    textColor: "{colors.success-text}"
    rounded: "{rounded.pill}"
    padding: "5px 10px"
  chip-warning:
    backgroundColor: "{colors.warning-soft}"
    textColor: "{colors.warning-text}"
    rounded: "{rounded.pill}"
    padding: "5px 10px"
---

# Design System: AyePhotos

## Overview

Los colores, la letra y la forma de **AyeKitchen** (`../aye-kitchen/DESIGN.md`): blanco y naranja Aye, esquinas redondas, cremas suaves, SF Rounded, botones grandes. Cambia el vocabulario: aquí se habla de fotos, no de cocina. Es una herramienta rápida y divertida: deslizar tiene que sentirse ligero y seguro, y borrar, deliberado.

En iOS manda la plataforma: `TabView`, `NavigationStack`, hojas, menús contextuales y Dynamic Type del sistema. La marca entra por el tint, la letra redondeada y el contenido.

## Colors

Los mismos tokens que AyeKitchen (tabla del frontmatter, en `Assets.xcassets` con variante clara y oscura), más dos de peligro.

- **Naranja `accent` (#FE9D01):** solo relleno de lo que se toca (botón principal). Texto encima siempre `accent-ink`. Nunca texto blanco sobre naranja.
- **`accent-text` (#A35200, el tint):** el naranja que se lee: enlaces, "Deshacer", botones de texto.
- **Se queda = éxito** (`success-soft` + `success-text`, ícono corazón). Verde solo para esto.
- **Por borrar = advertencia** (`warning-soft` + `warning-text`, ícono ✕). No es rojo a propósito: todavía no se borra nada.
- **Peligro** (`danger-soft` #FDECEA + `danger-text` #A8261B, 6.6:1): **solo** el botón "Borrar todas", "Borrar esta foto" y el resultado de un borrado. Nunca en Revisar.
- **Amor** (`love` #E0405E + `love-soft` #FDE8EC): **solo** el corazón del splash y su brillo. La app es un regalo; esta es la única excepción a "el rojo solo donde se borra".
- Fondo `canvas-background`, tarjetas `surface-card`, textos `ink-primary` / `ink-muted` (gris más claro permitido para texto), bordes `border-line`.

### Named Rules

- **El naranja se rellena, el naranja oscuro se lee.**
- **El rojo solo existe donde se borra de verdad.**
- **Una decisión siempre lleva color, ícono y texto juntos** (`DecisionChip`), nunca solo color.

## Typography

SF Pro Rounded del sistema (`.fontDesign(.rounded)`, ya puesto en la raíz) con estilos de Dynamic Type: Large Title en cada pestaña, Title 2/3 para secciones, Headline en filas, Body, Subheadline para detalle, Footnote para etiquetas. Números grandes (espacio liberado) en `.largeTitle` heavy con `.monospacedDigit()`. Nada de tamaños fijos, monoespaciada ni mayúsculas espaciadas.

## Layout

- Márgenes laterales de 20 pt; separación entre secciones 26–28 pt; dentro de un grupo 10–14 pt.
- 4 pestañas: Revisar, Se quedan, Por borrar (con badge del número), Estadísticas.
- Cuadrículas de fotos: 3 columnas con 2 pt de separación, celdas cuadradas, sin radio (como Fotos); con letra de accesibilidad, 2 columnas.

## Elevation & Depth

Plana. La única sombra propia es la de la tarjeta de Revisar (suave: radio 16, opacidad baja, color `ink-primary`). Profundidad por crema o borde de 1 pt, nunca las dos.

## Shapes

Tarjeta de Revisar y contenedores 16–24 pt; botón principal 18 pt; botones de decisión circulares; chips en píldora.

## Components

### Tarjeta de Revisar (componente firma)

Foto a lo ancho (con márgenes de 20 pt), alto casi completo, radio 24, la foto llena la tarjeta. Abajo, sobre la foto, una franja con material del sistema con la fecha ("12 de marzo de 2024") y, si aplica, chips "Favorita" o "Captura". Al arrastrar, la tarjeta sigue al dedo y gira un poco (máx. ~12°); aparece el sello de la decisión (`DecisionChip` grande) en la esquina contraria al movimiento, con opacidad según la distancia. Detrás se asoman 2 tarjetas más, un poco más chicas.

Debajo: dos `DecisionCircleButton` (✕ Por borrar a la izquierda, corazón Se queda a la derecha) y entre ellos el contador "Te faltan 1,284". "Deshacer" en la barra de navegación.

### Cuadrícula de fotos

Celdas cuadradas con `AssetImage(mode: .fill)`. Tocar abre el visor. Mantener presionado abre el menú con las acciones de mover. Vacío con `ContentUnavailableView` amable.

### Visor

Pantalla completa, fondo `canvas-background`, foto con `AssetImage(mode: .fit)`, deslizar de lado para pasar a la siguiente de la misma lista. Abajo las acciones de esa foto como botones grandes.

### Tarjeta de borrar todas

En Por borrar, arriba de la cuadrícula: tarjeta crema con "N fotos · 1.2 GB" y el botón `.photosDestructive` "Borrar todas". Abajo, en `ink-muted`: "Se van a Eliminado recientemente de Fotos por 30 días."

### Estadísticas

Una tarjeta crema protagonista ("Liberaste 1.8 GB" + una equivalencia divertida) y después secciones con `RowGroup` (filas con ícono, texto y número a la derecha). Barra de espacio del teléfono con dos colores de la paleta y texto. Nada de cuadrículas de cuatro números grandes tipo tablero.

### Splash (componente firma)

Fondo `canvas-background` (igual que la pantalla de arranque del sistema, para que no haya salto de color). Al centro, el símbolo de la app: dos tarjetas redondas apiladas (`accent-soft-strong` atrás, `accent-fill` adelante) que se abren en abanico a los lados y dejan ver un corazón `love` que late dos veces sobre un brillo `love-soft`. Debajo, "Con ♥ para mi amor" en Title 2 heavy (el ♥ es `heart.fill` en `love`, en línea con el texto) y "AyePhotos" en Footnote heavy `ink-muted`. Dura ~2 s, se salta tocando y se funde con la app.

### Tutorial del primer inicio

Páginas a pantalla completa sobre `canvas-background`, una idea por página, ilustración grande arriba, título Title heavy, texto Body `ink-muted`, botón principal abajo. Incluye una tarjeta de práctica que se desliza de verdad con el mismo gesto de Revisar. Termina pidiendo el permiso de Fotos.

## Motion

- Swipe con resorte (`.spring` / `.snappy`); al soltar más allá del umbral la tarjeta sale volando hacia ese lado; si no, regresa con resorte.
- Háptico (`.sensoryFeedback`) al cruzar el umbral y al decidir.
- Con Reducir movimiento: sin giro ni vuelo, la tarjeta se desvanece.

## Do's and Don'ts

### Do:
- Decir siempre qué pasa con lo que se borra (Eliminado recientemente, 30 días).
- Dejar corregir todo: deshacer, mover, regresar a Revisar.
- Celebrar lo liberado con un número claro.

### Don't:
- No borrar nada fuera de Por borrar.
- No rojo fuera de los botones de borrar.
- No texto blanco sobre naranja, no colores sueltos, no emojis, no botones flotantes, no tarjetas dentro de tarjetas.
