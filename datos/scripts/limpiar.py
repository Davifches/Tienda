#!/usr/bin/env python3
"""Convierte la copia sin nombre ni teléfono en los CSV que carga la app.

Entrada (la prepara Operaciones; git la ignora):
  datos/limpios/entrada/auditoria.csv
  datos/limpios/entrada/facturas.csv

Salida, en datos/limpios/ (UTF-8, coma, encabezado), siempre desde cero:
  productos.csv, precios_iniciales.csv, facturas_sin_pareja.csv, revision_manual.csv

No importa compras viejas (D-34) y no escribe stock. Imprime solo conteos.
"""

from __future__ import annotations

import csv
import re
import sys
import unicodedata
from collections import Counter
from decimal import Decimal
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
ENTRADA = ROOT / "datos" / "limpios" / "entrada"
SALIDA = ROOT / "datos" / "limpios"

ARCHIVO_AUDITORIA = "auditoria.csv"
ARCHIVO_FACTURAS = "facturas.csv"
FUENTE = ARCHIVO_AUDITORIA

ESTANTES = (
    "Bebidas",
    "Salsas y condimentos",
    "Abarrotes",
    "Golosinas",
    "Limpieza",
    "Higiene",
    "Otros",
    "Helados",
    "Licores y cigarros",
    "Lácteos y carnes",
)

# Categoría del archivo → estante, la misma agrupación del plan de la beta 2.
CATEGORIA_A_ESTANTE = {
    "Gaseosas y bebidas": "Bebidas",
    "Aguas e hidratantes": "Bebidas",
    "Jugos y refrescos": "Bebidas",
    "Condimentos y especias": "Salsas y condimentos",
    "Salsas y conservas": "Salsas y condimentos",
    "Abarrotes": "Abarrotes",
    "Golosinas y snacks": "Golosinas",
    "Limpieza y hogar": "Limpieza",
    "Higiene personal": "Higiene",
    "Descartables": "Otros",
    "Papelería y varios": "Otros",
    "Mascotas": "Otros",
    "Helados y paletas": "Helados",
    "Vinos y licores": "Licores y cigarros",
    "Cervezas": "Licores y cigarros",
    "Cigarrillos": "Licores y cigarros",
    "Lácteos y derivados": "Lácteos y carnes",
    "Embutidos y carnes": "Lácteos y carnes",
}

COLUMNAS_AUDITORIA = (
    "ID",
    "Producto",
    "Marca",
    "Presentación",
    "Categoría",
    "Estado propuesto",
    "Costo unitario estimado (Bs)",
    "Precio propuesto provisional (Bs)",
    "Confianza del precio",
)
COLUMNAS_FACTURAS = ("id", "nombre", "marca", "presentacion")

PRODUCTOS_ESPERADOS = 340
CODIGO = re.compile(r"^[TN]-\d+$")
_MEDIDA = re.compile(r"(\d+(?:[.,]\d+)?)\s*(ml|cc|lts|lt|l|kg|grs|gr|g)\b")
_TOKENS = re.compile(r"[a-z0-9]+")
STOP = frozenset(
    "de del la el los las y e en con por para un una al a lo su sus se que".split()
)
VACIO = frozenset({"", "-", "—", "–", "s/f", "n/a", "na"})
CONFIANZA = {"alta": "alta", "media": "media", "baja": "baja"}


def norm(texto: str) -> str:
    base = unicodedata.normalize("NFD", (texto or "").casefold())
    sin_tilde = "".join(c for c in base if unicodedata.category(c) != "Mn")
    return sin_tilde.replace("—", " ").replace("–", " ")


def clave_nombre(texto: str) -> str:
    return re.sub(r"\s+", " ", norm(texto)).strip()


def tokens_nombre(texto: str) -> set[str]:
    return {
        t
        for t in _TOKENS.findall(norm(texto))
        if t not in STOP and len(t) > 1 and not t.isdigit()
    }


def espacio(texto: str) -> str:
    return re.sub(r"\s+", " ", (texto or "").strip())


def marca_corta(marca: str) -> str:
    m = espacio(marca)
    if clave_nombre(m) in {"por confirmar", "a confirmar", "sin marca", "s/m", "probable"}:
        return ""
    m = re.sub(r"\s*\(por confirmar\)", "", m, flags=re.IGNORECASE)
    m = re.sub(r"\s*\(probable\)", "", m, flags=re.IGNORECASE).strip(" -")
    if "(" in m:
        corta = m.split("(", 1)[0].strip()
        if corta:
            m = corta
    if clave_nombre(m) in {"", "por confirmar", "probable"}:
        return ""
    return m


