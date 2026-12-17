# 039 · Registro como facturas, Excel y ordenar productos (Grok, construye)

## 1. Registro (`historial.dart`)
Cada cobro es una venta entera, como una factura. `VentaHistorial` ya trae `numero` («Venta 12»), `recibidoCentavos`, y cada línea `precioCentavos` (`lib/datos/estadisticas.dart`).
- Arriba, tres botones: **Día / Semana / Mes** (semana de lunes a domingo). «Anterior» y «Siguiente» saltan al día, semana o mes con ventas más cercano. Título: «Hoy, jueves 17», «Del 14 al 20 de diciembre», «Diciembre de 2026».
- Los filtros (Vendido, Billetes, QR, Fiado) valen para el período elegido, con sus totales. Además: «8 ventas · en promedio Bs 24,50» (promedio en centavos enteros).
- En semana y mes, separado por día, con el total de cada día: «Jueves 17 · 8 ventas · Bs 196,00».
- Cada fila: «Venta 12 · 10:35», total, forma de pago y los productos resumidos.
- Al abrirla, como una factura: «Venta 12», día entero y hora, cada renglón con «2 × Bs 13,00 = Bs 26,00», total grande, forma, con cuánto pagó y vuelto, quién (si es fiado), y si está anulada, por qué.
- Un enlace a «Ver todo lo que vendiste» (por producto: `todo_vendido.dart`) del mismo período si es fácil. Se queda como está el registro por producto.

## 2. Excel del mes (`lib/datos/excel_mes.dart`)
Hojas nuevas, sin sacar ni cambiar las que hay:
- **«Ventas»** (primera hoja): un renglón por producto vendido, agrupado por venta: N.º de venta, Día, Hora, Producto, Cantidad, Precio (Bs), Subtotal (Bs), Total de la venta (Bs; solo en el primer renglón de cada venta, para que sumar la columna dé lo vendido), Forma, Pagó con (Bs), Vuelto (Bs), Quién, Estado (ANULADA: motivo). Lo anulado se ve, pero no suma: total vacío. Del más viejo al más nuevo. Última fila: Total, igual al «Vendido» de «Por día».
- **«Plata de la caja»**: Día, Hora, Qué (Puso, Sacó, Prestó, Le devolvieron), Entra (Bs), Sale (Bs), Quién, Nota, Estado (`plataCajonEntre`).
- **«Mercadería»**: lo que llegó: Día, Hora, Proveedor, Producto, Cantidad, Pagado (Bs; solo en el primer renglón de cada llegada), Estado (`llegadasEntre`).
«Anotaciones» ya tiene día y hora: dejala.

## 3. Ordenar
Archivo nuevo `lib/datos/orden.dart` con funciones puras y probadas:
- `enum Orden { abecedario, masVendidos, vendidosHacePoco, masHay, tamano, precio }`
- `int? tamanoDe(String nombre)`: saca el tamaño en mililitros o gramos: «2 L», «2,5 lt», «500 ml», «130 g», «1 kg», «2 litros». Sin tamaño: NULL.
- `List<ProductoVista> ordenar(lista, orden, {vendidos, ultimaVenta, stock})`: estable; lo que no se sabe (NULL) va al final; empates por nombre sin mirar tildes (`normalizar`).
Pieza nueva `lib/ui/piezas/ordenar.dart`: un botón «Ordenar: A a la Z» que abre una hoja con las opciones en palabras: «A a la Z», «Lo que más se vende», «Lo último que vendiste», «Lo que más hay», «Del más grande al más chico», «Del más barato al más caro». Recuerda lo elegido mientras la app esté abierta, por pantalla.
Usala en:
- **Productos:** para que al buscar «Coca-Cola» salgan ordenadas. Al buscar, si no eligió nada, el orden es: primero los que empiezan con lo buscado, y entre iguales, del más grande al más chico. Los números salen de `Estadisticas.vendidoEntre` (últimos 30 días) y `Libro.stock` (solo si elige «Lo que más hay»; en una sola pasada y mostrando que carga).
- **Vender:** el mismo botón, chico, sin empujar los productos hacia abajo ni romper favoritos ni «Otra cosa».
- **«Ver todo lo que vendiste» (`todo_vendido.dart`):** «Lo que más se vendió», «Lo que más plata dejó», «Lo último que vendiste», «Lo primero que vendiste», «A a la Z». Hoy lo primero vendido queda siempre arriba y lo nuevo se pierde abajo.

## 4. Cantidades grandes sin tocar «+» 24 veces
En `elegir_varios.dart` y `llego.dart`, tocar el número abre una hoja con el teclado de cantidad que ya existe (`TecladoCantidad` en `mercaderia.dart`) y «Listo». «−» y «+» siguen igual. En un pedido hay además «No sé cuántos».

**Tus archivos:** `elegir_varios.dart`, `llego.dart`, `historial.dart`, `todo_vendido.dart`, `productos.dart`, `vender.dart` (solo el botón de ordenar), `piezas/ordenar.dart`, `lib/datos/orden.dart`, `lib/datos/excel_mes.dart`, y pruebas: `test/datos/orden_test.dart`, `test/ui/beta25_registro_test.dart`, `test/datos/beta25_excel_test.dart` (la columna total de «Ventas» suma lo mismo que «Por día», con una anulada, una parcial, un QR y un fiado). **No toques** `cobrar.dart`, `caja_hoy.dart`, `inicio.dart`, `mercaderia.dart`.

## Reglas de siempre
- Leé `AGENTS.md`, `lib/ui/piezas/estilo.dart` y `lib/ui/piezas/avisos.dart`. La app trata de «vos», con palabras simples. Botones de 60 o más de alto. Nada se dice solo con color.
- Letra al 200 % en 360×800: nada se corta ni desborda. Todo lo de abajo lleva `SafeArea`.
- Plata en centavos enteros; nunca `double`. No cambies `lib/dinero/`, `lib/datos/` (salvo lo que diga «Tus archivos») ni `test/dinero/`. Si falta algo ahí, decilo en la respuesta.
- Conservá las `Key` que existen: hay pruebas que las usan. Nunca quites una comprobación de plata para que una prueba pase.
- Consola: solo `flutter test <archivo>` y `flutter analyze`, solos, sin `cd`, sin `|`. Otro comando corta la corrida. Para leer y buscar, tus herramientas; nada de git.
- Base y archivos de verdad van dentro de `tester.runAsync`. El aviso vive en el overlay: `tester.pump(const Duration(seconds: 11))` o `quitarAviso` antes de terminar.
- Terminá con `flutter analyze` limpio y tus pruebas en verde. Respuesta final: máximo 12 líneas, con lo que no pudiste hacer.
