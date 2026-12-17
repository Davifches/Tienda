# 032 · Revisión final de la 2.4, buscando errores de plata (Grok, solo informe)
**No edites código.** Sos un revisor desconfiado: otro modelo y otro Grok escribieron esto. Leé la implementación, no solo las pruebas.

Mirá lo cambiado en la 2.4: `lib/datos/libro.dart` (registrarConteoCaja, cajaDelDia, conteosCajaEntre, registrarDelCuaderno, resumenEntre), `lib/datos/estadisticas.dart` (vendidoEntre, vendidoEn, consejos), `lib/datos/excel_mes.dart`, `lib/datos/tablas.drift`, y `lib/ui/`: `vender.dart`, `cuenta_venta.dart`, `cobrar.dart`, `fiado.dart`, `anotar_fiado.dart`, `me_pago.dart`, `del_cuaderno.dart`, `caja_hoy.dart`, `contar_caja.dart`, `piezas/paso_caja.dart`, `contar.dart`, `comprar.dart`, `numeros.dart`, `todo_vendido.dart`, `inicio.dart`.

Buscá casos concretos que den un número mal o pierdan algo:
1. Doble toque, volver atrás, cerrar la app en el medio: ¿una venta, pago, conteo o deuda se anota dos veces, o se pierde?
2. Caja: abrir dos veces, cerrar sin abrir, volver a abrir, vender después de cerrar, venta por QR, anular una venta de antes de un conteo, pasar la medianoche con la caja abierta. ¿«Debería haber» y «Faltan/Sobran» siempre dan bien y suman lo que se ve?
3. «Pasar del cuaderno»: ¿de verdad no suma a hoy en NINGUNA pantalla (Inicio, Caja, Cómo va, Todo lo vendido, Historial, Excel, Qué comprar)? ¿Baja el stock? ¿Pagarla entra a la caja?
4. «Me pagó» una parte: redondeos, pagar de más, dos fiados, deshacer.
5. Los totales de «Cómo va», «Ver todo lo que vendiste» y el Excel: ¿iguales?
6. Stock desconocido: ¿alguna pantalla muestra 0?
7. La app sola: ¿cambia un precio o corrige la caja alguna vez?

Podés escribir una prueba en `test/ui/revision24_test.dart` para demostrar un error (solo `flutter test <archivo>` y `flutter analyze`, sin otros comandos).
Entrega: `tareas/resultados/32-revision-beta24.md`, máximo 60 líneas. Por hallazgo: gravedad (GRAVE plata / medio / chico), archivo:línea, pasos exactos, qué sale y qué debería salir, arreglo sugerido, y si lo comprobaste con una prueba o solo leyendo. Si no hay errores en un punto, una línea. No inventes para rellenar.

**Nota:** `contar.dart`, `comprar.dart`, `numeros.dart`, `todo_vendido.dart` e `inicio.dart` los está rehaciendo otro Grok ahora mismo: dejalos para otra pasada, pero sí revisá los números que sacan `estadisticas.dart` y el Excel.
