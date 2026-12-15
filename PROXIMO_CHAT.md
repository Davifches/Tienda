# Mensaje para abrir el próximo chat con Claude (copiar y pegar todo el bloque)

Abrir Claude Code en la laptop, carpeta `Documents\Tienda`, modelo Opus 5.5.

```
Sos Opus 5.5, director técnico del proyecto Tienda (app Android Flutter + Drift para las cuentas de la tienda de mi abuela en Cochabamba). Respondeme en español, corto y simple: dicto por voz y no soy programador.

1. Leé AGENTS.md, la sección Claude de STATE.md y PROXIMO_CHAT.md completo. Leé PLAN_DIRECTOR.md y DECISIONES.md solo si te hacen falta. Rama: claude/laughing-heisenberg-iuzjrk. Trabajá solo en la laptop, no en la nube a la vez.
2. Estoy probando la beta en MI celular (Honor X7C, igual al de mi abuela). Abajo te paso lo que encontré: arreglá primero eso.
3. Después seguí la lista «Orden recomendado» de PROXIMO_CHAT.md, empezando por las fotos.
4. Vos supervisás y un subagente Sonnet construye. Grok investiga y revisa por CLI (comando en STATE.md). Sin gastar dinero extra, sin PRs, sin datos reales ni claves en el repo.
5. Al terminar: pruebas, APK nuevo, commit + push y STATE.md al día.

LO QUE ENCONTRÉ EN LA BETA:
- 
```

---

# Contexto para el próximo chat

## Lo que el dueño quiere
- Un regalo simple para su abuela: letra algo grande, botones grandes, **foto de cada producto**, sin internet.
- El catálogo empieza imperfecto y **ella lo va completando con el uso**: agrega productos, corrige precio y cantidad, pone fotos. Meta: con el tiempo, el catálogo perfecto.
- Un **precio de referencia** por producto (a cuánto se vende de verdad en Cochabamba) para guiarla. Es solo una guía: la app nunca cambia sus precios (regla 3).
- Se prueba **primero en el celular del dueño** (Honor X7C, mismo modelo que el de ella) y recién después en el de ella.

## Lo que falta o no está comprobado
- **Catálogo real: no está en la app ni en la laptop** (buscado por nombre el 15-dic en Descargas, Documentos, Escritorio, OneDrive e Imágenes). El dueño cree que ya lo mandó; habrá sido en otro chat. Archivos: `catalogo_maestro.csv`, `Auditoria_Precios_Tienda.xlsx`, `historial_compras.csv`, `indice_paginas.csv`, `Catalogo_Historico_Tienda.xlsx`. Van en `datos/originales/` (git la ignora; el repo es público).
- **Informe de precios reales de venta: no se hizo.** El pedido recién quedó escrito (`investigacion/grok/pedido-09-precios-referencia.md`) y necesita la lista de productos.
- **Importar catálogo:** el código existe y está probado con datos inventados, pero la app no tiene botón para usarlo.
- **Fotos:** la base guarda la ruta y «Vender» la muestra, pero no hay forma de sacar ni elegir una foto.
- Faltan también: compras a proveedores, cierre del día, ganancias, vista del familiar, envío semanal.

## Orden recomendado
1. Lo que el dueño encuentre al probar la beta.
2. **Fotos** (F17): cámara y galería, guardadas chicas. Grok recomienda `image_picker` (oficial de flutter.dev, achica la foto solo): ver `inv-08-herramientas-ui.md` en `grok/ui-datos` y abrir el link antes de instalar. Decidir si el respaldo incluye las fotos: hoy copia solo la base.
3. **Catálogo real:** pedir los archivos, limpiarlos (`mensajes/009`) y poner el botón de importar. Decidir cómo llega el CSV al teléfono sin pasar por el repo.
4. **Precio de referencia:** con la lista en mano, lanzar el pedido 09 a Grok: precio, fecha, lugar y link por producto; «no pude confirmar» si no hay fuente. Guardarlo aparte del precio de venta y mostrarlo como guía. Los precios de barrio casi no están en internet: el historial de compras y la abuela valen más.
5. **Firma definitiva (D-19)** antes de que haya datos reales en un teléfono. Explicarle al dueño y esperar su sí.
6. Compras, cierre del día y ganancias. D-23 (consumo propio a costo o a venta) se decide antes de las ganancias.

## Aviso sobre la beta
Está firmada con la **clave de prueba**. Al pasar a la clave definitiva hay que desinstalarla y **se borra todo lo anotado**. Sirve solo para probar con ventas inventadas. No instalarla en el teléfono de la abuela.

## Qué se usó y qué frenó (15-dic)
- **Sirvió:** Grok por CLI (revisó código e investigó sin el dueño de por medio), subagentes Sonnet, hook que protege `test/dinero/`, `gh`, Chrome para el login de GitHub.
- **No sirvió:** el MCP del plugin `dart-and-flutter` no conecta (`CONNECTION_CLOSED`); no hizo falta, alcanzó con `flutter test` y `flutter analyze`. XSearch de Grok no está disponible en esta cuenta.
- **Frenó:** el límite de 5 horas (de 1:00 a 13:00 sin trabajar porque nadie reanudó); dos Opus haciendo lo mismo en la nube y la laptop; el hook `rtk` cambia los comandos de Bash y el modo automático a veces pide repetirlos; `rtk find` con condiciones compuestas devolvió vacío (usar PowerShell).

## Consejos para el próximo chat
- Un solo Claude escribe en la rama. No cambiar de rama con un subagente trabajando.
- Encargos chicos a los subagentes, con commit por pantalla, y un chat nuevo por etapa.
- Antes de decir que algo «está en la app», mirar si tiene botón: lógica probada no es función usable.
- Para trabajar de noche, programar de entrada quién reanuda después del límite.
