# Resumen del chat origen (la IA "fuente")

Escrito el 15-dic-2026 por el chat de la nube que arrancó el proyecto (rama `claude/lucid-heisenberg-uhw3sx`). Sirve para abrir chats nuevos sin perder nada. Sin datos personales: el repo es público.
Convención: **[dueño]** = lo dijo el dueño · **[Claude]** = lo propuso Claude, el dueño no lo pidió · **[ChatGPT/Claude 1]** = viene de trabajo anterior · **NO VERIFICADO** = sin fuente.

> Copiado tal cual de la rama de ese chat. Donde dice «esta rama» o «no los pude comprobar», habla ese chat. Si algo ya se decidió después, manda `DECISIONES.md`.

## 1. Para quién es y cómo es la tienda
- Tienda de barrio **mediana** en Cochabamba, Bolivia. La usa la **abuela del dueño**. Es un regalo, no un negocio profesional. [dueño]
- Teléfono de la abuela: **Honor X7C** (Android). Familiares ayudan o consultan desde los suyos. [dueño]
- El dueño vive en Santa Cruz, trabaja solo, habla español. Antes trabajó con ChatGPT y con otra cuenta de Claude (gratuita, "Claude 1") que llegó a sus límites. [dueño]
- Hoy la abuela lleva las cuentas de memoria y en un cuaderno **(NO VERIFICADO: no se vio el cuaderno)**.

## 2. Todo lo que pidió que tenga la app
Lo pedido en el mensaje inicial **[dueño]**:
- Español, **botones grandes, letra legible, pocos pasos**, interfaz sencilla para una persona mayor.
- Android primero. Funciona **sin internet** y sincroniza después (sin ventas duplicadas ni pérdida de datos).
- Administrar: ventas, compras, productos y precios, caja, ingresos y gastos, ganancias y márgenes, **fiados y abonos**, proveedores y deudas con ellos, facturas de compra, **historial de precios**, informes, recomendaciones de compra, alertas.
- Familiares con permisos; **backups y recuperación** si se rompe el teléfono.
- Inventario **progresivo**: no obligar a la abuela a contar todo antes de empezar. Prioridad = cuentas.
- Estados de producto: Activo / Inactivo / Pendiente de verificar / Descontinuado.
- Nunca borrar historial. Cambios con fecha y usuario. El sistema **jamás cambia precios de venta solo**.
- Stock desconocido = "desconocido / pendiente de conteo". Nunca inventar ni asumir cero.
- Posible integración con SIN/SIAT (facturas, QR) solo si es legal y técnicamente posible. **No investigado a fondo en este chat.**
- No una app gigante "por decoración": que resuelva problemas reales del día a día.

Ritmo y forma de trabajo **[dueño]**:
- App lista en **2 días (3 como máximo)**; después la abuela la refina durante 3 o 4 meses.
- **Asumir cosas y seguir trabajando**; preguntar poco.
- Que la abuela marque qué productos hay, cambie precios y agregue productos **ella misma, dentro de la app**, sin que el dueño decida.
- Automatizar y programar tareas, detectar el límite de uso, reanudar solo, trabajar lo más continuo posible.
- Combinar modelos (uno fuerte guía, uno más barato ejecuta) para gastar menos tokens.
- Conversación corta, no documentos gigantes. No empezar a programar sin plan acordado.
- Sin gastar dinero extra. Un solo lugar ordenado; que el dueño no tenga que llevar mensajes a mano. [dueño, otros chats]

Pedidos que aparecen en `Lo que quiere el dueño.md` (venían de otros chats; no los pude confirmar acá): foto de cada producto, consumo propio, vista para un familiar, precio de referencia por producto.

## 3. El catálogo (decisión nueva del dueño)
- **El catálogo siempre va a estar incompleto.** No hay que ser perfectos: la app tiene que ser **funcional primero**, y el catálogo se perfecciona **en unos meses**, con un plan, a medida que la abuela lo usa. [dueño, 15-dic]
- Precios: la abuela los recuerda de memoria y a veces están desactualizados por la inflación. Los precios "propuestos" solo sirven para arrancar. [ChatGPT/Claude 1]
- Qué hay y dónde: ver `Catálogo - qué hay en cada archivo.md`.
- Los originales **no están en el repo** (ver sección 7).

