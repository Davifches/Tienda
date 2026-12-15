# Pedido 09 — Precio de venta de referencia por producto

**Falta la lista limpia de productos** (los originales ya están en `datos/originales/`, solo en la laptop; primero va la limpieza, `mensajes/009`). Modelo: grok-4.7 `medium`.

**Objetivo único:** a cuánto se vende hoy cada producto al público en Cochabamba, para que la abuela tenga una guía. No es para cambiarle los precios (regla 3).

Trabajar en tandas de 10 productos, empezando por los que más se compran. Por producto: nombre y presentación exactos, precio en Bs, tipo de lugar (tienda de barrio, mercado, supermercado), ciudad, fecha del dato y un link abierto.
- Si es de otra ciudad o de más de 3 meses, decirlo. Si no coincide la presentación, no sirve.
- Sin fuente: «no pude confirmar». No estimar ni promediar.
- El precio de supermercado no es el de una tienda de barrio: no mezclarlos.
- No escribir los precios ni proveedores de la tienda en el repo (es público).

Salida: `tareas/resultados/inv-09-precios-referencia.md`.
