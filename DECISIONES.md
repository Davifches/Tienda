# Decisiones

Formato: decisión, motivo, fuente. Una decisión se cambia agregando una nueva, no borrando la vieja.

## Adoptadas

**D-01 · Flutter + Drift (SQLite) + Riverpod, un solo teléfono, offline primero.**
Motivo: la tienda usa un solo Android (Honor X7C) y a veces sin internet; las reglas de dinero se pueden imponer en la base. Se descarta por ahora el plan alternativo (PWA + RxDB + Supabase + Loyverse): suma piezas externas y un POS ajeno para algo que acá es un libro de cuentas propio. Se revisa cuando toque sincronizar.

**D-02 · Dinero en `INTEGER` de centavos.** `double` se desvía (`4.35*100` da 434). Redondeo una sola vez. Fuente: informe Tarea 0, punto 1.

**D-03 · Movimientos e historial de precios append-only, impuestos por triggers de SQLite** (`BEFORE UPDATE` / `BEFORE DELETE` con `RAISE(ABORT)`). En Drift los triggers solo se pueden declarar en archivos `.drift`, no en tablas definidas en Dart. Un test que intente borrar o modificar un movimiento tiene que fallar.

**D-04 · Totales y saldos se calculan, no se guardan.**

**D-05 · `test/dinero/` es de Claude y de solo lectura para Grok.** Los agentes tienden a debilitar tests para que pasen. Cuando haya código: hook `PreToolUse` en Claude Code que bloquee ediciones a esa ruta. Revisión cruzada incluye la implementación.

**D-06 · `FUNCIONES.json`**: lista de funciones con `passes: false`; solo se marcan como hechas, nunca se borran. Evita declarar "listo" antes de tiempo y querer hacer todo de una vez.

**D-07 · Un dueño por archivo compartido** (tabla en `AGENTS.md`). Los worktrees solo posponen los conflictos. Grok entrega pantallas y datos en carpetas propias; se integra una rama por vez, con tests después.

**D-08 · Un solo archivo de reglas, `AGENTS.md`.** Grok lo lee; Claude Code lee `CLAUDE.md`, que solo importa `@AGENTS.md`. Las reglas de dinero van en el archivo raíz: las reglas con `paths:` se pierden al compactar.

**D-09 · Limpieza de datos con scripts deterministas**, no pasando filas por un modelo. Un reporte de dudosos para revisión manual. No se adoptan por ahora los MCP comunitarios para CSV (calidad NO VERIFICADA).

**D-10 · Migraciones de Drift con `make-migrations` y tests generados**, obligatorios en cada cambio de esquema. Es lo que evita perder historial al actualizar la app.

**D-11 · Herramientas oficiales de Flutter para agentes** (servidor MCP de Dart/Flutter, `flutter/agent-plugins`): se instalan cuando exista Flutter en el entorno de Claude. (14-dic: Flutter ya está en la nube; la instalación del plugin quedó pendiente de aprobación del dueño.)

**D-12 · Modelos en Grok.** Grok 4.7 (difícil/largo) y Composer 2.5 (mecánico), ambos del cupo semanal incluido. Nada de modelos de terceros dentro de Grok: se cobran aparte a precio de API desde crédito prepago, y no dan segunda opinión independiente. Fuente: docs de Grok Build, "Available models" y "Usage and limits".

**D-13 · Seguir trabajando tras el límite de uso (lo realista).** Las tareas programadas en la nube **no** se reanudan solas: si el límite se agotó, la ejecución se rechaza hasta el reset. Lo que sí funciona: mirar la hora del reset en `/usage`, programar una tarea única unos minutos después con un prompt que se baste solo, y tener todo commiteado y pusheado. Claude no puede leer el medidor desde la nube. Cada sesión termina con commit + push + `STATE.md`.

## D-14 — Primero mejorar a los agentes, después la tienda (2026-12-11)
El dueño reordenó: Fase 1 = mejorar a Claude y a Grok (herramientas, modelos combinados, memoria, comunicación); Fase 2 = preparar el proyecto; Fase 3 = construir. Ver `PLAN.md`. La limpieza de datos pasó a `tareas/grok-03-datos-tienda.md` (pausada).

