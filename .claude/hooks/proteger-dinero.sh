#!/usr/bin/env bash
# PreToolUse (Edit|Write|NotebookEdit): protege test/dinero/ y drift_schemas/ (D-05, D-10).
# - test/dinero/: se pueden CREAR archivos nuevos; editar o pisar uno existente está bloqueado.
# - drift_schemas/: bloqueado siempre (lo genera `drift_dev make-migrations`, no se edita a mano).
# Para editarlos a propósito, el dueño lo aprueba y se corre con TIENDA_PERMITIR=1.
# Funciona con rutas de Windows (\) y de Linux (/).
in="$(cat)"
read -r tool path <<EOF_PY
$(printf '%s' "$in" | python3 -c 'import sys,json
try:
  d=json.load(sys.stdin); t=d.get("tool_input",{})
  p=(t.get("file_path") or t.get("notebook_path") or t.get("path") or "").replace("\\","/")
  print(d.get("tool_name","?"), p)
except Exception: print("? ")')
EOF_PY
[ "${TIENDA_PERMITIR:-0}" = "1" ] && exit 0
bloquear() {
  echo "Bloqueado: $path está protegido ($1). Los tests no se editan para que pasen: arreglá la implementación, o pedí aprobación al dueño." >&2
  exit 2
}
case "$path" in
  */drift_schemas/*|drift_schemas/*) bloquear "esquemas generados";;
  */test/dinero/*|test/dinero/*)
    if [ "$tool" = "Write" ] && [ ! -e "$path" ]; then exit 0; fi
    bloquear "tests de dinero: solo se pueden crear archivos nuevos";;
esac
exit 0
