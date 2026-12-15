#!/usr/bin/env bash
# PreToolUse: bloquea editar test/dinero/ y drift_schemas/ (regla D-05, D-10).
# Para editarlos a propósito, el dueño lo aprueba y se corre con TIENDA_PERMITIR=1.
in="$(cat)"
path="$(printf '%s' "$in" | python3 -c 'import sys,json
try:
  d=json.load(sys.stdin); t=d.get("tool_input",{}); print(t.get("file_path") or t.get("path") or "")
except Exception: print("")')"
case "$path" in
  *test/dinero/*|*drift_schemas/*)
    if [ "${TIENDA_PERMITIR:-0}" != "1" ]; then
      echo "Bloqueado: $path está protegido (tests de dinero / esquemas). Los tests no se editan para que pasen: arreglá la implementación, o pedí aprobación al dueño." >&2
      exit 2
    fi;;
esac
exit 0
