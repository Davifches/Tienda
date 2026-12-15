# 016 · Producto, Repasar precios y Llegó mercadería (Grok D, ola 2)
**Modelo:** grok-4.7 `medium`; Composer 2.5 para retoques. **Rama:** `grok/pantallas-producto`, recién cuando Operaciones haya unido la base v3 y las piezas comunes.

**Objetivo único:** esas tres pantallas, como en `diseno/beta-2.html`.
Leé `AGENTS.md`, `boveda-tienda/Plan de la beta 2.md` (Pantallas y Estilo), `lib/ui/piezas/` y `lib/datos/libro.dart` (solo para usarlo).

- **Producto:** foto (cámara o galería), nombre editable, estante, favorito. − 0,50 y + 0,50 cambian el número en pantalla; se guarda una sola vez al tocar «Guardar Bs X». Nunca una fila por toque, nunca por debajo de 0,50.
- **Guía:** «Te costó» y «En supermercado / mercado / barrio», con su mes. Sin dato, no se muestra la línea. Nunca una sugerencia de precio.
- **Repasar precios:** «Sí, está bien» guarda el mismo precio a nombre de la abuela. «Ya no lo vendo» → Inactivo, con «Deshacer». «Después» no guarda nada y lo manda al final. Se puede salir y seguir otro día.
- **Contar y Llegaron más:** pide cuántos y «¿Cuánto pagaste?» con opción «No sé».
  - Con monto: anota una compra. Sale de la caja, y el aviso lo dice.
  - «No sé» y ya contado: anota un conteo nuevo = lo que había + lo que llegó.
  - «No sé» y sin contar: pregunta cuántos hay en total. Nunca se asume 0.
- **Llegó mercadería (desde Inicio):** buscar producto y seguir igual, o anotar solo el total pagado.

**Podés tocar:** `lib/ui/productos.dart`, `lib/ui/producto.dart`, `lib/ui/repaso.dart`, `lib/ui/mercaderia.dart`, `test/ui/producto_*.dart`, `test/ui/repaso_*.dart`. **Nada más** (`lib/datos/`, `lib/ui/piezas/`, `pubspec.*` y `test/dinero/` son de Claude). Si falta algo ahí, anotalo en `tareas/resultados/16-pantallas-producto.md` y seguí.
**Listo cuando:** hay tests de cada caso de arriba y de letra del sistema al 130 % sin cortes en 360×800.
