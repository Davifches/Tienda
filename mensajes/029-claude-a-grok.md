# 029 · Fiado como los contactos de WhatsApp (Grok, construye)
Leé: `AGENTS.md`, `lib/ui/piezas/avisos.dart`, `estilo.dart`, `lib/ui/fiado.dart`, `anotar_fiado.dart`, `me_pago.dart`, `fiado_piezas.dart`, y en `lib/datos/libro.dart` solo las funciones que uses: `crearCuenta`, `clientesParecidos`, `saldosClientes`, `registrarFiado`, `registrarDelCuaderno`, `registrarPago`, `fiadosPendientes`, `movimientosDeCuenta`.

## Qué tiene que pasar
1. **Lista de personas:** inicial en un círculo de color, nombre y lo que debe («Debe Bs 35» / «No debe nada»). Primero las que deben. Buscador arriba (sin tildes ni mayúsculas).
2. **«Agregar persona»:** solo el nombre y listo, aunque no deba nada. Si hay parecidas: «Ya está Ana Pérez. ¿Es la misma persona?». Al guardar se abre la persona. No más monto obligatorio.
3. **La persona:** cuánto debe bien grande, su historia (fecha, qué, cuánto) y dos botones grandes abajo: **«Anotar lo que se llevó»** y **«Me pagó»**. Más chico, aparte: **«Pasar del cuaderno»**. Si no debe nada, «Me pagó» apagado con una frase que lo explique.
4. **«Pasar del cuaderno»** (pantalla nueva `lib/ui/del_cuaderno.dart`): cargar deudas viejas. Muchos renglones seguidos para la misma persona, cada uno un producto (con su cantidad) o solo un monto, sin cerrar cada vez; total abajo; un solo «Guardar». Arriba dice: «Esto es deuda vieja: no cuenta como venta de hoy». Usa `registrarDelCuaderno`. Al guardar, avisar y seguir en la misma persona. Salir con renglones sin guardar: preguntar.
5. **«Me pagó»** con **«Todo (Bs 35)»** y **«Una parte»** a la vista desde el principio. Con una parte, antes de guardar se lee: «Paga Bs 20. Queda debiendo Bs 15». Billetes o QR igual que hoy. Elegir qué fiados paga sigue, pero como opción secundaria.
6. Avisos: `avisar(...)` en vez de `showSnackBar`: «Ana te pagó Bs 20», detalle «Todavía debe Bs 15» o «Ya no te debe nada». «Me equivoqué» donde ya existe.
7. Un toque doble no anota dos veces.

**Palabras** (de `tareas/resultados/26-director-creativo.md`, aprobadas; la app trata de «vos»):
los puntos 17, 18 y 19 de la lista 3.

**Tus archivos:** `fiado.dart`, `anotar_fiado.dart`, `me_pago.dart`, `fiado_piezas.dart`, `del_cuaderno.dart`, `test/ui/fiado_test.dart`, `test/ui/beta24_fiado_test.dart` (nueva), y en `pantallas_test.dart`/`beta23_plata_ui_test.dart` solo lo del fiado. **No toques** nada más (ni `lib/datos/`, ni `test/dinero/`).

## Consola
Solo `flutter test <archivo>` y `flutter analyze`, solos, sin `cd`, sin `|`. Otro comando corta la corrida (para leer y buscar, tus herramientas; nada de git).
En pruebas: archivos y base de verdad van dentro de `tester.runAsync`; el precio existe antes de la venta; el aviso vive en el overlay: dejalo cerrar (`tester.pump(const Duration(seconds: 11))`) o usá `quitarAviso` antes de terminar.
Letra al 200 % en 360×800: nada se corta ni desborda.
Terminá con `flutter analyze` limpio y tus pruebas en verde. Nunca quites una comprobación de plata para que pase. Respuesta final: máximo 15 líneas (qué hiciste, pruebas que cambiaste y por qué, qué quedó).

**De paso:** `test/ui/pantallas_test.dart` falla porque «Cobrar» ahora abre la factura (`Key` de «Está bien, cobrar» en `cuenta_venta.dart`) y el aviso dice «Cobraste Bs 10,50»: agregá ese paso.
