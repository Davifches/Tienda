# 015 · Pantallas de venta (Grok C, ola 2)
**Modelo:** grok-4.7 `medium`; Composer 2.5 para retoques. **Rama:** `grok/pantallas-venta`, recién cuando Operaciones haya unido la base v3 y las piezas comunes.

**Objetivo único:** Inicio, Vender, Estantes, Monto suelto y Gasté, iguales a `diseno/beta-2.html`.
Leé `AGENTS.md`, `boveda-tienda/Plan de la beta 2.md` (Pantallas y Estilo), `lib/ui/piezas/` y `lib/datos/libro.dart` (solo para usarlo).

- **Vender:** abre en «De siempre». Si no hay favoritos ni ventas, muestra los estantes. La búsqueda no distingue tildes. Venta común en 3 toques o menos. Cambiar de estante no vacía la venta.
- **Precio:** usar la pieza del cartelito. Sin precio: «Poner precio», que abre el teclado grande.
- **Monto suelto:** se suma a la venta y sirve para Cobrar, Fiado y Para la casa.
- **Gasté:** teclado grande y motivo con botones (Luz, Agua, Transporte, Bolsas, Otro).
- **340 productos:** las listas se arman de a poco (`builder`) y las fotos se leen achicadas.

**Podés tocar:** `lib/ui/inicio.dart`, `lib/ui/vender.dart`, `lib/ui/estantes.dart`, `lib/ui/monto.dart`, `lib/ui/gasto.dart`, `test/ui/venta_*.dart`. **Nada más** (`lib/datos/`, `lib/ui/piezas/`, `pubspec.*` y `test/dinero/` son de Claude). Si falta algo ahí, anotalo en `tareas/resultados/15-pantallas-venta.md` y seguí.
**Listo cuando:** hay tests de: venta en 3 toques, quitar con −, buscar sin tilde, monto suelto a fiado, 340 productos sin error, y letra del sistema al 130 % sin cortes en 360×800.
