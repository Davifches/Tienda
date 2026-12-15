# Revisión etapa 1 — reglas 1 a 9

Leí `tablas.drift`, `libro.dart`, `base_datos.dart`, `dinero.dart`, `test/reglas/*.dart` y `test/drift/esquema_test.dart`.

## Grave

Ninguno. Contra la base que crea la app no hay forma de pisar ni borrar un movimiento o un precio.

- `UPDATE` / `DELETE` los abortan los triggers (`tablas.drift:82-100`).
- `INSERT OR REPLACE` del mismo `id` lo aborta el `BEFORE INSERT` (`tablas.drift:104-114`), aunque `recursive_triggers` esté apagado.
- `REPLACE` con otro `id` y el mismo `anula_id`, o una segunda cuenta `propia`, solo lo frena el trigger de `DELETE`, y ese corre si `PRAGMA recursive_triggers = ON` (`base_datos.dart:24`). Los tests están en `libro_test.dart:115-151`.
- Regla 4: no hay columna de stock. Costo desconocido = `NULL`, no 0 (`tablas.drift:60`, `libro.dart:138`).
- Regla 5: `centavosDesdeTexto` no usa `double`; «1.234» avisa (`dinero.dart:39-44`). Tablas `STRICT`.
- Regla 7: el `CHECK` de estado son los cuatro valores (`tablas.drift:12-13`).
- Regla 3 hoy: nadie escribe un precio de venta solo. `registrarSalida` lo lee (`libro.dart:129`).
- Regla 9: `Uuid.v4()` más `CHECK` de forma (`libro.dart:45`, `tablas.drift:48-49`).

## Medio

### 1. Fecha marcada para revisar, si no es NULL, entra en la caja (regla 8)

`cajaEntre` filtra solo el rango (`tablas.drift:165-169`). No mira `revisar_fecha`. El comentario de la línea 171 dice que la dudosa no entra hasta revisarla. `porRevisarFecha` (`tablas.drift:172`) cuenta `fecha IS NULL OR revisar_fecha = 1` aunque el movimiento ya esté anulado.

Cómo se rompe:

1. Insertar un movimiento con fecha puesta (día adivinado) y `revisar_fecha = 1`. El `CHECK` lo permite (`tablas.drift:66`).
2. `cajaEntre` de ese día suma el monto.
3. Corregir la fecha o bajar el flag con `UPDATE` lo aborta `movimientos_sin_update` (`tablas.drift:82-85`).
4. `anular` lo saca de la caja, pero `porRevisarFecha` sigue en 1: lee `movimientos`, no la vista.
5. `Libro._insertar` siempre graba `fecha = ahora` y `usuario = abuela` (`libro.dart:223-232`). Por la puerta de escritura no se puede dejar la fecha ya revisada.

`libro_test.dart:482-498` solo prueba `fecha NULL`. Ese test pasa aunque la caja ignore el flag, porque `NULL` no cumple `fecha >= desde`.

Arreglo: en `cajaEntre`, `AND revisar_fecha = 0`. En `porRevisarFecha`, no contar los ya anulados. Para cerrar la revisión sin `UPDATE`: anular el importado e insertar otro con la fecha confirmada. Hoy `Libro` no tiene ese método.

### 2. Dos precios en el mismo milisegundo: la venta puede cobrar el viejo (reglas 2 y 3)

`precioActual` ordena `vigente_desde DESC, creado_en DESC` y no hay desempate (`tablas.drift:160-162`). `nuevoPrecio` usa el mismo `_reloj()` para los dos (`libro.dart:96-109`). Si empatan, SQLite no promete cuál devuelve.

Cómo se rompe:

1. Reloj quieto, o dos llamadas en el mismo milisegundo: precio 500 y después 800, mismo `vigente_desde` y mismo `creado_en`.
2. `registrarSalida` puede guardar 500. El 800 queda en el historial, pero no rige.
3. Reloj hacia atrás: el precio viejo tiene `vigente_desde` mayor. Al volver la hora, gana el viejo.

`libro_test.dart:191-195` adelanta el reloj 1000 ms, así que no ve el empate.

Arreglo: `ORDER BY vigente_desde DESC, creado_en DESC, rowid DESC`.

