#!/usr/bin/env python3
"""Falla si los CSV de datos/limpios/ no cumplen las reglas del catálogo.

Sale 0 cuando hay 340 productos, sin códigos ni nombres repetidos, con estante
de la lista de la beta 2, y cada precio es un entero > 0 de un producto que existe.
Imprime solo conteos: ni nombres ni montos.
"""

from __future__ import annotations

import csv
import sys
from pathlib import Path

from limpiar import ESTANTES, clave_nombre

ROOT = Path(__file__).resolve().parents[2]
SALIDA = ROOT / "datos" / "limpios"
ENTEROS = __import__("re").compile(r"^[1-9]\d*$")
ESTADOS = frozenset({"activo", "inactivo", "descontinuado", "pendiente_verificar"})
ESTANTES_OK = frozenset(ESTANTES)


def leer(path: Path) -> tuple[list[str], list[tuple[int, list[str]]]]:
    if not path.is_file():
        print(f"falta {path.name}", file=sys.stderr)
        raise SystemExit(2)
    with path.open(encoding="utf-8-sig", newline="") as f:
        filas = list(csv.reader(f))
    if not filas:
        print(f"{path.name} está vacío", file=sys.stderr)
        raise SystemExit(2)
    cab = [c.strip() for c in filas[0]]
    datos = []
    for n, campos in enumerate(filas[1:], start=2):
        if len(campos) == 1 and not campos[0].strip():
            continue
        datos.append((n, campos))
    return cab, datos


def main() -> int:
    cab_p, productos = leer(SALIDA / "productos.csv")
    cab_r, precios = leer(SALIDA / "precios_iniciales.csv")
    if cab_p != ["codigo_origen", "nombre", "unidad", "estado", "estante"]:
        print("productos.csv: encabezado distinto", file=sys.stderr)
        return 2
    if cab_r != ["codigo_origen", "tipo", "centavos", "confianza", "fuente"]:
        print("precios_iniciales.csv: encabezado distinto", file=sys.stderr)
        return 2

    codigos: list[str] = []
    nombres: list[str] = []
    estantes_mal = 0
    estados_mal = 0
    filas_cortas = 0
    for _, campos in productos:
        if len(campos) != 5:
            filas_cortas += 1
            continue
        codigos.append(campos[0].strip())
        nombres.append(clave_nombre(campos[1]))
        if campos[3].strip() not in ESTADOS:
            estados_mal += 1
        if campos[4].strip() not in ESTANTES_OK:
            estantes_mal += 1

    vistos_c: set[str] = set()
    codigos_repetidos = 0
    for c in codigos:
        if c in vistos_c:
            codigos_repetidos += 1
        vistos_c.add(c)
    vistos_n: set[str] = set()
    nombres_repetidos = 0
    for n in nombres:
        if n in vistos_n:
            nombres_repetidos += 1
        vistos_n.add(n)

    centavos_mal = 0
    sin_producto = 0
    for _, campos in precios:
        if len(campos) != 5:
            centavos_mal += 1
            continue
        codigo = campos[0].strip()
        centavos = campos[2].strip()
        if codigo not in vistos_c:
            sin_producto += 1
        if not ENTEROS.fullmatch(centavos):
            centavos_mal += 1

    fallos = {
        "productos_distintos_de_340": 0 if len(codigos) == 340 else len(codigos),
        "codigos_repetidos": codigos_repetidos,
        "nombres_repetidos": nombres_repetidos,
        "estantes_fuera_de_lista": estantes_mal,
        "estados_invalidos": estados_mal,
        "filas_de_producto_incompletas": filas_cortas,
        "centavos_no_enteros_o_no_positivos": centavos_mal,
        "precios_sin_producto": sin_producto,
    }
    malo = any(fallos.values())
    print("resultado: FALLA" if malo else "resultado: OK")
    print(f"productos: {len(codigos)}")
    print(f"precios: {len(precios)}")
    for clave, n in fallos.items():
        print(f"{clave}: {n}")
    return 1 if malo else 0


if __name__ == "__main__":
    try:
        sys.stdout.reconfigure(encoding="utf-8")
    except (AttributeError, OSError):
        pass
    raise SystemExit(main())
