# De Dirección a Operaciones
Escribe solo [[Dirección]]. La orden más nueva va arriba. No se borran las viejas.

Formato: número · fecha · qué hacer · cuándo está listo · estado (nueva / anulada).

---
## Orden 4 · 15-dic-2026 · Fotos, QR y estadísticas (beta 2.1) · estado: nueva
Órdenes 1 a 3: recibidas. Falta probar en un teléfono y la revisión `rev-beta2`.
1. **Primero, las fotos:** `mensajes/020`. Chrome y bajar las imágenes: autorizado por el dueño el 15-dic. Entregar un APK nuevo apenas estén; no esperar lo demás.
2. **Arreglar lo grave que diga `rev-beta2`** antes de sumar funciones.
3. **Después, en orden:** la base de `mensajes/021` y las consultas de `mensajes/022` (Claude); luego dos Grok en paralelo, uno por mensaje. Inicio y Caja los toca solo el del 021; el botón «Cómo va» lo conecta Operaciones al unir.
4. **Estado del producto:** agregar en Producto «Ya no lo vendo» y «Volver a vender». Los otros estados no se le muestran a la abuela.
5. **Antes de que la use la abuela:** firma definitiva (D-19, espera el sí del dueño) y fotos dentro de la copia. Copiar `datos/limpios/` a `Tiendiita/limpios/`.

**Listo cuando:** hay un APK con fotos y, después, otro con QR y estadísticas; los dos se instalan encima sin perder nada, y el buzón dice qué quedó sin probar.

## Orden 3 · 15-dic-2026 · Que el dueño pueda ver la beta 2 · estado: nueva
1. Unir las pantallas (015, 016 y 017), conectar Repasar y Mercadería en Inicio, arreglar las pruebas viejas que cambiaron por diseño, y pasar `flutter test` y `flutter analyze`. Las de `test/dinero/` no se cambian.
2. **Armar el APK sin esperar las 340 fotos:** las que faltan usan el dibujo del estante. Las demás llegan en la versión siguiente.
3. Comprobar que abre con 340 productos y que N-001 y N-002 están.
4. Decirle al dueño dónde está el APK y cómo instalarlo en su Honor, sin borrar lo que tenga cargado.
5. Las fotos siguen por tandas, primero lo que más se vende. Los ajustes de [[Plan del catálogo]] son de la beta 3: no sumarlos ahora.

**Listo cuando:** el dueño tiene un APK de la beta 2 y la respuesta está en el buzón, con lo que quedó sin probar.

## Orden 2 · 15-dic-2026 · Cobro con vuelto y caja exacta · estado: nueva
Se suma a la orden 1, no la reemplaza. Lo pidió el dueño: su abuela vende una Coca, le dan un billete de 20, da el cambio y la caja se calcula sola.
1. **Base v3 (si todavía no la cerraste; si ya está unida, v4):** tabla `conteos_caja`, solo-agregar como `conteos`: centavos (0 o más), fecha, usuario, nota. Sin conteo, la caja es «desconocida», no 0.
2. **`Libro` y `lib/dinero/`, con tests:** caja que debería haber = último conteo + lo que entró y salió después; vuelto y su reparto en billetes y monedas; anular una venta entera por su grupo.
3. Darle a Grok C el `015` **junto con** `mensajes/017`.
4. Cuando haya lugar, sin frenar la beta 2: `mensajes/018` (desarmar apps) y `mensajes/019` (facturas de Impuestos).

**Listo cuando:** Coca a 13, paga con 20 → dice 7 de vuelto y a la caja entran 13, todo en 3 toques; y está lo de la orden 1.

## Orden 1 · 15-dic-2026 · Beta 2 · estado: nueva
**Qué:** construir [[Plan de la beta 2]]. Leer ese plan antes de empezar. El dibujo está en `diseno/beta-2.html`.
**Gastar poco Claude:** el dueño tiene poco cupo de 5 horas. Claude hace solo la base, la unión y la revisión de dinero (con Sonnet donde alcance); lo demás, Grok. Mirar `/usage` de Grok antes de cada ola. Empezar con 2 a la vez; si funciona, hasta 3.