def tamano_de(presentacion: str) -> str:
    p = espacio(presentacion).strip("()")
    p = espacio(p)
    if not p:
        return ""
    if "confirmar" in clave_nombre(p) and not re.search(r"\d", p):
        return ""
    return p


def piezas(texto: str) -> set[str]:
    """Tokens del nombre visible. Conserva el número (250 ml no es lo mismo que 500 ml)."""
    return {
        t
        for t in _TOKENS.findall(norm(texto))
        if t not in STOP and (t.isdigit() or len(t) > 1)
    }


def contiene_tokens(nombre: str, extra: str) -> bool:
    extra_piezas = piezas(extra)
    return bool(extra_piezas) and extra_piezas <= piezas(nombre)


def unidad_de(presentacion: str) -> str:
    p = clave_nombre(presentacion)
    if re.search(r"\blibras?\b", p):
        return "libra"
    if re.search(r"\b(paquete|paquetes|pack|packs|caja|cajas|bolsa|bolsas|sachet|sachets)\b", p):
        return "paquete"
    if re.search(r"\bkg\b", p):
        return "kg"
    return "unidad"


def estado_de(texto: str) -> str:
    t = clave_nombre(texto)
    if t.startswith("activo") or t.startswith("nuevo"):
        return "activo"
    if t.startswith("inactivo"):
        return "inactivo"
    if t.startswith("descontinuado"):
        return "descontinuado"
    return "pendiente_verificar"


def medida(texto: str) -> tuple[str, Decimal] | None:
    m = _MEDIDA.search(clave_nombre(texto))
    if not m:
        return None
    num = Decimal(m.group(1).replace(",", "."))
    unidad = m.group(2)
    if unidad in {"l", "lt", "lts"}:
        return ("ml", num * 1000)
    if unidad == "cc":
        return ("ml", num)
    if unidad == "kg":
        return ("g", num * 1000)
    if unidad in {"gr", "grs"}:
        return ("g", num)
    return (unidad, num)


def a_centavos(texto: str) -> tuple[int | None, str]:
    """Devuelve (centavos, motivo). motivo 'vacio' no es un error: no se escribe fila."""
    s = espacio(texto).replace(" ", "")
    if clave_nombre(s) in VACIO:
        return None, "vacio"
    if s.count(",") == 1 and "." not in s:
        s = s.replace(",", ".")
    if not re.fullmatch(r"\d+(\.\d+)?", s):
        return None, "no_numerico"
    centavos = Decimal(s) * 100
    if centavos != centavos.to_integral_value():
        return None, "mas_de_2_decimales"
    n = int(centavos)
    if n <= 0:
        return None, "no_positivo"
    return n, ""


def leer_csv(path: Path) -> list[tuple[int, dict[str, str]]]:
    with path.open(encoding="utf-8-sig", newline="") as f:
        filas = list(csv.reader(f))
    if not filas:
        raise SystemExit(f"falta el encabezado: {path.name}")
    cab = [c.strip() for c in filas[0]]
    salida: list[tuple[int, dict[str, str]]] = []
    for n, campos in enumerate(filas[1:], start=2):
        if len(campos) == 1 and not campos[0].strip():
            continue
        if len(campos) != len(cab):
            raise SystemExit(
                f"{path.name}:{n}: tiene {len(campos)} columnas y el encabezado {len(cab)}"
            )
        salida.append((n, {cab[i]: campos[i].strip() for i in range(len(cab))}))
    return salida


def exigir(path: Path, filas: list[tuple[int, dict[str, str]]], columnas: tuple[str, ...]) -> None:
    if not path.is_file():
        raise SystemExit(f"falta {path}. Operaciones lo prepara en datos/limpios/entrada/.")
    if not filas:
        raise SystemExit(f"{path.name} no trae filas de datos")
    presentes = filas[0][1].keys()
    faltan = [c for c in columnas if c not in presentes]
    if faltan:
        raise SystemExit(f"{path.name}: faltan columnas: {', '.join(faltan)}")


def componer(base: str, marca: str, tamano: str, codigo: str, con_marca: bool, con_codigo: bool) -> str:
    partes = [base]
    if con_marca and marca and not contiene_tokens(base, marca):
        partes.append(marca)
    if tamano and not contiene_tokens(" ".join(partes), tamano):
        partes.append(tamano)
    if con_codigo:
        partes.append(codigo)
    return " ".join(partes)


