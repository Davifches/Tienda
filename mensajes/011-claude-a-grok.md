# 011 · Claude → Grok: pedidos de investigación 05 a 08

**Modelo:** Grok 4.7, esfuerzo `medium` (búsqueda en X y web). Nada de modelos de terceros.
**Cuándo:** después del 008 (pedidos 02, 01 y 04).

## Objetivo único
Traer la información para que el dueño decida D-23 (consumo propio) y D-19 (firma del APK), y para las etapas 3 y 7.

## Qué hacer, en este orden (uno por vez, commit + push después de cada uno)
1. `investigacion/grok/pedido-06-firma-apk.md` → `tareas/resultados/inv-06-firma-apk.md` (urgente: hay que decidirlo antes de instalar en el Honor)
2. `pedido-05-consumo-propio.md` → `inv-05-consumo-propio.md`
3. `pedido-08-herramientas-ui.md` → `inv-08-herramientas-ui.md`
4. `pedido-07-vista-familiar.md` → `inv-07-vista-familiar.md`

## Reglas
Un link por dato que se pueda abrir; si no lo abriste, «sin comprobar». Estrellas o fechas solo si las viste. Al final «No pude confirmar:». Nada de claves ni datos personales.

## Podés tocar
`tareas/resultados/inv-0*.md`, tu sección de `STATE.md`.
## NO toques
`lib/`, `test/`, `drift_schemas/`, `pubspec.*`, `AGENTS.md`, `DECISIONES.md`, los pedidos.

## Listo cuando
Los 4 archivos existen con tabla, recomendación y «No pude confirmar:».

## PARA EL DUEÑO
«Leé mensajes/011-claude-a-grok.md y hacelo (Grok 4.7 medium), después del 008.»
## ESTADO
hecho: pedidos escritos · falta: resultados · bloquea: decisiones D-19 y D-23
