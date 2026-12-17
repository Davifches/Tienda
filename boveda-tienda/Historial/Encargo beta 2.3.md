# Encargo: beta 2.3 (lo que vio el dueño probando la 2.2)

Escrito el 16-dic-2026 por Dirección (chat anterior). Es para el chat nuevo, que ahora es **Dirección**.
Las causas se leyeron en el código; **nada de esto está arreglado todavía** y nada se reprodujo en un celular.

## Cómo estamos
- Beta 2.2 (`0.2.2+4`): `C:\Users\59172\Documents\Tienda-apk\tienda-beta2.2.apk`. 298 pruebas OK. 237 de 340 productos con foto. El dueño la está probando.
- Rama: `claude/laughing-heisenberg-iuzjrk`. Firma: todavía la de prueba.
- Le gustó: repasar precios («mi abuela puede hacerlo como si estaría jugando»), agregar productos, «Llegó mercadería» y «Cómo va». No cambiarles la idea.

## Cómo trabajar (lo pidió el dueño)
- El código lo hacen **chats nuevos de Sonnet**. Dirección reparte, revisa y une. Nada de Opus para programar.
- Cuidar el límite de 5 horas: máximo 2 chats a la vez, cada uno en su worktree y su rama. Dos chats no tocan los mismos archivos.
- Primero la prueba que falla, después el arreglo. Al final `flutter analyze` y `flutter test` completos. No editar pruebas existentes de `test/dinero/`.
- Al unir todo: subir versión, armar la beta 2.3 y pasarle la ruta al dueño con qué probar.
- Hablarle corto y simple. No gastar dinero extra. No crear PRs.

## Chat A: Vender
Archivos: `lib/ui/vender.dart`, `monto.dart`, `estantes.dart`, `cobrar.dart`, y los textos de `historial.dart`.

1. **Bug principal: al volver se borra la venta.**
   - Qué pasó: ya tenía todos los productos, tocó volver y perdió la cuenta. Caso real: el cliente dice «no me alcanza, deme solo uno» y hay que sacar cosas, no empezar de nuevo.
   - Causa: la venta (`VentaEnCurso`) vive dentro de `PantallaVender`. Al salir al inicio se destruye, sin avisar. Volver desde «Cobrar» a «Vender» sí la conserva, según el código: confirmarlo con una prueba.
   - Arreglo: guardarla fuera de la pantalla. Al volver a Vender, sigue ahí. En Inicio, que se note: «Seguir la venta · Bs 23,50». Se vacía solo al cobrar, fiar, anotar para la casa, o con «Vaciar» (que pregunta antes).
   - Recomendado: que aguante también si Android cierra la app (un archivo chico, fuera del historial: una venta sin cobrar no es un movimiento).
2. **Ver la cuenta como una factura.** Hoy no hay dónde ver la lista: para sacar algo hay que buscar el producto otra vez entre las fotos. Hacer una pantalla tipo ticket, que se abre tocando el total y antes de cobrar: foto chica, nombre, cantidad, precio, subtotal, − y + grandes, quitar, total abajo y «Cobrar». No decir que es una factura legal: es «La cuenta».
3. **El botón de vender cuesta.** En la tarjeta (`_Ficha`) solo responden la foto y el nombre; el precio y el espacio vacío no hacen nada, y el + recién aparece después del primer toque. La foto mide 76 en una tarjeta de 330 de alto. Hacer: toda la tarjeta suma 1, foto más grande, botón «Agregar» siempre a la vista, y que se note el toque (vibración corta y el número que cambia).
4. **Buscar dentro de un estante esconde productos.** Si está parada en «Bebidas» y busca arroz, dice «No encontré ese producto», porque busca solo en ese estante. Buscar siempre en todo y mostrar de qué estante es cada uno.
5. **Palabras.** El dueño no entendió dos:
   | Hoy | Propuesta |
   |---|---|
   | De siempre | Lo que más vendo |
   | Monto suelto | Otra cosa |
   | Para caramelos, pan o algo sin cargar | Pan, caramelos o algo que no está en la lista |
   | Suelto Bs 2,00 | Otra cosa Bs 2,00 |
   «Estantes» sí se entiende: se queda. Cambiarlo igual en el historial y en las estadísticas. Revisar el resto de los textos con la misma regla: que lo entienda alguien que nunca usó la app.

## Chat B: Fiado
Archivos: `lib/ui/fiado.dart`, `lib/datos/` (libro y esquema). Único chat que toca el esquema.

1. **No se puede agregar un fiado desde «Fiado».** Hoy un cliente nuevo solo se crea en medio de una venta, y «Deuda de antes» está escondida dentro del cliente. Con la lista vacía no hay ningún botón. La abuela ya tiene muchos fiados en su cuaderno y los tiene que cargar ella, sin pedirle nada a nadie.
   - Botón grande «Anotar un fiado»: elegir o crear a la persona → productos o solo el monto → fecha (hoy, u «otro día») y una nota corta opcional.
   - Que pueda cargar varios seguidos, para pasar el cuaderno.
   - Si el nombre ya existe o se parece, avisar antes de crear otro (hoy permite repetidos). Buscador cuando haya muchos.
