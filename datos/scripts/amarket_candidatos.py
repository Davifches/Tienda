"""Baja una vez el catalogo publico de Amarket (products.json, 1 pedido por segundo) y propone,
para cada producto de auditoria.csv, los 3 titulos mas parecidos (comparando marca y tamano).
Uso: python -I amarket_candidatos.py <entrada/auditoria.csv> <salida_dir>
Salida: <salida_dir>/amarket.json (cache) y <salida_dir>/entrada/candidatos_amarket.csv
Solo https; no ejecuta nada de lo bajado. Las fotos son de terceros: carpeta privada, nunca en Tienda."""
import csv, json, re, sys, time, pathlib, unicodedata
from urllib.request import Request, urlopen

aud, sal = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
cache = sal / 'amarket.json'

def norm(s):
    s = unicodedata.normalize('NFKD', s or '').encode('ascii', 'ignore').decode().lower()
    return re.sub(r'[^a-z0-9. ]', ' ', s)

def bajar():
    if cache.exists():
        return json.loads(cache.read_text(encoding='utf-8'))
    todos = []
    for pag in range(1, 60):
        url = f'https://amarket.com.bo/products.json?limit=250&page={pag}'
        req = Request(url, headers={'User-Agent': 'Mozilla/5.0 (catalogo familiar)'})
        lote = None
        for intento in range(4):
            try:
                with urlopen(req, timeout=90) as r:
                    lote = json.loads(r.read().decode('utf-8')).get('products', [])
                break
            except Exception as e:
                print('reintento', pag, e, flush=True); time.sleep(5 * (intento + 1))
        if lote is None: break
        if not lote: break
        for p in lote:
            img = (p.get('images') or [{}])[0].get('src')
            if img: todos.append({'t': p.get('title', ''), 'v': p.get('vendor', ''), 'h': p.get('handle', ''), 'img': img})
        print('pagina', pag, len(todos), flush=True)
        time.sleep(1)
    cache.write_text(json.dumps(todos), encoding='utf-8')
    return todos

prods = bajar()
idx = [(norm(p['t'] + ' ' + p['v']), p) for p in prods]
tam = re.compile(r'\d+[.,]?\d*\s*(ml|l|lt|litros?|kg|g|gr|cc|un|u)\b')

def tamanos(s):
    return {re.sub(r'\s|lt|litros?', lambda m: '' if m.group().isspace() else 'l', a.replace(',', '.')) + b
            for a, b in re.findall(r'(\d+[.,]?\d*)\s*(ml|l|lt|litros?|kg|g|gr|cc)\b', s)}

filas = []
with open(aud, encoding='utf-8', newline='') as f:
    for r in csv.DictReader(f):
        cod = r['ID']
        q = norm(f"{r['Producto']} {r['Marca']}")
        qt = {w for w in q.split() if len(w) > 2}
        qs = tamanos(norm(r.get('Presentación', '')) + ' ' + q)
        marca = norm(r['Marca']).split('(')[0].strip()
        pt = []
        for n, p in idx:
            nt = set(n.split())
            if not qt: continue
            sc = len(qt & nt) / len(qt)
            if marca and marca.split()[0] in nt: sc += 0.3
            if qs and qs & tamanos(n): sc += 0.3
            if sc > 0.5: pt.append((sc, p))
        pt.sort(key=lambda x: -x[0])
        for k, (sc, p) in enumerate(pt[:3], 1):
            filas.append([cod, k, round(sc, 2), p['t'], p['v'], p['img'], f"https://amarket.com.bo/products/{p['h']}"])
out = sal / 'entrada' / 'candidatos_amarket.csv'
out.parent.mkdir(parents=True, exist_ok=True)
with open(out, 'w', newline='', encoding='utf-8') as f:
    w = csv.writer(f); w.writerow(['codigo_origen', 'rank', 'puntaje', 'titulo', 'marca_tienda', 'url_imagen', 'pagina']); w.writerows(filas)
print('productos con candidatos:', len({x[0] for x in filas}), 'de', sum(1 for _ in open(aud, encoding='utf-8')) - 1)
