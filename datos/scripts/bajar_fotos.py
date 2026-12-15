#!/usr/bin/env python3
"""Baja las fotos de datos/limpios/fotos.csv. Lo corre Operaciones.

Solo https, como máximo 5 MB. Pillow comprueba que los bytes sean una imagen
raster; no se ejecuta nada de lo bajado. Cada foto queda en
datos/limpios/fotos/<codigo>.webp: lado mayor 480 px, fondo blanco,
40 KB o menos, sin metadatos. Las hojas de revisión (20 por hoja, con el
nombre) van a datos/limpios/fotos/hojas/.
"""

from __future__ import annotations

import csv
import io
import sys
from pathlib import Path
from urllib.error import HTTPError, URLError
from urllib.request import Request, urlopen

try:
    from PIL import Image, ImageDraw, ImageFont
except ImportError:
    sys.stderr.write("Falta Pillow. Instalarlo y volver a correr este script.\n")
    raise SystemExit(1)

RAIZ = Path(__file__).resolve().parents[2]
CSV_FOTOS = RAIZ / "datos" / "limpios" / "fotos.csv"
CSV_AUDITORIA = RAIZ / "datos" / "limpios" / "entrada" / "auditoria.csv"
DIR_FOTOS = RAIZ / "datos" / "limpios" / "fotos"
DIR_HOJAS = DIR_FOTOS / "hojas"

MAX_BYTES = 5 * 1024 * 1024
LADO = 480
MAX_WEBP = 40 * 1024
TIMEOUT = 30
COINCIDENCIAS = ("exacta", "marca", "generica", "ninguna")
FORMATOS = {"JPEG", "PNG", "WEBP", "GIF", "BMP", "TIFF", "PPM"}
USER_AGENT = "TiendaFamiliar/1.0 (script local de fotos; uso familiar privado)"

Image.MAX_IMAGE_PIXELS = 20_000_000


def _fuente(tamaño: int) -> ImageFont.ImageFont:
    for ruta in (
        r"C:\Windows\Fonts\segoeui.ttf",
        r"C:\Windows\Fonts\arial.ttf",
        "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
    ):
        if Path(ruta).is_file():
            return ImageFont.truetype(ruta, tamaño)
    return ImageFont.load_default()


def leer_fotos() -> list[dict[str, str]]:
    if not CSV_FOTOS.is_file():
        sys.stderr.write(f"No está {CSV_FOTOS}\n")
        raise SystemExit(1)
    with CSV_FOTOS.open(encoding="utf-8-sig", newline="") as archivo:
        filas = list(csv.DictReader(archivo))
    esperadas = {
        "codigo_origen",
        "url_imagen",
        "pagina",
        "licencia",
        "coincidencia",
        "nota",
    }
    if not filas:
        sys.stderr.write("fotos.csv no tiene filas.\n")
        raise SystemExit(1)
    if not esperadas.issubset(filas[0].keys()):
        sys.stderr.write("fotos.csv no tiene las columnas pedidas.\n")
        raise SystemExit(1)
    vistos: set[str] = set()
    for fila in filas:
        codigo = (fila.get("codigo_origen") or "").strip()
        if not codigo or codigo in vistos:
            sys.stderr.write(f"Código vacío o repetido: {codigo!r}\n")
            raise SystemExit(1)
        vistos.add(codigo)
        coincidencia = (fila.get("coincidencia") or "").strip()
        if coincidencia not in COINCIDENCIAS:
            sys.stderr.write(f"{codigo}: coincidencia desconocida {coincidencia!r}\n")
            raise SystemExit(1)
    return filas


def leer_nombres() -> dict[str, str]:
    nombres: dict[str, str] = {}
    if not CSV_AUDITORIA.is_file():
        return nombres
    with CSV_AUDITORIA.open(encoding="utf-8-sig", newline="") as archivo:
        for fila in csv.DictReader(archivo):
            codigo = (fila.get("ID") or "").strip()
            nombre = (fila.get("Producto") or "").strip()
            if codigo and nombre:
                nombres[codigo] = nombre
    return nombres


