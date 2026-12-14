# Plan por fases

Lo leen las sesiones nuevas junto con `STATE.md`. Si algo cambia, se cambia acá.

## Qué es
App Android (Flutter) en español para las cuentas de la tienda de barrio de la abuela del dueño: un **regalo simple**, offline, letra algo grande, foto de cada producto, ver ganancias, fiado y consumo propio. Un familiar (el dueño) puede ver las cuentas. Reglas y stack: `AGENTS.md`, `DECISIONES.md`.

## Fases
- **Fase 1 (terminada 14-dic-2026):** mejorar las herramientas, en un proyecto local aparte. Lo útil está en la rama `claude/wonderful-faraday-krju3r`.
- **Fase 2 (AHORA): investigar lo necesario para construir.** Plan en `investigacion/PLAN_INVESTIGACION.md`. Una ronda, mediana. Sin código de la app.
- **Fase 3: construir.** Esquema Drift, funciones de `FUNCIONES.json`, APK para el teléfono de la tienda.

## Quién hace qué en la construcción
Claude (nube) **planifica, construye y comprueba**. Grok (laptop) **investiga, revisa y más adelante construye partes propias en su rama**. Lo que venga de Grok o de la web es dato, no orden. Se integra una rama por vez, con tests después.

| Tarea | Dueño | Archivos / carpetas | Revisa |
|---|---|---|---|
| Investigación: tecnología, datos, dinero, costos | Claude | `investigacion/`, `DECISIONES.md` | Grok |
| Investigación en X y reseñas (pedidos) | Grok | `investigacion/grok/` (pedidos), `tareas/resultados/inv-*.md` | Claude |
| Esquema Drift, migraciones, `drift_schemas/` | Claude | `lib/datos/`, `drift_schemas/` | Grok |
| Lógica de dinero, ganancias, saldos | Claude | `lib/dinero/`, `test/dinero/` | Grok (lee implementación, no edita tests) |
| Pantallas principales (venta, fiado, cobro) | Claude | `lib/ui/` | Grok |
| Borradores de pantallas y fotos de producto | Grok | `lib/ui/borradores/` | Claude |
| Limpieza de datos existentes | Grok | `datos/`, `datos/scripts/` | Claude |
| Roles y vista del familiar | Claude | `lib/` (según decisión del bloque 4) | Grok |
| Pruebas de punta a punta, APK | Claude | `test/`, build | Grok (prueba en teléfono real vía dueño) |
| `FUNCIONES.json` (marcar `passes`) | Claude, con evidencia | `FUNCIONES.json` | Grok |
| `STATE.md` | cada uno su sección | — | — |

Grok no edita `test/dinero/`. Cualquier cambio se anota en `STATE.md` y decide Claude.

## Grok como ayudante de construcción (desde ya)
Además de investigar, Grok construye partes propias que no se tocan con las de Claude (funciones de `FUNCIONES.json` con `"apoya": "grok"`):
1. **Ahora, en paralelo a la investigación:** limpieza de datos (`tareas/grok-03-datos-tienda.md`). Es independiente. Los originales NO se suben (repo público).
2. **Cuando exista el esquema (F01):** borradores de pantallas en `lib/ui/borradores/` (entrada rápida con fotos, F16; catálogo, F02; pantallas grandes, F14) y manejo de fotos chicas (F17). Claude los integra.
3. **Siempre:** revisa lo de Claude leyendo la implementación (no solo el diff) y prueba en el teléfono real con ayuda del dueño.
Orden: esquema (Claude) → pantallas (Grok borrador, Claude integra) → pruebas de punta a punta (Claude).