## D-15 — Fase 2: Claude dirige, Grok también construye (2026-12-14)
Claude (Sonnet 5.5) es director y constructor base; Grok investiga, revisa y construye partes propias en su rama. Plan en `PLAN_CONSTRUCCION.md`. Entorno del proyecto en `.claude/` (hook que protege `test/dinero/` y `drift_schemas/`, subagentes con modelo fijo, 2 skills). Nivel de evidencia: D (criterio propio) salvo el hook, probado.

## D-16 — Primero app local, después envío semanal (2026-12-14)
La app funciona 100 % local; el envío automático semanal a Firebase Spark es la etapa 7. Supabase gratis descartado: se pausa tras 1 semana sin actividad. Ver `investigacion/RESULTADO_PARCIAL.md`. Nivel A para los límites; la prueba en el Honor está pendiente.

## D-17 — Repo público: solo código y documentos (2026-12-14)
Datos reales nunca en git. Ver `PRIVACIDAD.md`. Pasar a privado al terminar la app.

## D-18 a D-25 — Director técnico, etapas 0 y 1 (2026-12-14)
Detalle y nivel de evidencia en `PLAN_DIRECTOR.md`.
- **D-18** Dinero: máximo 2 decimales; con más, la app avisa en vez de redondear («1.234» puede ser mil). Afina D-02.
- **D-19** Firma del APK: clave propia desde el primer APK que se instale en el Honor, guardada fuera del repo. Si cambia la clave, actualizar obliga a desinstalar y se pierden los datos.
- **D-20** Respaldo local (exportar archivo) adelantado a la etapa 3.
- **D-21** Riverpod sin generación de código.
- **D-22** Productos: se editan nombre, foto, estado y favorito, pero no se borran. Cuentas: no se borran ni cambian de tipo. Movimientos y precios: solo agregar (triggers).
- **D-23** Consumo propio a precio de venta (provisional; decide el dueño).
- **D-24** Usuarios en la base: `abuela` e `importacion`. Solo ellos ponen precios (regla 3 impuesta en la base). El familiar no escribe.
- **D-25** `INSERT OR REPLACE` bloqueado (trigger por id repetido + `PRAGMA recursive_triggers = ON`): era un hueco real del append-only, encontrado por el revisor y probado.

## D-26 a D-28 — Etapa 2 (2026-12-15)
- **D-26** Precios importados: provisionales, `vigente_desde = 0`. Cualquier precio que ponga la abuela manda (regla 3). Ids de importación = UUID v5 del contenido + número de repetición: reimportar o reordenar no duplica.
- **D-27** Búsqueda de productos: el filtro de texto va en Dart (minúsculas y sin tildes); `lower()` de SQLite no entiende «Ó» ni «ñ».
- **D-28** El esquema v1 nunca se instaló en un teléfono: su dump se regeneró (estaba viejo) y la migración v1→v2 no trata códigos de origen repetidos. Desde el primer APK que se instale en el Honor, **ningún dump viejo se toca** y toda versión nueva lleva migración con test.

## D-29 y D-30 — Laptop, revisión de Grok (2026-12-15, madrugada)
- **D-29** Arreglos de la revisión de Grok `rev-01`: la caja no suma movimientos con `revisar_fecha = 1`; `porRevisarFecha` no cuenta anulados; `precioActual` desempata por `rowid`; saldo de una cuenta inexistente avisa; consumo propio solo a la cuenta `propia` y fiado solo a un `cliente`. Nivel A (tests que fallan sin el arreglo).
- **D-30** (provisional, lo puede cambiar el dueño) Anular = «eso se anotó mal, nunca pasó»: el movimiento sale de la caja **de su día**, no de la de hoy. Si un día hace falta una devolución real de plata, será un tipo de movimiento nuevo. Nivel D. Hallazgo 3 de Grok.

## D-31 — Dos repos y Grok como parte del equipo (2026-12-15, lo pidió el dueño)
`Tienda` sigue público (código y notas) y `Tiendiita` es el privado (datos reales). Los chats no vuelven a advertir sobre esto. Grok construye además de investigar, y puede haber varios a la vez. Reglas en `AGENTS.md`. Reemplaza de D-17 el «datos reales nunca en git» (ahora: nunca en `Tienda`) y el pasar a privado al terminar.