def _leer_https(url: str) -> bytes:
    if not url.lower().startswith("https://"):
        raise ValueError("solo se bajan enlaces https")
    pedido = Request(url, headers={"User-Agent": USER_AGENT})
    with urlopen(pedido, timeout=TIMEOUT) as respuesta:
        final = respuesta.geturl()
        if not final.lower().startswith("https://"):
            raise ValueError("la redirección salió de https")
        tipo = (respuesta.headers.get("Content-Type") or "").split(";")[0].strip().lower()
        if tipo in {"image/svg+xml", "text/html", "application/xhtml+xml", "text/xml"}:
            raise ValueError(f"tipo no admitido: {tipo}")
        declarado = respuesta.headers.get("Content-Length")
        if declarado and int(declarado) > MAX_BYTES:
            raise ValueError("pesa más de 5 MB")
        pedazos: list[bytes] = []
        total = 0
        while True:
            bloque = respuesta.read(64 * 1024)
            if not bloque:
                break
            total += len(bloque)
            if total > MAX_BYTES:
                raise ValueError("pesa más de 5 MB")
            pedazos.append(bloque)
    datos = b"".join(pedazos)
    if datos.lstrip()[:1] == b"<":
        raise ValueError("el archivo es texto o svg, no una imagen")
    return datos


def a_webp(datos: bytes) -> bytes:
    with Image.open(io.BytesIO(datos)) as imagen:
        imagen.verify()
    with Image.open(io.BytesIO(datos)) as imagen:
        if imagen.format not in FORMATOS:
            raise ValueError(f"formato no admitido: {imagen.format}")
        imagen.seek(0)
        cuadro = imagen.convert("RGBA")
    fondo = Image.new("RGB", cuadro.size, (255, 255, 255))
    fondo.paste(cuadro, mask=cuadro.getchannel("A"))
    ancho, alto = fondo.size
    if ancho < 1 or alto < 1:
        raise ValueError("imagen vacía")
    escala = LADO / max(ancho, alto)
    nuevo = (
        max(1, round(ancho * escala)),
        max(1, round(alto * escala)),
    )
    remuestreo = getattr(Image, "Resampling", Image).LANCZOS
    foto = fondo.resize(nuevo, remuestreo)
    calidad = 80
    ultimo = b""
    while True:
        buffer = io.BytesIO()
        foto.save(buffer, format="WEBP", quality=calidad, method=6)
        ultimo = buffer.getvalue()
        if len(ultimo) <= MAX_WEBP or calidad <= 25:
            break
        calidad -= 10
    while len(ultimo) > MAX_WEBP and min(foto.size) > 80:
        foto = foto.resize(
            (max(1, int(foto.width * 0.85)), max(1, int(foto.height * 0.85))),
            remuestreo,
        )
        buffer = io.BytesIO()
        foto.save(buffer, format="WEBP", quality=25, method=6)
        ultimo = buffer.getvalue()
    if len(ultimo) > MAX_WEBP:
        raise ValueError("no entra en 40 KB")
    return ultimo


def bajar_una(fila: dict[str, str], nombres: dict[str, str]) -> str | None:
    codigo = fila["codigo_origen"].strip()
    url = (fila.get("url_imagen") or "").strip()
    coincidencia = fila["coincidencia"].strip()
    destino = DIR_FOTOS / f"{codigo}.webp"
    if not url:
        if coincidencia != "ninguna":
            raise ValueError("tiene coincidencia pero no tiene url")
        if destino.is_file():
            destino.unlink()
        return None
    datos = _leer_https(url)
    destino.write_bytes(a_webp(datos))
    return str(destino)


