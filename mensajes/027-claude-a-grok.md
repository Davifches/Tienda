# 027 · Cobrar pasa siempre por la factura (Grok, construye)
Leé: `AGENTS.md`, `lib/ui/piezas/avisos.dart`, `lib/ui/vender.dart`, `lib/ui/cuenta_venta.dart`, `lib/ui/cobrar.dart`, `lib/ui/venta_guardada.dart`.

## Qué tiene que pasar
1. En Vender, **«Cobrar» abre siempre la factura** (la cuenta que ya existe en `cuenta_venta.dart`): foto, nombre, cantidad con − y +, precio, subtotal y TOTAL grande. Ahí ella revisa por segunda vez y corrige. Con **«Está bien, cobrar»** pasa a «¿Con cuánto te paga?». No se puede saltar. Al volver atrás desde el cobro se vuelve a la factura; desde la factura, a Vender, sin perder nada.
2. **Al fiar desde Vender, lo mismo:** factura primero, botón «Está bien, fiar».
3. Si en la factura se saca todo, no se puede cobrar: se vuelve a Vender.
4. No pedirle dos facturas: si entró a la factura tocando la cuenta, «Está bien, cobrar» va directo al cobro.
5. Evitar doble toque: una venta se anota una sola vez (el `grupoId` de hoy se respeta).
6. Cambiar todos los `showSnackBar` de estos archivos por `avisar(...)`: verde «Cobraste Bs 20» con detalle del vuelto («Vuelto: Bs 5») y el botón «Me equivoqué» donde ya existe; amarillo para atención; rojo para «No se anotó. Prueba otra vez.». Conservá las `Key` de hoy en el botón (`claveBoton`).

Copia nueva, no inventes lógica de plata: usá las funciones del libro que ya se usan.
**Palabras** (de `tareas/resultados/26-director-creativo.md`, aprobadas; la app trata de «vos»):
«Otra cosa» en Vender → «Pan o caramelos» (misma función).

**Tus archivos:** `vender.dart`, `cuenta_venta.dart`, `cobrar.dart`, `venta_guardada.dart`, y las pruebas `test/ui/venta_test.dart`, `venta_qr_test.dart`, `cobrar_test.dart`, `venta_guardada_test.dart`, `arreglos_beta2_test.dart`, `arreglos_beta23_test.dart`, `beta23_plata_ui_test.dart` (solo para agregar el paso de la factura o buscar el aviso nuevo, nunca para quitar una comprobación de plata), y uno nuevo `test/ui/beta24_factura_test.dart`.
**No toques** nada más (ni `lib/datos/`, ni `test/dinero/`, ni `avisos.dart`).

Letra al 200 % en 360×800: nada se corta. Estilo: `Estilo` y `botonGrande` de `piezas/estilo.dart`.

## Consola
Solo `flutter test <archivo>` y `flutter analyze`, solos, sin `cd`, sin `|`. Otro comando corta la corrida (para leer y buscar, tus herramientas; nada de git).
En pruebas: archivos y base de verdad van dentro de `tester.runAsync`; usar `AlmacenVentaMemoria`; el precio existe antes de la venta; el aviso vive en el overlay: dejalo cerrar (`tester.pump(const Duration(seconds: 11))`) o usá `quitarAviso` antes de terminar.
Terminá con `flutter analyze` limpio y tus pruebas en verde. Respuesta final: máximo 15 líneas (qué hiciste, pruebas que cambiaste y por qué, qué quedó).