## D-32 a D-36 — Beta 2 (2026-12-15, Dirección)
Plan: `boveda-tienda/Historial/Plan de la beta 2.md`. Nivel D (criterio propio) salvo los conteos, hechos con script.
- **D-32** El catálogo va dentro del APK (`assets/catalogo/`, ignorado por git) y se carga solo. Motivo: ni el dueño ni la abuela manejan archivos. El APK con datos reales no se publica.
- **D-33** El catálogo de la app son los 340 `T-xxx`. Los `P-xxxx` solo aportan costos por unidad ya calculados (57); los que no tienen pareja quedan en una lista aparte.
- **D-34** No se importan las compras viejas (cambia `mensajes/009`): restarían de la caja de días en que no hay ventas anotadas.
- **D-35** «Monto suelto»: venta, fiado o consumo sin detalle, con un producto reservado «Varios» y el monto como precio de esa venta. No relaja las reglas de la base.
- **D-36** Precio confirmado = el vigente lo puso `abuela`. Confirmar agrega una fila con el mismo monto. Las referencias van en su propia tabla y nunca pasan a `precios`.

## D-37 a D-44 — Cobro, caja y facturas (2026-12-15, Dirección)
- **D-37** Cobro con vuelto: a la caja entra el total de la venta. El billete recibido no se guarda (no cambia ninguna cuenta). Square también ofrece montos ya preparados al cobrar en efectivo. Nivel D para el diseño.
- **D-38** Caja que debería haber = último conteo de plata + movimientos posteriores. El conteo es solo-agregar; la diferencia se muestra y no se corrige sola. Sin conteo: desconocida.
- **D-40** Anular algo anterior al último conteo no cambia la caja esperada: la app no sabe si salió plata. Avisa y pide contar de nuevo (mensaje 017).
- **D-41** Catálogo a largo plazo: lo mejora el uso, por etapas, y todo se puede hacer a mano. Desde que la abuela usa la app, manda su celular sobre los archivos de la laptop. Plan: `boveda-tienda/Planes/Plan del catálogo.md`.
- **D-42** Cobro con QR: la app muestra la foto del QR del banco, anota la venta y la abuela confirma mirando SU celular. No genera QR por venta: eso necesita conexión con un banco. OpenBCB (Banco Central) ofrece gratis QR y aviso de pago para instituciones y empresas; si una tienda de barrio puede entrar: NO VERIFICADO. La ASFI advierte de comprobantes falsos, por eso no alcanza con la pantalla del cliente. Fuentes: https://www.bcb.gob.bo/webdocs/files_noticias/CP-44%20LANZAMIENTO%20OPENBCB%20_OK.pdf y https://asfi.gob.bo/sites/default/files/2025-07/El%20uso%20del%20QR%20ha%20dinamizado%20el%20sistema%20de%20pagos%20en%20Bolivia.pdf
- **D-43** Estadísticas y consejo de compra se guían por lo vendido. El stock viejo no se carga (lo dijo el dueño); se ofrece contar 5 productos por semana y se puede saltar.
- **D-44** Reemplaza la parte de confirmar de D-42, por pedido de la abuela (cobra con Yape): la app no muestra ni genera QR y no pide confirmación. Solo «Venta en QR», que se ve en el historial y no suma a los billetes.
- **D-51** Reparto del trabajo (dueño, 17-dic): cerca de 70 % Grok y 30 % Claude. Claude se queda con esquema, plata, revisión y unión.
- **D-52** Caja (dueño, 17-dic): se abre a la mañana y se cierra a la noche, contando por billete y moneda. La app dice cuánto debería haber, la abuela cuenta y se comparan; la app nunca corrige sola.
- **D-53** Cobrar pasa siempre por la factura (dueño, 17-dic).
- **D-54** (17-dic, beta 2.4) Al fiar desde Vender también se pasa por la factura (extiende D-53).
- **D-55** Conteos de caja con momento (abrir, cerrar, otro) y billetes contados (esquema v7). «Debería haber» se calcula, nunca se guarda. Los conteos viejos quedan sin momento.
- **D-56** Lo pasado del cuaderno se reconoce por la nota «Del cuaderno»: suma a la deuda, no a lo vendido, ni a la caja, ni baja el stock.
- **D-57** (provisional) Anular una venta en billetes anterior a un conteo no mueve «Debería haber», y el conteo viejo se recalcula: la app no sabe si se devolvió la plata o fue un error al anotar. Pide contar de nuevo y ese conteo manda. Hallazgo 2 de `tareas/resultados/32-revision-beta24.md`.
- **D-58** Grok corre `flutter test` y `flutter analyze` en su carpeta (`--allow "Bash(flutter test*)"`, sin git). Un comando rechazado corta la corrida: decírselo en cada pedido.
- **D-59** Vuelto (beta 2.4, pedido del dueño): se anota con cuánto pagó cada venta en billetes (tabla `pagos_venta`, solo-agregar, esquema 8; vale la última fila). El vuelto se calcula. A la caja entra siempre el total de la venta: «me dio 3 más y le di 50» no la cambia. No se lleva la cuenta de qué billetes quedan: si no se anota cada moneda, saldría inventado; para eso está contar por billetes.
- **D-60** Abierto o cerrado = el conteo de abrir o cerrar del día; no hay otro botón aparte. Cerrado congela «Caja de hoy» y no frena una venta: si vende después, se avisa y puede «Abrir otra vez».
- **D-61** (beta 2.5, dueño; cambia el final de D-59) La app estima qué billetes y monedas hay: último conteo por billetes más todo lo anotado después (`cajonEstimado`). La suma es exacta e igual a «Debería haber»; con qué billete pagaron es lo más probable, por eso dice «más o menos» y contar la pone al día. No se guarda nada calculado. Contó solo el total, o salió más de lo que había = no se sabe, no se inventa.
- **D-62** El vuelto sale de lo que hay en esa caja, con la menor cantidad de piezas (`darCon`, comparado contra todas las combinaciones en las pruebas). Si no hay cambio justo, lo dice y ofrece qué pedirle al cliente.
- **D-63** (provisional, lo decide el dueño) Caja baja: menos de Bs 50 en total. Poco cambio: menos de Bs 20 en monedas y billetes de 10.
- **D-64** Plata puesta, sacada, prestada y devuelta va en `plata_cajon` (esquema 9, solo-agregar, con anulación). Un préstamo no es fiado: no entra en «Me deben».
- **D-65** «Salgo un rato» y «Ya volví» (`pausas`) no piden contar ni tocan la caja. Abrir y cerrar contando sigue siendo lo que vale (D-60).
- **D-66** Un pedido no mueve stock ni caja. Una llegada suma stock de varios productos y, si pagó, anota UNA compra con el total. Anular el pago anula la llegada y al revés. Sin costo por producto: la ganancia sigue sin calcularse por esa vía.
- **D-67** Número de venta («Venta 12»): se calcula por el orden en que se anotó. Nada se borra, así que no cambia.
- **D-39** Facturas de compra en la beta 3. El QR oficial trae NIT del emisor, CUF y número, no el total. Solo 87 de las 244 páginas escaneadas son facturas: la carga a mano y con foto es obligatoria, el QR ayuda. La app no guarda la clave del SIAT. Leer la página del SIN de forma automática: NO VERIFICADO.
- **D-45** Fiado (beta 2.3): cada pago guarda a qué fiado se aplicó (tabla `cobro_fiados`, solo-agregar, esquema 6). Un fiado «No me acuerdo» se guarda con la fecha marcada para revisar, no cuenta como venta de ningún día y se cobra primero. Al anular un fiado ya pagado se pregunta: «Le devolví la plata» o «Queda a su favor».
- **D-46** La venta a medias se guarda en un archivo del teléfono con su UUID: volver atrás o cerrar la app no la borra, y la misma venta no se anota dos veces.
- **D-47** Copias: la completa es un zip con cuentas y fotos, y se puede restaurar desde un archivo de afuera. Además hay una copia diaria de las cuentas en el teléfono (quedan 14). Un Excel por mes, solo para leer.
- **D-48** Sin actualización automática ni versiones en GitHub: lo decidió el dueño. El APK se pasa por el chat.
- **D-49** «Alcanza para N días»: días de historia de cada producto, desde su primera venta o llegada, mínimo 7 y máximo 14. Con menos de 7 avisa que es aproximado. El consejo de compra de verdad es [[Plan pedidos]], para la versión siguiente.
- **D-50** La letra crece con el teléfono hasta 150 % (130 % en los botones de Vender y en La cuenta), porque la de la app ya es grande y más la saca de la pantalla.

## Pendientes / no verificados
- Búsqueda en X: no estuvo disponible para la sesión de Grok. Nada de X está verificado.
- La sesión de Grok corrió con un modelo de terceros dentro de Grok Build (no con un modelo Grok). Revisar `/usage` por posible gasto de crédito prepago.
- Hooks de Grok Build: no investigados.
- Idempotencia con UUID para la sincronización: recomendación propia, sin fuente.