def _lineas(dibujo: ImageDraw.ImageDraw, texto: str, fuente: ImageFont.ImageFont, ancho: int) -> list[str]:
    palabras = texto.split()
    lineas: list[str] = []
    actual = ""
    for palabra in palabras:
        prueba = palabra if not actual else f"{actual} {palabra}"
        if dibujo.textlength(prueba, font=fuente) <= ancho:
            actual = prueba
        else:
            if actual:
                lineas.append(actual)
            actual = palabra
    if actual:
        lineas.append(actual)
    return lineas[:3]


def armar_hojas(filas: list[dict[str, str]], nombres: dict[str, str]) -> int:
    if DIR_HOJAS.is_dir():
        for vieja in DIR_HOJAS.glob("hoja-*.webp"):
            vieja.unlink()
    DIR_HOJAS.mkdir(parents=True, exist_ok=True)
    fuente = _fuente(15)
    fuente_chica = _fuente(12)
    columnas, filas_hoja = 4, 5
    por_hoja = columnas * filas_hoja
    ancho_pagina, alto_pagina = 1000, 1400
    margen = 16
    ancho_celda = (ancho_pagina - margen * (columnas + 1)) // columnas
    alto_celda = (alto_pagina - margen * (filas_hoja + 1)) // filas_hoja
    hojas = 0
    for inicio in range(0, len(filas), por_hoja):
        grupo = filas[inicio : inicio + por_hoja]
        lienzo = Image.new("RGB", (ancho_pagina, alto_pagina), (255, 255, 255))
        dibujo = ImageDraw.Draw(lienzo)
        for indice, fila in enumerate(grupo):
            codigo = fila["codigo_origen"].strip()
            columna = indice % columnas
            renglon = indice // columnas
            x = margen + columna * (ancho_celda + margen)
            y = margen + renglon * (alto_celda + margen)
            dibujo.rectangle(
                [x, y, x + ancho_celda - 1, y + alto_celda - 1],
                outline=(220, 220, 220),
            )
            foto_path = DIR_FOTOS / f"{codigo}.webp"
            caja = 150
            if foto_path.is_file():
                with Image.open(foto_path) as mini:
                    mini = mini.convert("RGB")
                    mini.thumbnail((caja, caja))
                    px = x + (ancho_celda - mini.width) // 2
                    py = y + 8
                    lienzo.paste(mini, (px, py))
            else:
                dibujo.rectangle(
                    [x + 20, y + 8, x + ancho_celda - 20, y + 8 + caja],
                    fill=(245, 245, 245),
                )
                dibujo.text((x + 28, y + 70), "sin foto", fill=(120, 120, 120), font=fuente)
            nombre = nombres.get(codigo, codigo)
            texto = f"{codigo}  {nombre}"
            for nlinea, linea in enumerate(_lineas(dibujo, texto, fuente_chica, ancho_celda - 12)):
                dibujo.text(
                    (x + 6, y + caja + 16 + nlinea * 16),
                    linea,
                    fill=(20, 20, 20),
                    font=fuente_chica,
                )
        hojas += 1
        lienzo.save(DIR_HOJAS / f"hoja-{hojas:02d}.webp", format="WEBP", quality=70, method=4)
    return hojas


def main() -> int:
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    filas = leer_fotos()
    nombres = leer_nombres()
    DIR_FOTOS.mkdir(parents=True, exist_ok=True)
    conteo = {clave: 0 for clave in COINCIDENCIAS}
    bajadas = 0
    fallaron = 0
    for fila in filas:
        codigo = fila["codigo_origen"].strip()
        conteo[fila["coincidencia"].strip()] += 1
        try:
            if bajar_una(fila, nombres):
                bajadas += 1
        except (
            HTTPError,
            URLError,
            ValueError,
            OSError,
            Image.UnidentifiedImageError,
            Image.DecompressionBombError,
        ) as error:
            fallaron += 1
            sys.stderr.write(f"falló {codigo}: {error}\n")
    hojas = armar_hojas(filas, nombres)
    for clave in COINCIDENCIAS:
        print(f"{clave}: {conteo[clave]}")
    print(f"bajadas: {bajadas}")
    print(f"fallaron: {fallaron}")
    print(f"hojas: {hojas}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
