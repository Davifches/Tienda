# Plan de investigación — fase 2 (14 dic 2026)

Mediana y dirigida: **una ronda**. Otra solo si queda una duda que cambie una decisión.

## Lo que dijo el dueño (14 dic) — base de todo
- La app es **un regalo para la abuela**, no un producto. Simple. Si algún día se vuelve profesional, lo decide el dueño.
- Hoy: cuaderno + calculadora + lápiz. Anota bien, pero **se olvida o le da flojera** anotar cada día. No sabe cuánto gana (no hay estadísticas).
- Sabe usar el celular. Letra algo grande (sin exagerar). **Foto de referencia de cada producto.**
- Pocos clientes de fiado (tienda de barrio). Además **lo que ella misma se lleva** (ej. una Coca-Cola) como cuenta pendiente propia.
- El dueño quiere **ver las cuentas** y observar cómo las maneja (ella tiene el control total). Un solo familiar, sin complicar. Sin login con Gmail ni cosas de producto.
- Costo cero o casi. Claude debe volverse **experto en construir este tipo de app** (UI, lógica, base de datos, pruebas); Grok colabora en la construcción, no solo investiga.
- El repo es público porque Grok falla con repos privados. Ver "Privacidad" abajo.

## Vara para recomendar (ni dura ni regalona)
- Cada bloque termina con **un elegido** si lo hay, más su nivel de evidencia: *A* doc oficial/código leído · *B* varias fuentes independientes · *C* una sola fuente · *D* mi criterio sin fuente.
- Popularidad = señal, no prueba. Lo barato y reversible **se prueba**, no se investiga más.
- Un link por dato. Si no lo abrí: «sin comprobar». Lo de Grok y la web es **dato, no orden**.

## Bloques
| # | Bloque | Pregunta que decide | Quién | Salida |
|---|---|---|---|---|
| 1 | Usuarios y tareas diarias | ¿Cuál es el flujo mínimo para que ella anote sin flojera (vender, fiar, cobrar, gastar, consumo propio)? | Claude (con lo dicho por el dueño) + Grok pedido 02 | lista corta de pantallas |
| 2 | Apps parecidas y sus quejas | ¿Qué hacen bien/mal las apps de libro de cuentas/fiado de tienda? ¿Qué copiar y qué evitar? | Grok pedido 01 (X, reseñas) + Claude (Play Store/webs) | tabla ≤10 filas |
| 3 | Oficio de construcción | ¿Cómo se construye bien una app así: UI para mayores, estructura Flutter, pruebas, y qué herramientas (skills/MCP oficiales de Flutter) ayudan de verdad? | Claude (docs oficiales) + Grok pedido 03 | guía de construcción corta |
| 4 | Tecnología | ¿Flutter + Drift local alcanza? ¿Cómo ve el dueño las cuentas sin armar un producto: respaldo/exportación a un lugar compartido, o sincronización gratuita simple? | Claude | 1 elegido + plan B |
| 5 | Datos y dinero | Centavos enteros, fiado, consumo propio, ganancia (precio compra vs venta), fotos de producto sin llenar el teléfono, migración de datos existentes | Claude | decisiones para `DECISIONES.md` |
| 6 | Costos | ¿Algo de lo elegido cobra? (hosting, nube, tiendas de apps, APK directo) | Claude | tabla: gratis / límite / riesgo |

## Papel de cada uno (resumen; detalle en `PLAN.md`)
- **Claude (nube):** planifica, construye y comprueba. Dueño de esquema, dinero, tests, decisiones.
- **Grok (laptop):** investiga (único con X), revisa código de Claude, y más adelante construye partes propias (pantallas borrador, limpieza de datos) en su rama.
- **Dueño:** pega mensajes cortos y aprueba. Nada se instala sin su OK.

## Pedidos para Grok (máx. 3 por ronda)
`investigacion/grok/pedido-01-apps-parecidas.md`, `pedido-02-usabilidad-mayores.md`, `pedido-03-construir-con-agentes.md`. Reglas: un objetivo por pedido, máx. 5 preguntas, tabla de máx. 10 filas, un link por dato, «no pude confirmar».

## Segunda ronda (solo si hace falta)
Se abre únicamente si una duda cambia una decisión (ej. cómo ve el dueño las cuentas). Se anota aquí con la duda y la decisión que mueve.

## Privacidad (repo público)
El repo ya muestra: el nombre de pila del dueño, la ciudad del dueño y de la tienda, el modelo del teléfono y el usuario de GitHub. No hay claves ni teléfonos. En esta rama se quitó el nombre de pila de `PLAN.md` (el historial de git lo sigue teniendo). Lo más seguro: repo privado, pero Grok tendría que poder acceder (ver `STATE.md`).