def asignar_nombres(filas: list[dict[str, str]]) -> list[str]:
    """Producto + tamaño, y la marca solo si el nombre quedaría repetido."""
    nombres = [
        componer(f["base"], f["marca"], f["tamano"], f["codigo"], False, False) for f in filas
    ]

    def grupos(actuales: list[str]) -> dict[str, list[int]]:
        g: dict[str, list[int]] = {}
        for i, nombre in enumerate(actuales):
            g.setdefault(clave_nombre(nombre), []).append(i)
        return g

    for indices in grupos(nombres).values():
        if len(indices) < 2:
            continue
        for i in indices:
            f = filas[i]
            nombres[i] = componer(f["base"], f["marca"], f["tamano"], f["codigo"], True, False)

    repetidos: list[int] = []
    for indices in grupos(nombres).values():
        if len(indices) > 1:
            repetidos.extend(indices)
    for i in repetidos:
        f = filas[i]
        nombres[i] = componer(f["base"], f["marca"], f["tamano"], f["codigo"], True, True)
        f["revision"].append("nombre repetido: no alcanzan marca ni tamaño")
    return nombres


def es_pareja(factura: dict[str, str], producto: dict[str, str]) -> bool:
    """Pareja solo si el nombre más corto cabe en el otro y el tamaño, si ambos lo traen, coincide.

    Un extra en el nombre largo tiene que ser la marca de ese lado. Si un P cae en
    varios T, no es pareja: queda para revisión.
    """
    nf = tokens_nombre(factura["nombre"])
    na = tokens_nombre(producto["base"])
    if not nf or not na:
        return False
    if len(nf) <= len(na):
        if not nf <= na:
            return False
        extras = na - nf
        marca_larga = tokens_nombre(producto["marca_completa"])
    else:
        if not na <= nf:
            return False
        extras = nf - na
        marca_larga = tokens_nombre(factura["marca"])
    if not extras <= marca_larga:
        return False
    mf = medida(factura["presentacion"])
    ma = medida(producto["presentacion"])
    if mf and ma and mf != ma:
        return False
    return True


