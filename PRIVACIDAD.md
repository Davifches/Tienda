# Privacidad del repo (público)

> **Resuelto el 15-dic (D-31):** los datos reales van al repo privado `Tiendiita` y este sigue público a propósito. No hace falta volver a avisarle al dueño. Las reglas de abajo valen para `Tienda`; «Cómo cerrar el tema» quedó superado.

## Qué riesgo hay (sin dramatizar)
1. **Lo borrado sigue en el historial de git.** Si un día se sube por error un cuaderno, una foto o una lista de clientes, borrarlo después no lo quita: cualquiera puede verlo en commits viejos. Para sacarlo hay que reescribir el historial o borrar el repo.
2. **Los datos reales son de otras personas.** Una lista de fiado = nombres de vecinos y cuánto deben. Es información de terceros que no dieron permiso. Y precios de proveedores le sirven a la competencia.
3. **Se puede unir la información.** Hoy se ve el nombre de pila del dueño, su ciudad, el barrio de la tienda y el modelo del teléfono. Cada dato es inocente; juntos señalan a una familia y una tienda concretas.
4. **Claves.** Si una clave de Firebase o de GitHub se sube, queda pública. En Firebase la seguridad la dan las *reglas*, no esconder la clave: igual no se sube.

## Reglas
- Prohibido en el repo: datos de clientes, teléfonos, fotos de cuadernos, precios reales de proveedores, claves, `google-services.json` con datos reales.
- `datos/originales/` está en `.gitignore`; `datos/limpios/` también (desde D-31): los dos van a `Tiendiita`.
- Las cuentas reales viven solo en el teléfono y en Firebase (con reglas), nunca en git.
- Antes de cada push: `cerrar-sesion` revisa esto.

## Cómo cerrar el tema
1. Mientras se construye: público, con estas reglas (nada sensible adentro).
2. Al terminar la app: **pasar a privado** (GitHub → Settings → Change visibility). Probar que Grok sigue llegando desde la laptop; si no, agregar su acceso en Settings → Collaborators. Sin comprobar cuál de las dos funciona con su cuenta.
3. Opcional: quitar del historial el nombre de pila (`PLAN.md` de commits viejos). No vale la pena si pasa a privado.
