# 034 · Anotar varios productos juntos, como una factura (Grok, construye)
El dueño vio «Deuda vieja»: cada renglón acepta un solo producto y hay que crear otro renglón por cada uno. Quiere tocar varios productos seguidos y ver una factura, como si fuera a cobrar.
Leé: `AGENTS.md`, `lib/ui/del_cuaderno.dart`, `anotar_fiado.dart`, `fiado_piezas.dart` (`elegirProducto`), `cuenta_venta.dart` (cómo se ve la factura), `lib/ui/piezas/`, y en `lib/datos/libro.dart` `registrarDelCuaderno` y `registrarFiado` (aceptan varios productos en un mismo grupo).

## Qué tiene que pasar
1. **Pieza nueva `lib/ui/elegir_varios.dart`:** pantalla para elegir varios. Buscador arriba, lista con foto, nombre (`nombreVisible`) y precio. Cada toque suma 1 y el renglón muestra la cantidad con «−» y «+» grandes (60 o más). Abajo, fija: «3 productos · Bs 24,50» y el botón «Listo». Recibe lo ya elegido y devuelve producto → cantidad. Volver con algo cambiado no lo pierde callado: pregunta o lo devuelve. Un producto sin precio no se suma: avisa «Todavía no tiene precio. Anotalo como monto.».
2. **`del_cuaderno.dart` (Deuda vieja):** ya no hay «Renglón 1». Es una factura: botón grande «Agregar productos» (abre la pieza), debajo cada producto con foto, «− 2 +», precio × cantidad y su total; botón «Agregar un monto» para lo que no sabe qué era (puede poner varios montos, cada uno con «Quitar»). Abajo «Total» grande y «Guardar». Sigue el aviso de que no cuenta como venta de hoy.
   Al guardar: todos los productos en UNA sola llamada a `registrarDelCuaderno` (un grupo); cada monto suelto en la suya. Todo en una transacción, como ahora. `CuadernoGuardado` sigue igual para poder deshacer. Dos toques en Guardar no anotan dos veces.
3. **`anotar_fiado.dart`:** «Agregar un producto» pasa a «Agregar productos» y usa la misma pieza. El resto no cambia.
4. **Arreglos de la revisión 033:** `contar.dart:111`: con `_cantidad` null, «−» no hace nada (hoy pone 0). `mercaderia.dart:782`: vacío se muestra «—», no «Bs 0». Con su prueba.

**Tus archivos:** los nombrados y sus pruebas en `test/ui/` (más `beta24_varios_test.dart`, nueva). **No toques** `lib/datos/`, `test/dinero/`, `cobrar.dart`, `caja_hoy.dart`, `inicio.dart`, `historial.dart`.

## Consola
Solo `flutter test <archivo>` y `flutter analyze`, solos, sin `cd`, sin `|`. Otro comando corta la corrida (para leer y buscar, tus herramientas; nada de git).
Base y archivos de verdad van dentro de `tester.runAsync`. El aviso vive en el overlay: `tester.pump(const Duration(seconds: 11))` o `quitarAviso` antes de terminar.
Letra al 200 % en 360×800: nada se corta ni desborda. La app trata de «vos».
Terminá con `flutter analyze` limpio y tus pruebas en verde. Nunca quites una comprobación de plata para que pase. Respuesta final: máximo 12 líneas.