def escribir(path: Path, cabecera: list[str], filas: list[list[str]]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w", encoding="utf-8", newline="") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow(cabecera)
        w.writerows(filas)


def precio_de(fila: int, codigo: str, tipo: str, texto: str, confianza: str, revision: list[tuple[str, int, str]]) -> list[str] | None:
    centavos, motivo = a_centavos(texto)
    if motivo == "vacio":
        return None
    etiqueta = "precio de venta" if tipo == "venta" else "costo unitario"
    if motivo == "mas_de_2_decimales":
        revision.append((ARCHIVO_AUDITORIA, fila, f"{etiqueta} con más de 2 decimales"))
        return None
    if motivo == "no_numerico":
        revision.append((ARCHIVO_AUDITORIA, fila, f"{etiqueta} no numérico"))
        return None
    if motivo == "no_positivo":
        revision.append((ARCHIVO_AUDITORIA, fila, f"{etiqueta} en cero o negativo"))
        return None
    conf = ""
    if tipo == "venta":
        cruda = clave_nombre(confianza)
        if cruda in VACIO:
            conf = ""
        elif cruda in CONFIANZA:
            conf = CONFIANZA[cruda]
        else:
            revision.append((ARCHIVO_AUDITORIA, fila, "confianza no reconocida"))
    return [codigo, tipo, str(centavos), conf, FUENTE]


def main() -> int:
    aud_path = ENTRADA / ARCHIVO_AUDITORIA
    fac_path = ENTRADA / ARCHIVO_FACTURAS
    if not aud_path.is_file() or not fac_path.is_file():
        faltan = [p.name for p in (aud_path, fac_path) if not p.is_file()]
        print(
            "faltan "
            + " y ".join(faltan)
            + " en datos/limpios/entrada/. Operaciones prepara esa copia, sin nombre ni teléfono.",
            file=sys.stderr,
        )
        return 2

    auditoria = leer_csv(aud_path)
    facturas = leer_csv(fac_path)
    exigir(aud_path, auditoria, COLUMNAS_AUDITORIA)
    exigir(fac_path, facturas, COLUMNAS_FACTURAS)

    revision: list[tuple[str, int, str]] = []
    productos_src: list[dict[str, str]] = []
    for fila, r in auditoria:
        codigo = r["ID"]
        item = {
            "fila": str(fila),
            "codigo": codigo,
            "base": espacio(r["Producto"]).strip('"').strip(),
            "marca_completa": espacio(r["Marca"]),
            "marca": marca_corta(r["Marca"]),
            "presentacion": espacio(r["Presentación"]),
            "tamano": tamano_de(r["Presentación"]),
            "unidad": unidad_de(r["Presentación"]),
            "estado": estado_de(r["Estado propuesto"]),
            "estante": CATEGORIA_A_ESTANTE.get(r["Categoría"], ""),
            "venta": r["Precio propuesto provisional (Bs)"],
            "compra": r["Costo unitario estimado (Bs)"],
            "confianza": r["Confianza del precio"],
            "revision": [],
        }
        if not item["base"]:
            item["revision"].append("nombre vacío")
            item["base"] = codigo
        if not CODIGO.fullmatch(codigo):
            item["revision"].append("código de origen no reconocido")
        elif codigo.startswith("N-"):
            item["revision"].append("código N- conservado; el importador solo acepta P- y T-")
        if not item["estante"]:
            item["revision"].append("categoría sin estante")
        productos_src.append(item)

    nombres = asignar_nombres(productos_src)

    productos_csv: list[list[str]] = []
    precios_csv: list[list[str]] = []
    venta_vacia = 0
    compra_vacia = 0
    for item, nombre in zip(productos_src, nombres):
        fila = int(item["fila"])
        for motivo in item["revision"]:
            revision.append((ARCHIVO_AUDITORIA, fila, motivo))
        productos_csv.append(
            [item["codigo"], nombre, item["unidad"], item["estado"], item["estante"]]
        )
        venta = precio_de(fila, item["codigo"], "venta", item["venta"], item["confianza"], revision)
        if venta is None and a_centavos(item["venta"])[1] == "vacio":
            venta_vacia += 1
        elif venta is not None:
            precios_csv.append(venta)
        compra = precio_de(fila, item["codigo"], "compra", item["compra"], "", revision)
        if compra is None and a_centavos(item["compra"])[1] == "vacio":
            compra_vacia += 1
        elif compra is not None:
            precios_csv.append(compra)

    codigos = {p[0] for p in productos_csv}
    sin_pareja: list[list[str]] = []
    for fila, r in facturas:
        factura = {
            "nombre": r["nombre"],
            "marca": r["marca"],
            "presentacion": r["presentacion"],
        }
        parejas = [p for p in productos_src if p["codigo"] in codigos and es_pareja(factura, p)]
        if len(parejas) == 1:
            continue
        if len(parejas) == 0:
            sin_pareja.append([ARCHIVO_FACTURAS, str(fila), "sin pareja"])
        else:
            sin_pareja.append([ARCHIVO_FACTURAS, str(fila), "varias parejas posibles"])
            revision.append((ARCHIVO_FACTURAS, fila, "varias parejas posibles"))

    revision.sort(key=lambda x: (x[0], x[1], x[2]))
    revision_csv = [[a, str(n), m] for a, n, m in revision]

    escribir(
        SALIDA / "productos.csv",
        ["codigo_origen", "nombre", "unidad", "estado", "estante"],
        productos_csv,
    )
    escribir(
        SALIDA / "precios_iniciales.csv",
        ["codigo_origen", "tipo", "centavos", "confianza", "fuente"],
        precios_csv,
    )
    escribir(
        SALIDA / "facturas_sin_pareja.csv",
        ["archivo", "fila", "motivo"],
        sin_pareja,
    )
    escribir(
        SALIDA / "revision_manual.csv",
        ["archivo", "fila", "motivo"],
        revision_csv,
    )

    estados = Counter(p[3] for p in productos_csv)
    estantes = Counter(p[4] for p in productos_csv)
    tipos = Counter(p[1] for p in precios_csv)
    motivos = Counter(m for _, _, m in revision)
    print(f"productos: {len(productos_csv)}")
    print(
        "estados: "
        + " ".join(f"{k}={estados[k]}" for k in ("activo", "inactivo", "descontinuado", "pendiente_verificar"))
    )
    print("estantes: " + " ".join(f"{nombre}={estantes[nombre]}" for nombre in ESTANTES))
    print(f"precios: {len(precios_csv)}")
    print(f"precios_venta: {tipos['venta']}")
    print(f"precios_compra: {tipos['compra']}")
    print(f"venta_sin_fila: {venta_vacia}")
    print(f"compra_sin_fila: {compra_vacia}")
    print(f"facturas: {len(facturas)}")
    print(f"facturas_sin_pareja: {len(sin_pareja)}")
    print(f"facturas_varias_parejas: {sum(1 for f in sin_pareja if f[2] == 'varias parejas posibles')}")
    print(f"revision: {len(revision_csv)}")
    for motivo, n in sorted(motivos.items()):
        print(f"revision_{motivo}: {n}")
    return 0


if __name__ == "__main__":
    try:
        sys.stdout.reconfigure(encoding="utf-8")
    except (AttributeError, OSError):
        pass
    raise SystemExit(main())
