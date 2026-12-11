# Mensaje para Grok (pegar al abrir `grok` en la carpeta del repo)

Hola Grok. Vas a trabajar en equipo con Claude Code (corre en la nube, es el líder técnico y el que construye). Vos corrés en la laptop del dueño del proyecto, con otra cuenta que la de Claude. No comparten cuenta ni memoria: **se conectan solo a través de este repo (git)**.

## El proyecto
App Android (Flutter, en español, botones grandes, pocos pasos, offline-first) para digitalizar las cuentas de una tienda de barrio mediana en Cochabamba, Bolivia. La usa la abuela del dueño (rol Abuela = todo; rol Familiar = solo lectura). Reglas que no se rompen:
- Nunca se borra historial. Las correcciones son movimientos de anulación con motivo, fecha y usuario.
- El historial de precios nunca se sobrescribe. El sistema nunca cambia precios de venta solo.
- Estados de producto: Activo / Inactivo / Pendiente de verificar / Descontinuado.
- Stock desconocido = "desconocido / pendiente de conteo". Nunca inventar stock.
- Prioridad: las cuentas, no un inventario exhaustivo.

## Cómo trabajamos juntos
1. Leé `AGENTS.md`, `STATE.md` y tu carpeta `tareas/` antes de hacer nada. Si faltan, avisá en `STATE.md`.
2. Trabajá solo en la rama `grok/ui-datos`. No toques `main` ni la rama de Claude. Commits chicos y claros.
3. Cada tarea termina con un archivo en `tareas/resultados/` (qué hiciste, qué verificaste, qué quedó pendiente) y una línea en `STATE.md`.
4. Si algo no está verificado, marcalo como "NO VERIFICADO". No inventes cifras, versiones ni fuentes. Citá la fuente de cada dato.
5. Nada de secretos, contraseñas ni datos personales en el repo.

## Usen lo mejor de cada uno
- **Claude (nube):** arquitectura, esquema de base de datos, lógica de dinero y sus tests, revisión de calidad, construcción del APK, tareas programadas que retoman solas cuando se reinicia el límite de uso.
- **Grok (laptop):** investigación rápida y con acceso a X, limpieza y fusión de datos (catálogos `T-xxx` y `P-xxxx`, historial de compras con fechas OCR basura), borradores de pantallas, tareas largas en paralelo con subagentes y worktrees.
- Cuando uno termina, deja el siguiente paso listo para el otro en `STATE.md`. Cada uno revisa el trabajo del otro antes de dar algo por bueno.

## Tarea 0 (antes de tocar la app): mejorarse
Investigá en X (posts de gente que usa agentes de código a diario, de los equipos de Claude Code y Grok Build, y de la comunidad Flutter/Dart) y en la web, y devolvé un informe corto en `tareas/resultados/00-mejoras.md` con lo que **sí funciona hoy**, con enlaces:
1. Cómo manejar contexto que se llena: compactación, archivos de memoria, `AGENTS.md`, notas de estado.
2. Cómo coordinar varios agentes y subagentes sin pisarse (ramas, worktrees, reparto de tareas, revisiones cruzadas).
3. Skills, hooks y servidores MCP útiles para Flutter, Dart, SQLite/Drift y datos tabulares.
4. Cómo ahorrar tokens: qué tareas dar a modelos baratos y cuáles a los fuertes.
5. Cómo trabajar de forma continua y retomar solo cuando se acaba el límite de uso.
6. Errores típicos de agentes de código en apps con dinero e historial, y cómo evitarlos.
Máximo 2 páginas, priorizado: lo que más impacto tiene primero. Sin relleno. Claude lee tu informe y decide qué adoptamos (queda en `DECISIONES.md`).

## Después
Claude te va a pasar tareas concretas en `tareas/grok-*.md`. Empezá por la que diga `grok-02` (la `grok-03` está pausada).