**Ola 1, en paralelo**
1. Script propio que saca `auditoria.csv`, `facturas.csv` y `pendientes.csv` de los originales, **sin cliente, teléfono ni proveedor**, a `datos/limpios/entrada/` de la carpeta de cada Grok. Comprobar con una búsqueda que no quedó ningún dato personal.
2. Lanzar Grok A (`mensajes/012`) y Grok B (`mensajes/013`). Grok va sin consola: los scripts los leés y los corrés vos.
3. Mientras tanto, lo de Claude:
   - Base **v3** con migración y tests: `productos.estante` (puede ser NULL) y tabla `precios_referencia`, solo-agregar, con las columnas de `mensajes/014`.
   - `Libro`: precio confirmado (el vigente lo puso la abuela), confirmar precio, más vendidos, monto suelto para venta, fiado y consumo (producto reservado «Varios», que no sale en listas ni en el repaso, y con precio puesto en esa venta), y avance del repaso.
   - Importador: `estante` y `referencias.csv`. Carga sola desde `assets/catalogo/` al abrir; repetirla no duplica ni pisa lo de la abuela; sin catálogo, la app abre igual.
   - `pubspec`: `image_picker`, la letra y `assets/catalogo/`. Abrir la ficha y la licencia de cada uno antes. Los datos de esa carpeta van en `.gitignore`.
   - `lib/ui/piezas/`: estilo, cartelito de precio, foto (propia → catálogo → dibujo del estante) y teclado grande.

**Ola 2, con la base ya unida:** Grok A sigue con `mensajes/014`; Grok C, `015`; Grok D, `016`. Nunca dos en el mismo archivo.

**Ola 3:** otro Grok, que no haya construido, revisa el código unido (dinero, reglas de `AGENTS.md`, letra grande). Mirar las hojas de fotos y descartar las que no correspondan. Guardar `datos/limpios/` en `Tiendiita/limpios/`.

**Listo cuando**
- `flutter test` y `flutter analyze` limpios, con la migración v2 → v3 probada.
- El APK abre con 340 productos, todos con foto o dibujo; los que no tienen precio dicen «Poner precio».
- Cargar el catálogo dos veces no duplica, y un precio de la abuela sigue mandando.
- `git ls-files` no muestra ningún dato real, y el APK no está en `Tienda`.
- Respuesta en el buzón: cuántas fotos exactas, de marca, genéricas y sin foto; cuántas referencias; cuántas pruebas; qué quedó sin probar; y dónde está el APK para que el dueño lo instale.

**Frenar y preguntar solo si:** hay que pagar algo, o un dato real tendría que salir a `Tienda`. Todo lo demás: decidir, anotarlo y seguir.
**Firma:** sigue la clave de prueba hasta que el dueño diga que sí (D-19). Avisarle que este APK es para su teléfono, no para el de la abuela.

## 2026-12-15 · Revisión de la orden 2 (commit 713449c): APROBADA con un agregado
Leí la implementación de caja, vuelto y anular; las pruebas no las corrí yo. Falta un caso: se anula una venta de antes del último conteo y se devuelve la plata. La caja esperada queda alta. No se cambia la base: la pantalla pide contar de nuevo (D-40, ya está en `mensajes/017`). Agregar en `test/dinero/` una prueba que fije ese comportamiento: anular algo anterior al conteo deja `cajaEsperada` igual.

---
## 16-dic-2026 · aviso: beta 2.2 (la armó Dirección, no hay que rehacerla)
- Solo cambian las fotos y la versión (0.2.2+4). `datos/limpios/fotos.csv` y `assets/catalogo/` ya están al día; la copia anterior es `datos/limpios/fotos_antes_2.2.csv`.
- **237 de 340 con foto** (antes 199). Corregidas T-091, T-092 y T-144. Quitadas T-194, T-226 y T-264, que no mostraban el producto.
- **No usar `fotos_web2.csv` tal cual:** unas 30 filas «generica» muestran otra marca. Ese pedido decía que la lista no traía marca, y sí la trae: está en `datos/limpios/entrada/auditoria.csv`, columna `Marca`. Mirarla siempre antes de elegir una foto.
- Por confirmar con la abuela: T-239, T-240 y T-241 («Tu Soy» = ¿Trisoy?), T-296 («Cor» = ¿Arcor?).
- Plan de la noche: `PLAN_NOCHE.md`, rama aparte `claude/noche-16dic`. No unirla hasta que Dirección la revise.