### 3. Anular un movimiento viejo cambia la caja de ese día y no la de hoy (regla 6)

La vista saca al original y no mete la anulación (`tablas.drift:144-149`). La anulación lleva la fecha de hoy (`libro.dart:223`) y no entra en ninguna caja.

Cómo se rompe:

1. Día 1: venta de 5000 centavos. Caja del día 1 = 5000.
2. Día 2: `anular` esa venta (se devolvió la plata hoy).
3. Caja del día 1 = 0. Caja del día 2 = 0. El cajón de hoy bajó y el reporte no lo muestra.

El saldo no tiene este problema: no filtra por fecha. `libro_test.dart:444-465` anula dentro del mismo rango, así que da 1100 con los dos modelos.

Arreglo, si la caja es el cajón: el original sigue en su fecha y la anulación es el contra-asiento en la suya (venta anulada resta; gasto anulado suma). La fila de anulación no copia el tipo del original: `cajaEntre` tiene que ir a buscarlo. Si la intención es «esa venta nunca existió», el código está bien; la pantalla tiene que decirlo para que ella no busque la salida hoy.

### 4. El esquema v1 guardado no es el que crea la app, y el test no lo mira

La app crea `movimientos_sin_reemplazo`, `precios_sin_reemplazo` y `cuentas_sin_cambiar_tipo` (`tablas.drift:104-114` y `:121-125`) y la vista con columnas explícitas (`tablas.drift:144-146`).

En `drift_schemas/base_datos/drift_schema_v1.json` esos tres triggers no están. La vista guardada es `SELECT m.*` (`drift_schema_v1.json:691` y `:1008`).

`esquema_test.dart:9-15` dice que compara contra ese JSON. `validateDatabaseSchema()` de drift_dev 2.36 no abre el archivo: arma otra base con `createAll` y la compara con la abierta. El test pasa con el JSON viejo.

Cómo se rompe después:

1. Una v1 armada desde ese JSON no tiene los tres triggers y usa `SELECT m.*`.
2. En esa v1, con `recursive_triggers` apagado, `INSERT OR REPLACE` del mismo id borra el movimiento.
3. Al migrar a v2, un `CREATE TRIGGER` de algo que la base de la app ya tiene hace fallar la apertura.

Arreglo: volver a volcar el esquema y hacer que el test falle si el JSON no trae esos triggers. La base que crea la app hoy sí los tiene; no hace falta cambiar los triggers.

## Bajo

### 5. El saldo de una cuenta que no existe es 0

`saldoCuenta` (`tablas.drift:153-157`, `libro.dart:198`) hace `coalesce(sum(...), 0)`. Un id mal copiado devuelve 0, igual que «no debe nada».

Cómo se rompe: `saldoCuenta` de un UUID que no está en `cuentas` → 0.

Arreglo: si no hay fila en `cuentas`, lanzar `ReglaRota`.

### 6. Fiado y consumo no miran el tipo de cuenta

`registrarSalida` solo pide que haya cuenta (`libro.dart:135-137`). Un consumo puede anotarse a un cliente y un fiado a la cuenta propia. El saldo suma los dos tipos igual (`tablas.drift:154`): el número no cambia, el tipo queda mal. Un cobro a la cuenta propia sí sube la caja (`tablas.drift:166`).

Cómo se rompe: `registrarCobro` de 700 sobre la cuenta propia, sin que haya entrado plata al cajón → caja +700.

Arreglo: consumo solo contra `propia`, fiado solo contra `cliente`. Decidir si un cobro a la propia es efectivo. Hoy el SQL dice que sí.

## No pude comprobar:

- `flutter test` y `flutter analyze`: en esta laptop no hay Flutter. No corrí los tests ni la prueba de mutación.
- Que `recursive_triggers` y `foreign_keys` sigan activos en el isolate de `drift_flutter`. En el código, `beforeOpen` los pone (`base_datos.dart:21-24`).
- El desborde de `montoLinea` cerca de 2^63, y si un `sum()` que pasa a `REAL` hace tirar o truncar `row.read<int>`. Con montos de la tienda no se llega.
- La base en un Android. `sqlite3` 3.9.3 (el de `pubspec.lock`) trae SQLite 3.54, que tiene `STRICT`. No vi si el teléfono carga esa biblioteca.