## 4. Lo que NO quiere
- Documentos enormes, veinte preguntas de golpe, instalaciones que no pueda hacer desde el celular.
- Inventario exhaustivo como condición para empezar. [dueño]
- Que el sistema cambie precios solo. Que se borre historial. [dueño]
- Gastar dinero extra. [dueño]
- Que le obliguen a decidir lo del catálogo: lo decide la abuela con el tiempo. [dueño]

## 5. Lo que se decidió (y por qué)
Detalle completo en `DECISIONES.md` (rama `claude/lucid-heisenberg-uhw3sx`).
- **Flutter + Drift (SQLite) + Riverpod**, un teléfono, offline primero, UUID por movimiento. Sync más adelante (Supabase/PowerSync, de pago: NO VERIFICADO el precio actual). [Claude, aceptado]
- Dinero como **enteros en centavos**; totales calculados, no guardados. [Claude]
- Historial de solo-agregar (triggers de SQLite); las correcciones son movimientos de anulación con motivo, fecha y usuario.
- Reglas de dinero protegidas con tests que el agente no edita para que pasen. [Claude, basado en un informe de Grok]
- Un solo archivo de reglas (`AGENTS.md`), `STATE.md` con una sección por agente, una tarea = un mensaje listo para pegar a Grok.
- Beta 1 de 5 botones: Vender, Fiado, Cobrar abono, Comprar, Gasto, más "¿Cuánto debería haber en caja?" y "¿Quién me debe?". Meta: venta en ≤10 s y ≤3 toques. [Claude 1, propuesta]
- Descartados por ahora: Loyverse, OSPOS, POS Awesome, PWA (el navegador puede borrar datos locales). [Claude 1]
- Orden de fases: 1 mejorar a Claude y a Grok · 2 preparar el proyecto · 3 construir (`PLAN.md`). Otros chats ya avanzaron la fase 2 y empezaron la 3 (ver 7).

## 6. Pendiente o sin decidir
- Elegir A (Beta 1 en un teléfono + reporte diario por WhatsApp) o B (con sync desde el inicio). [dueño]
- Datos que faltan: modelo de Android de la abuela, clientes que fían y deudas, deudas con proveedores, pagos por QR, gastos fijos, quién de la familia ve datos, transcripción literal del audio 2, confirmar con la abuela los 14 productos de "Prioridad 1".
- Reportes y SIN/SIAT: sin investigar en este chat.
- Consumo propio a precio de venta o de compra, y firma definitiva del APK (anotados en `Pendientes.md`).
- ~~Si el repo `Tienda` seguirá público.~~ **Decidido el 15-dic (D-31): sigue público y los datos reales van en `Tiendiita`, privado.** Hoy lo está porque Grok no podía usarlo privado **(según el dueño; no lo comprobé)**.

## 7. Dónde está cada cosa (verificado el 15-dic)
- El repo `Davifches/Tienda` es **público** (consultado con la API de GitHub).
- La bóveda (`boveda-tienda/`) y el código de la app están en la rama `claude/laughing-heisenberg-iuzjrk`. Por el `git log` tiene pantallas de Vender, Caja de hoy, Fiado, Productos y respaldo, y un APK debug. **No lo probé yo.**
- Esta rama tiene `AGENTS.md`, `DECISIONES.md`, `PLAN.md`, `FUNCIONES.json` y los dos archivos de esta carpeta.
- **Los archivos originales del catálogo sí los tengo yo** (el dueño los adjuntó en este chat). No los subo al repo: dos de las hojas incluyen un nombre de cliente y un teléfono de proveedor. Ver el otro documento.
- Lo que no hice: no puedo escribir en Obsidian de la laptop (no hay laptop conectada). Obsidian recibe esto cuando se trae esta rama con `git`.