2. **Elegir qué fiado paga.** Tocar «Me pagó» → ver la lista de sus fiados pendientes → marcar cuáles paga (o «Todo») → la app suma → billetes o QR. También tiene que poder pagar una parte.
   - Hoy el pago baja el total sin decir qué fiado es. Para guardarlo hace falta una tabla nueva que una pago con fiados, solo-agregar (esquema v6, con su migración y sus pruebas). El saldo se sigue calculando; nada se borra.
3. Los que no deben nada, aparte: hoy salen bajo «Clientes que me deben» con Bs 0.
4. Poder anular un fiado o un pago mal anotado desde la cuenta, con motivo.

## Chat C: Repasar fotos (después de A, porque los dos tocan Inicio)
Igual que «Repasar precios», un producto por vez y se puede dejar para otro día:
- **Sin foto** (103 hoy): «Sacar foto» / «Después».
- **Con foto del catálogo:** «¿Es este?» → «Sí» / «No, sacar otra» / «No es, quitar la foto» / «Después».
- Avance a la vista: «120 de 340 listos». Que no repita lo ya confirmado.
- Para recordar lo confirmado alcanza con la tabla `ajustes`, sin cambiar el esquema. Ahí también se anota qué foto del catálogo no va, para que se muestre el dibujo.
- **Antes de dárselo a la abuela:** las fotos que saque tienen que entrar en la copia de seguridad. Hoy no entran. Es el bloque 1 de `PLAN_NOCHE.md`.

## Buscar más errores como estos
Un chat de Sonnet que **solo lee** y entrega una lista, antes o en paralelo de A y B:
- Recorrer cada pantalla preguntando: ¿qué pasa si toca volver acá?, ¿se pierde algo?, ¿cómo saca una cosa?, ¿la primera vez, vacía, qué hace?, ¿cada palabra se entiende?
- Comparar esos mismos flujos con apps de venta y de fiado conocidas, con fuente. Aprovechar lo que ya hay en `Documents/Tienda-grok/tareas/resultados/`: `inv-01-apps-parecidas.md` e `inv-02-usabilidad-mayores.md` (rama `grok/ui-datos`).
- Ya visto, para confirmar: «Para la casa» se anota con un solo toque, sin preguntar ni ofrecer deshacer. «Fiado» tampoco ofrece «Me equivoqué» después de anotar.
- Mirar si «Llegó mercadería», «Contar» y «Gasté» pierden lo escrito al volver.

## Lo que queda para después
- `PLAN_NOCHE.md`: copia con fotos, restaurar desde un archivo, cierre del día. No se corrió ni se programó: el dueño no contestó si lo quería.
- Facturas de proveedores por QR/NIT, deudas con proveedores y ganancias.
- Firma definitiva: falta que el dueño corra el comando (todavía no existe `Documents\Tienda-firma`). Cambiarla obliga a desinstalar una vez. Las claves nunca van al repo.
- Marcas para preguntarle a la abuela: «Tu Soy» ¿es Trisoy?, puré «Cor» ¿es Arcor?
- Letra Atkinson: pregunta pendiente de Operaciones.

## Cambios del dueño (16-dic, chat de Dirección; mandan sobre lo de arriba)
- **Nombres:** «De siempre» → «Más vendidos» («Lo que más vendo» le pareció largo). «Monto suelto» → «Otra cosa».
- **Buscador:** siempre en toda la tienda, por nombre. No mostrar el estante en los resultados.
- **Actualización automática: NO.** No quiere versiones en GitHub. El APK se le pasa por el chat. No volver a proponerlo.
- **Repasar fotos (Chat C):** confirmado, igual que «Repasar precios», para lo que no tiene foto y para la foto que no corresponde. Además, en cualquier producto tiene que poder decir «La foto está mal» sin esperar al repaso. Es para los primeros meses: cuando no queda nada por repasar, el botón deja de llamar la atención.
- **Copia (Chat D, entra en la 2.3):** fotos adentro de la copia, restaurar desde un archivo de afuera (WhatsApp, Drive, Descargas) y copia automática en el teléfono. Además, **un Excel por mes** que se arma solo y se comparte con un toque. Que se mande solo, sin tocar nada, pediría conectar una cuenta de Google: no se hace ahora.
- **Otras mejoras:** pidió que busquemos y hagamos mejoras que no nombró, y contarle cuáles.
- **Facturas con NIT:** quiere traer el historial de compras de la abuela o leer el QR. La consulta web del SIN existe; qué datos devuelve y si la app puede leerlos: NO VERIFICADO. Hace falta una captura de lo que sale al escanear una factura real. La clave de Impuestos no va en la app. No frena la 2.3.

Tandas: 1) Vender + Fiado · 2) Copia y Excel + otras pantallas · 3) Repasar fotos + arreglos finales.
- **Excel del mes:** hojas Por día, Por semana, Productos (cuánto salió de cada uno), Fiado y Todas las anotaciones. Es una copia para leer: las cuentas salen siempre de la base del teléfono.
- **Cuánto comprar:** no entra en la 2.3. Ver [[Plan pedidos]].
