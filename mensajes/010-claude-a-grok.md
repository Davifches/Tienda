# 010 · Claude → Grok: borradores de las pantallas «Vender» y «Caja de hoy»

**Modelo:** Composer 2.5 (trabajo mecánico de pantallas). Si te trabás con algo de diseño, Grok 4.7 `medium`. Nada de modelos de terceros.
**Mejor después de** `inv-02` (mensaje 008): usá lo que encontraste sobre letra, botones y entrada rápida.

## Objetivo único
Dos pantallas en Flutter, en español, con **datos de ejemplo** (sin base de datos), para que Claude las conecte en la etapa 3.

## Qué tiene que tener
1. `lib/ui/borradores/vender.dart`: grilla de productos con **foto grande** (usá un ícono o un color si no hay foto), nombre y precio; tocar = sumar 1; abajo, total y un botón grande «Cobrar»; botones «Fiado» y «Para mí» (consumo propio). **Una venta en ≤3 toques.** Favoritos arriba. Botón «Repetir última venta».
2. `lib/ui/borradores/caja_hoy.dart`: «Vendí hoy», «Me pagaron (fiado)», «Gasté», «Me queda en caja», y la lista de lo anotado hoy con un botón «Anular» que pide el motivo.
3. Letra base 18–20, botones de al menos 56 px de alto, buen contraste. Nada de menús escondidos.
4. Dinero: **solo `int` en centavos**; para mostrar, usá `textoDesdeCentavos` importando `package:tienda/dinero/dinero.dart`. Nunca `double`.
5. **No importes `lib/datos/`**: usá una lista de ejemplo dentro del borrador (productos inventados genéricos: «Gaseosa 500 ml», «Pan», nada real).

## Podés tocar
`lib/ui/borradores/` (crear), tu sección de `STATE.md`.
## NO toques
`lib/datos/`, `lib/dinero/`, `test/`, `drift_schemas/`, `pubspec.*` (si necesitás un paquete, pedilo en el informe).

## Listo cuando
Los dos archivos existen; si tenés Flutter en la laptop, `flutter analyze` sin errores y una captura de cada pantalla en `tareas/resultados/borradores/`; si no tenés Flutter, decilo y Claude lo compila. Un párrafo en `tareas/resultados/10-borradores.md` con qué decidiste y por qué (citando `inv-02` si aplica). Commit + push a `grok/ui-datos`.

## PARA EL DUEÑO
«Leé mensajes/010-claude-a-grok.md y hacelo con Composer 2.5, después del 008.»
## ESTADO
hecho: esquema y dinero · falta: borradores · bloquea: etapa 3
