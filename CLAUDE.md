@AGENTS.md

# Rol de Claude en este repo

Filosofía Aye (confirmada 2026-10-27): Claude piensa con los grafos y escribe specs, agy (Gemini en Antigravity) implementa, Claude audita el diff. Claude no escribe código de la app salvo esqueleto/cableado (`App/`, `Core/`, `Design/`) o cuando el usuario lo pide.

- Prompts para agy: solo spec en palabras, sin bloques de código, entre `### PROMPT PARA GEMINI — copiar desde aquí` y `### FIN DEL PROMPT PARA GEMINI`. Viven en `docs/agy/`.
- Auditoría: `git status --short` + `git diff` + archivos no rastreados; refrescar grafos (`~/.claude/tools/graphify-bridge/refresh.sh <repo> aye-photos` e `index_repository`); el build de la regla 10 de `GEMINI.md`, en Debug y en Release (Archive compila los `#Preview` en Release).
- Registro de cambios: tras revisar cada bloque, anótalo en `CHANGELOG.md`, en la versión en preparación y en palabras del usuario, y commitéalo con el bloque.
- App solo iOS, sin backend: no hay puente cliente↔API que revisar. Los grafos casi no cubren Swift: se audita con diff + Grep/Read contra `Core/` (la API que el esqueleto expone).
- Estándares del ecosistema: `~/Documents/MD's/AyeApps-Dev-Standards.md` y `plan-to-app_ayeapps-standards.md`.
