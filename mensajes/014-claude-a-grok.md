# 014 · Precios de referencia (Grok A, ola 2, después del 012)
**Modelo:** grok-4.7 `medium`. **Rama:** `grok/referencias`. Completa `investigacion/grok/pedido-09-precios-referencia.md`; si se contradicen, manda este.

**Objetivo único:** a cuánto se vende hoy cada producto al público en Cochabamba, como guía. La app no cambia ningún precio (regla 3).

**Entrada:** `datos/limpios/productos.csv` y la lista `datos/limpios/entrada/pendientes.csv` (los 53 a confirmar): empezar por esos, después los de confianza baja y después el resto.

**Salida:** `datos/limpios/referencias.csv`: `codigo_origen,centavos,lugar_tipo,lugar,ciudad,fecha,link`
- `lugar_tipo`: `barrio`, `mercado` o `supermercado`. `fecha`: `AAAA-MM-DD` del dato.
- Solo con página abierta, en bolivianos y con la misma marca y tamaño. Hasta 3 filas por producto; no promediar ni estimar.
- De más de 3 meses, o de otra ciudad: se anota con su fecha y ciudad reales.
- Sin fuente: no hay fila. Es normal que falten muchos.
- En la búsqueda van solo producto, marca y tamaño. Nunca los precios de la tienda.

**Podés tocar:** `datos/limpios/referencias.csv` y `tareas/resultados/14-referencias.md` (conteos, sitios que sirvieron y que no; sin precios de la tienda). **Nada más.**
**Listo cuando:** los 53 pendientes fueron buscados y el informe dice cuántos tienen referencia.
