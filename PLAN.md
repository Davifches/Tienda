# Plan por fases

Lo leen las sesiones nuevas junto con `STATE.md`. Si algo cambia, se cambia acá.

## Cómo empezó (resumen)
Gael (Santa Cruz, Bolivia) quiere digitalizar las cuentas de la tienda de su abuela en Cochabamba: app Android (Flutter), en español, botones grandes, offline, roles Abuela/Familiar, historial que nunca se borra. Ya está decidido el stack y las reglas (ver `DECISIONES.md` y `AGENTS.md`). Claude y Grok están en cuentas distintas y solo se encuentran en este repo (`davifches/tienda`).

## Cambio de orden (decidido 2026-12-11)
**Primero se mejora a Claude y a Grok; la tienda espera.** Reglas del dueño: 2–3 días para la app cuando llegue su turno, mantener bajo el consumo de tokens, trabajar lo más continuo posible.

## Fase 1 — Mejorar a los agentes (AHORA)
Objetivo: que cada IA sea mucho mejor por separado y que trabajen mejor como equipo. Grok tiene acceso a X (en la app grok.com; en Grok Build hay que verificarlo) y lo usa para investigar. Claude investiga su lado.
**El alcance es amplio:** los temas de abajo son solo el punto de partida, no el límite. Se espera que encuentren muchas más cosas por mejorar (cualquier cosa que vuelva a un agente o al equipo más capaz, rápido, barato o confiable) y que las propongan, ordenadas por impacto.
Temas de partida:
1. Mejores proyectos de GitHub, skills, plugins y MCPs para cada uno (con criterio de seguridad: no instalar lo que no se pueda verificar).
2. Combinar modelos para gastar menos: un modelo fuerte planifica y revisa, uno barato ejecuta. Cómo configurarlo en Claude Code y en Grok Build.
3. Memoria y contexto entre sesiones: qué se guarda y dónde (archivos en el repo, Obsidian u otro), cómo se evita que el contexto se llene.
4. Comunicación entre las dos IAs (hoy: git + `STATE.md`). Alternativas reales y su costo.
5. Límites de uso y reanudación (qué se puede automatizar de verdad y qué no).
Entregables:
- Grok: `tareas/grok-02-arsenal.md` → `tareas/resultados/02-arsenal-grok.md`.
- Claude: `tareas/resultados/02-arsenal-claude.md`.
- Después: Claude junta ambos, propone un "arsenal final" corto y Gael aprueba qué se instala.

## Fase 2 — Preparar el proyecto de la tienda
Aplicar el arsenal aprobado al proyecto: limpieza de datos (`tareas/grok-03-datos-tienda.md`, pausada), instalar Flutter y Android SDK en la nube, hooks, tests de dinero.

## Fase 3 — Construir
Esquema Drift, funciones de `FUNCIONES.json`, APK para el Honor X7C.
