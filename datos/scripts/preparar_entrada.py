"""Prepara auditoria.csv, facturas.csv y pendientes.csv SIN cliente, telefono ni proveedor.
Uso: python -I preparar_entrada.py <carpeta_originales> <carpeta_salida>
Despues comprueba que ningun nombre de proveedor/cliente ni telefono quedo en la salida."""
import csv, re, sys, pathlib, openpyxl

orig, sal = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
sal.mkdir(parents=True, exist_ok=True)
AUD, CAT = orig/'Auditoria_Precios_Tienda.xlsx', orig/'Catalogo_Historico_Tienda.xlsx'

def hoja(path, nombre):
    wb = openpyxl.load_workbook(path, read_only=True, data_only=True)
    filas = list(wb[nombre].iter_rows(values_only=True))
    return [str(c).strip() for c in filas[0]], filas[1:]

def escribir(nombre, enc, filas):
    with open(sal/nombre, 'w', newline='', encoding='utf-8') as f:
        w = csv.writer(f); w.writerow(enc)
        for r in filas: w.writerow(['' if c is None else c for c in r])
    print(nombre, len(filas), 'filas')

# 1) auditoria: se quita la columna que nombra documentos y proveedores
enc, filas = hoja(AUD, 'Auditoria_Precios')
quitar = {i for i, c in enumerate(enc) if c.startswith('Fuente del costo') or c == 'Fuentes'}
keep = [i for i in range(len(enc)) if i not in quitar]
escribir('auditoria.csv', [enc[i] for i in keep], [[r[i] for i in keep] for r in filas if r[0]])

# 2) pendientes: sin la columna "A quien consultar"
enc, filas = hoja(AUD, 'Pendientes_Confirmar')
keep = [i for i, c in enumerate(enc) if not c.startswith('A qui')]
escribir('pendientes.csv', [enc[i] for i in keep], [[r[i] for i in keep] for r in filas if r[1]])

# 3) facturas: catalogo_maestro sin proveedores ni historial (traen proveedor)
with open(orig/'catalogo_maestro.csv', encoding='utf-8-sig', newline='') as f:
    rd = csv.DictReader(f)
    cols = [c for c in rd.fieldnames if c not in ('proveedores', 'historial')]
    escribir('facturas.csv', cols, [[r[c] for c in cols] for r in rd])

# 4) comprobacion: lista de textos sensibles sacada de los originales
sens = set()
enc, filas = hoja(CAT, 'Proveedores')
for r in filas:
    if r[0]: sens.add(str(r[0]).strip())          # nombre del proveedor
    for c in r:                                    # telefonos u otros numeros largos
        if c is not None and isinstance(c, str) and re.search(r'\d{6,}', c): sens.add(c.strip())
enc, filas = hoja(CAT, 'Historial_Compras')
for i, c in enumerate(enc):
    if 'liente' in c:
        for r in filas:
            if r[i]: sens.add(str(r[i]).strip())
sens = {s for s in sens if len(s) > 4}
malos = 0
for nom in ('auditoria.csv', 'facturas.csv', 'pendientes.csv'):
    t = (sal/nom).read_text(encoding='utf-8').lower()
    for s in sens:
        if s.lower() in t:
            malos += 1; print('SENSIBLE en', nom, '(', len(s), 'letras )')
    if re.search(r'(?<!\d)[67]\d{7}(?!\d)', t): malos += 1; print('POSIBLE TELEFONO en', nom)
print('textos sensibles buscados:', len(sens), '| coincidencias:', malos)
sys.exit(1 if malos else 0)
