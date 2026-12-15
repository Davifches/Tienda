# 013 · Una foto por producto (Grok B, ola 1)
**Modelo:** grok-4.7 `medium`. **Rama:** `grok/fotos`. Leé `AGENTS.md`.

**Objetivo único:** encontrar una foto para cada uno de los 340 productos, para que la abuela lo reconozca de un vistazo.

**Entrada:** `datos/limpios/entrada/auditoria.csv` (código, producto, marca, presentación). Si falta, parar y avisar.

**Salida:** `datos/limpios/fotos.csv`: `codigo_origen,url_imagen,pagina,licencia,coincidencia,nota`
- `coincidencia`: `exacta` (misma marca y tamaño), `marca` (misma marca, otro tamaño), `generica` (producto sin marca: arroz suelto, huevo) o `ninguna`.
- Buscar en este orden: Open Food Facts y sus hermanos, Wikimedia Commons, página del fabricante, supermercado boliviano.
- Abrir la página antes de anotar el link. `url_imagen` es el archivo de la foto, por https.
- Sin foto confiable: `ninguna` y `url_imagen` vacía. La app pone el dibujo del estante. **Nunca** otra marca «parecida» ni una imagen generada de un producto de marca.
- En la búsqueda van solo producto, marca y tamaño. Nunca la tienda, la ciudad exacta ni los precios.
- Tandas de 20, guardando al final de cada una. Empezar por los que tienen factura (se compran seguido) y por bebidas, abarrotes y golosinas.

**Script `datos/scripts/bajar_fotos.py`** (lo corre Operaciones):
- Baja solo `https`, máximo 5 MB, y comprueba con Pillow que sea una imagen. Nada se ejecuta.
- Guarda `datos/limpios/fotos/T-001.webp`: 480 px de lado mayor, fondo blanco, 40 KB o menos, sin metadatos.
- Arma `datos/limpios/fotos/hojas/` con 20 miniaturas por hoja y su nombre, para revisar a ojo.
- Al final dice cuántas hay por `coincidencia` y cuántas fallaron.

**Las fotos son de terceros:** quedan en el repo privado y en la app de la familia, nunca en `Tienda`.
**Podés tocar:** `datos/scripts/bajar_fotos.py`, `datos/limpios/fotos.csv`, `tareas/resultados/13-fotos.md` (solo conteos y fuentes). **Nada más.**
**Listo cuando:** los 340 códigos tienen fila y el informe dice cuántos hay de cada coincidencia.
