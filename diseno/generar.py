"""Dibuja las pantallas de la beta 2 (productos y precios inventados).
python diseno/generar.py            -> diseno/beta-2.html (todas juntas, para mirar)
python diseno/generar.py CARPETA    -> además, los archivos del lienzo en CARPETA/project
"""
import json, sys, pathlib, datetime
TINTA, FONDO, AMARILLO, VERDE, ROJO, GRIS = '#1F2A7A', '#E9EDF7', '#FFD21F', '#0B6B3C', '#B3241C', '#4A5068'
W, H = 390, 844
F = "'Atkinson Hyperlegible Next', 'Atkinson Hyperlegible', Verdana, sans-serif"

def dib(tipo, c, s=84):
    f = {
     'botella': f'<path d="M40 8h20v18c0 8 12 12 12 26v36c0 5-3 8-8 8H36c-5 0-8-3-8-8V52c0-14 12-18 12-26z" fill="{c}"/><rect x="28" y="54" width="44" height="24" fill="#fff"/><rect x="38" y="4" width="24" height="9" rx="2" fill="{TINTA}"/>',
     'bolsa': f'<path d="M22 14h56l-5 10 7 64c0 5-3 8-8 8H28c-5 0-8-3-8-8l7-64z" fill="{c}"/><rect x="32" y="42" width="36" height="30" rx="4" fill="#fff"/><path d="M27 24h46" stroke="{TINTA}" stroke-width="4"/>',
     'caja': f'<path d="M16 30l14-16h54v60L70 92H16z" fill="{c}"/><path d="M16 30h54v62M70 30l14-16" fill="none" stroke="{TINTA}" stroke-width="4"/><rect x="25" y="44" width="36" height="26" fill="#fff"/>',
     'lata': f'<rect x="24" y="12" width="52" height="78" rx="8" fill="{c}"/><rect x="24" y="36" width="52" height="30" fill="#fff"/><path d="M24 20h52M24 82h52" stroke="{TINTA}" stroke-width="4"/>',
     'helado': f'<path d="M28 12c0-5 10-8 22-8s22 3 22 8v48c0 5-3 8-8 8H36c-5 0-8-3-8-8z" fill="{c}"/><rect x="43" y="68" width="14" height="28" rx="6" fill="#D9A15B"/>',
     'jabon': f'<rect x="12" y="34" width="76" height="44" rx="16" fill="{c}"/><rect x="30" y="46" width="40" height="20" rx="8" fill="#fff"/><circle cx="26" cy="20" r="8" fill="{c}"/><circle cx="46" cy="14" r="5" fill="{c}"/>',
    }[tipo]
    return f'<svg viewBox="0 0 100 100" width="{s}" height="{s}" aria-hidden="true" style="display:block">{f}</svg>'

def ico(d, s=34, c='currentColor'):
    return f'<svg viewBox="0 0 24 24" width="{s}" height="{s}" fill="none" stroke="{c}" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true" style="flex:none"><path d="{d}"/></svg>'
I = dict(barras='M5 20v-7M12 20V5M19 20v-11',atras='M15 5l-7 7 7 7', lupa='M10.5 17a6.5 6.5 0 100-13 6.5 6.5 0 000 13zM20 20l-4.8-4.8', persona='M12 11a4 4 0 100-8 4 4 0 000 8zM4 21c0-5 3.500-7 8-7s8 2 8 7',
  caja='M3 8h18v12H3zM7 8V4h10v4M9 14h6', prod='M4 8l8-4 8 4v9l-8 4-8-4zM4 8l8 4 8-4M12 12v9', camion='M2 6h12v11H2zM14 10h4l4 4v3h-8M6 20a2 2 0 100-4 2 2 0 000 4zM18 20a2 2 0 100-4 2 2 0 000 4z',
  gasto='M12 4v14M6 12l6 6 6-6M4 21h16', tag='M3 12l9-9h8v8l-9 9zM16 8h.01', bolsa='M5 8h14l1 13H4zM8.500 8a3.500 3.500 0 017 0', camara='M3 8h4l2-3h6l2 3h4v11H3zM12 16.500a3.500 3.500 0 100-7 3.500 3.500 0 000 7z',
  copia='M12 3v11M7 10l5 5 5-5M4 20h16', borrar='M8 6h13v12H8l-5-6zM12 10l5 4M17 10l-5 4')

def precio(t, ok=True, s=22):
    e = f'background:{AMARILLO};border:2px solid {AMARILLO}' if ok else f'background:#fff;border:2px dashed {GRIS}'
    return f'<span style="{e};color:#14172B;font-weight:800;font-size:{s}px;line-height:1;padding:{s//3}px {s//2}px;border-radius:4px;white-space:nowrap">Bs {t}</span>'
def a(href, est, dentro, et=''):
    et = f' aria-label="{et}"' if et else ''
    return f'<a href="{href}.dc.html"{et} style="text-decoration:none;box-sizing:border-box;{est}">{dentro}</a>'
def b(est, dentro, et=''):
    et = f' aria-label="{et}"' if et else ''
    return f'<button type="button"{et} style="font-family:inherit;cursor:pointer;box-sizing:border-box;border:0;{est}">{dentro}</button>'
def cab(t, volver='Main', extra=''):
    return f'<div style="display:flex;align-items:center;gap:8px;height:64px;padding:0 12px;background:#fff">{a(volver,f"display:flex;align-items:center;justify-content:center;width:52px;height:52px;color:{TINTA}",ico(I["atras"]),"Volver")}<h1 style="margin:0;font-size:27px;font-weight:800;flex:1;color:{TINTA}">{t}</h1>{extra}</div>'
def pant(d): return f'<div style="width:{W}px;height:{H}px;box-sizing:border-box;overflow:hidden;display:flex;flex-direction:column;background:{FONDO};color:#14172B;font-family:{F}">{d}</div>'
LLENO = 'display:flex;align-items:center;justify-content:center;gap:10px;font-weight:800;border-radius:14px;'

def inicio():
    def c(t, sub, ic, href, color=TINTA):
        return a(href, f'display:flex;flex-direction:column;justify-content:space-between;background:#fff;border-radius:14px;padding:14px;height:156px;color:{TINTA}', f'{ico(I[ic],40,color)}<span style="display:block"><span style="display:block;font-size:23px;font-weight:800;line-height:1.1">{t}</span><span style="display:block;font-size:17px;color:{color if color!=TINTA else GRIS};margin-top:4px">{sub}</span></span>')
    g = c('Fiado','Me deben Bs 84','persona','Main',ROJO)+c('Caja de hoy','Bs 236,50','caja','Caja')+c('Llegó mercadería','Anotar compra','camion','Factura')+c('Gasté','Luz, bolsas, pasaje','gasto','Main')+c('Productos','Foto, precio, cantidad','prod','Producto')+c('Repasar precios','12 de 340 listos','tag','Repaso')
    return pant(f'<div style="padding:18px 16px 12px;display:flex;align-items:baseline;justify-content:space-between"><h1 style="margin:0;font-size:30px;font-weight:800;color:{TINTA}">Mi tienda</h1><span style="font-size:18px;color:{GRIS}">martes 15</span></div><div style="padding:0 16px;display:flex;flex-direction:column;gap:12px">'
      + a('Vender', f'{LLENO}background:{TINTA};color:#fff;height:136px;font-size:42px;gap:18px', ico(I['bolsa'],58,AMARILLO)+'<span>Vender</span>')
      + f'<div style="display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:12px">{g}</div>'
      + f'<div style="display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:12px">{a("Numeros",f"{LLENO}background:#fff;color:{TINTA};height:64px;font-size:19px",ico(I["barras"],28)+"<span>Cómo va</span>")}' + b(f'{LLENO}background:transparent;border:2px solid {TINTA};color:{TINTA};height:64px;font-size:19px', ico(I['copia'],26)+'<span>Guardar copia</span>') + '</div></div>')

def vender():
    P = [('Gaseosa cola retornable 2 L','botella','#A83232','13,00',1,2),('Arroz 1 kg','bolsa','#3F7D58','14,00',0,0),('Fideo 400 g','bolsa','#C77700','6,50',0,1),('Leche 1 L','caja','#3C78B4','7,00',1,0)]
    t = ''
    for n,d,c,p,ok,q in P:
        pie = f'<div style="display:flex;align-items:center;justify-content:space-between;background:{TINTA};color:#fff;border-radius:8px;height:52px">' + b('background:transparent;color:#fff;width:56px;height:52px;font-size:34px;font-weight:700','−',f'Quitar {n}') + f'<span style="font-size:26px;font-weight:800">{q}</span>' + b('background:transparent;color:#fff;width:56px;height:52px;font-size:32px;font-weight:700','+',f'Agregar {n}') + '</div>' if q else f'<div style="display:flex;align-items:center;height:52px">{precio(p,ok)}</div>'
        t += f'<div style="background:#fff;border-radius:14px;padding:8px;box-sizing:border-box;border:3px solid {TINTA if q else "#fff"};display:flex;flex-direction:column;gap:6px;height:228px"><div style="height:92px;display:flex;align-items:center;justify-content:center;gap:8px">{dib(d,c)}{f"<span>{precio(p,ok,17)}</span>" if q else ""}</div><div style="font-size:19px;font-weight:700;line-height:1.1;height:42px;display:flex;align-items:center">{n}</div>{pie}</div>'
    tab = f'{LLENO}border-radius:10px;height:56px;font-size:18px;'
    barra = f'<div style="display:grid;grid-template-columns:1.15fr 1fr 1.1fr;gap:8px;padding:10px 12px"><span style="{tab}background:{TINTA};color:#fff">De siempre</span>{a("Estantes",tab+f"background:#fff;color:{TINTA}","Estantes")}{a("Monto",tab+f"background:#fff;color:{TINTA}","Monto suelto")}</div>'
    lupa = b(f'{LLENO}background:{FONDO};color:{TINTA};height:52px;padding:0 14px;font-size:19px', ico(I['lupa'],26)+'<span>Buscar</span>')
    ot = f'{LLENO}background:#fff;height:60px;font-size:21px;'
    pie = f'<div style="margin-top:auto;background:#fff;padding:12px;display:flex;flex-direction:column;gap:10px"><div style="display:flex;justify-content:space-between;align-items:baseline"><span style="font-size:20px;color:{GRIS}">3 productos</span><span style="font-size:36px;font-weight:800">Bs 32,50</span></div>' + a('Cobrar',f'{LLENO}background:{VERDE};color:#fff;height:76px;font-size:30px','Cobrar') + f'<div style="display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:10px">{b(ot+f"border:2px solid {ROJO};color:{ROJO}","Fiado")}{b(ot+f"border:2px solid {TINTA};color:{TINTA}","Para la casa")}</div></div>'
    return pant(cab('Vender',extra=lupa)+barra+f'<div style="display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:10px;padding:0 12px">{t}</div>'+pie)

def estantes():
    E = [('Bebidas','botella','#A83232'),('Abarrotes','bolsa','#3F7D58'),('Golosinas','bolsa','#B8438A'),('Salsas y condimentos','lata','#C77700'),('Limpieza','botella','#3C78B4'),('Higiene','jabon','#7A5BB0'),('Helados','helado','#D0567A'),('Lácteos y carnes','caja','#3C78B4'),('Licores y cigarros','botella','#5A3B22'),('Otros','caja','#6B7280')]
    t = ''.join(a('Vender', f'display:flex;flex-direction:column;align-items:flex-start;justify-content:space-between;background:#fff;border-radius:14px;padding:12px;height:138px;color:{TINTA}', dib(d,c,66)+f'<span style="font-size:20px;font-weight:800;line-height:1.1">{n}</span>') for n,d,c in E)
    return pant(cab('Estantes','Vender')+f'<div style="display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:10px;padding:12px">{t}</div>')

def producto():
    r = b(f'background:#fff;border:2px solid {TINTA};color:{TINTA};width:72px;height:72px;border-radius:14px;font-size:19px;font-weight:800','− 0,50','Bajar 50 centavos')
    s = b(f'background:#fff;border:2px solid {TINTA};color:{TINTA};width:72px;height:72px;border-radius:14px;font-size:19px;font-weight:800','+ 0,50','Subir 50 centavos')
    def fila(k,v): return f'<div style="display:flex;justify-content:space-between;gap:12px;font-size:19px;line-height:1.25"><span style="color:{GRIS}">{k}</span><span style="font-weight:700;text-align:right">{v}</span></div>'
    bt = f'{LLENO}background:{TINTA};color:#fff;height:60px;font-size:20px;'
    return pant(cab('Producto')+f'<div style="background:#fff;display:flex;flex-direction:column;align-items:center;gap:10px;padding:0 16px 16px">{dib("bolsa","#3F7D58",132)}'
      + b(f'{LLENO}background:{FONDO};color:{TINTA};height:52px;padding:0 20px;font-size:19px', ico(I['camara'],26)+'<span>Sacar foto</span>')
      + '<h2 style="margin:2px 0 0;font-size:28px;font-weight:800">Arroz 1 kg</h2></div>'
      + f'<div style="padding:14px 16px;display:flex;flex-direction:column;gap:14px"><div style="display:flex;align-items:center;justify-content:space-between;gap:10px">{r}{a("Monto","",precio("14,00",False,31),"Escribir otro precio")}{s}</div>'
      + b(f'{LLENO}background:{VERDE};color:#fff;height:64px;font-size:23px','Este precio está bien')
      + f'<div style="display:flex;flex-direction:column;gap:8px;border-top:2px solid #C9D0E4;padding-top:12px">{fila("Te costó","Bs 11,50 en noviembre")}{fila("En supermercado","Bs 15,90 en diciembre")}</div>'
      + f'<div style="display:flex;flex-direction:column;gap:10px;border-top:2px solid #C9D0E4;padding-top:12px">{fila("Cuántos hay","Sin contar")}<div style="display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:10px">{b(bt,"Contar")}{b(bt,"Llegaron más")}</div></div></div>')

def repaso():
    g = f'{LLENO}height:76px;font-size:25px;'
    return pant(cab('Repasar precios')+f'<div style="padding:14px 16px 0;display:flex;flex-direction:column;gap:8px"><div style="font-size:19px;color:{GRIS}">Abarrotes: 12 de 44 listos</div><div style="height:12px;border-radius:6px;background:#fff"><div style="width:27%;height:12px;border-radius:6px;background:{TINTA}"></div></div></div>'
      + f'<div style="margin:16px;background:#fff;border-radius:14px;padding:18px 16px 24px;display:flex;flex-direction:column;align-items:center;gap:12px">{dib("bolsa","#C77700",150)}<h2 style="margin:0;font-size:29px;font-weight:800">Fideo 400 g</h2>{precio("6,50",False,40)}<div style="font-size:19px;color:{GRIS}">¿Lo vendés a este precio?</div></div>'
      + f'<div style="margin-top:auto;padding:0 16px 18px;display:flex;flex-direction:column;gap:10px">{b(g+f"background:{VERDE};color:#fff","Sí, está bien")}{a("Monto",g+f"background:{TINTA};color:#fff","Cambiar precio")}<div style="display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:10px">{b(g+f"background:#fff;color:{ROJO};font-size:20px;height:64px","Ya no lo vendo")}{b(g+f"background:#fff;color:{TINTA};font-size:20px;height:64px","Después")}</div></div>')

def monto():
    k = ''.join(b(f'background:#fff;color:{TINTA};border-radius:14px;height:88px;font-size:38px;font-weight:800;display:flex;align-items:center;justify-content:center', ico(I['borrar'],40) if x=='x' else x, 'Borrar' if x=='x' else '') for x in '123456789,0x')
    return pant(cab('Monto suelto','Vender')+f'<div style="background:#fff;padding:6px 16px 22px;text-align:center"><div style="font-size:20px;color:{GRIS}">¿Cuánto es?</div><div style="font-size:64px;font-weight:800;line-height:1.15">Bs 3,50</div><div style="font-size:18px;color:{GRIS}">Para caramelos, pan o algo sin cargar</div></div><div style="display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:10px;padding:14px 16px">{k}</div><div style="margin-top:auto;padding:0 16px 18px">{a("Vender",f"{LLENO}background:{VERDE};color:#fff;height:80px;font-size:28px","Agregar a la venta")}</div>')

def cobrar():
    def bil(n): return a('Vuelto', f'{LLENO}background:#fff;border:3px solid {TINTA};color:{TINTA};height:96px;font-size:34px', f'Bs {n}')
    return pant(cab('Cobrar','Vender')+f'<div style="background:#fff;padding:4px 16px 20px;text-align:center"><div style="font-size:21px;color:{GRIS}">Total</div><div style="font-size:60px;font-weight:800;line-height:1.1">Bs 32,50</div></div><div style="padding:20px 16px 18px;flex:1;display:flex;flex-direction:column;gap:12px"><h2 style="margin:0;font-size:25px;font-weight:800">¿Con cuánto te paga?</h2>'
      + f'<div style="display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:12px">{bil(50)}{bil(100)}{bil(200)}{a("Monto",f"{LLENO}background:#fff;border:2px solid {TINTA};color:{TINTA};height:96px;font-size:23px","Otro monto")}</div>'
      + a('Vender', f'{LLENO}background:{TINTA};color:#fff;height:80px;font-size:26px', 'Venta en QR')
      + a('Vender', f'{LLENO}margin-top:auto;background:{VERDE};color:#fff;height:88px;font-size:28px','Me dio justo')+'</div>')

def vuelto():
    def mon(t, billete=False): return f'<span style="{LLENO}background:#fff;color:#14172B;font-size:22px;width:{96 if billete else 62}px;height:62px;border-radius:{"6px" if billete else "50%"};border:3px solid #14172B;box-sizing:border-box">{t}</span>'
    return pant(f'<div style="flex:1;background:{AMARILLO};display:flex;flex-direction:column;align-items:center;justify-content:center;gap:14px;padding:16px;text-align:center"><h1 style="margin:0;font-size:32px;font-weight:800">Dale de vuelto</h1><div style="font-size:70px;font-weight:800;line-height:1;white-space:nowrap">Bs 17,50</div><div style="font-size:20px">Por ejemplo</div><div style="display:flex;align-items:center;justify-content:center;gap:10px">{mon("10",True)}{mon("5")}{mon("2")}{mon("0,50")}</div></div>'
      + f'<div style="background:#fff;padding:20px 16px 18px;display:flex;flex-direction:column;gap:14px"><div style="display:flex;justify-content:space-between;font-size:21px"><span>Te pagó Bs 50</span><span>Era Bs 32,50</span></div><div style="font-size:21px;font-weight:700;color:{VERDE}">Venta anotada. Entraron Bs 32,50 a la caja.</div>{a("Vender",f"{LLENO}background:{TINTA};color:#fff;height:88px;font-size:30px","Siguiente venta")}{b(f"{LLENO}background:#fff;border:2px solid {ROJO};color:{ROJO};height:60px;font-size:20px","Me equivoqué")}</div>')

def caja():
    def f(k,v,c='#14172B'): return f'<div style="display:flex;justify-content:space-between;gap:12px;font-size:21px"><span>{k}</span><span style="font-weight:800;color:{c};white-space:nowrap">{v}</span></div>'
    return pant(cab('Caja de hoy')+f'<div style="background:#fff;padding:4px 16px 22px"><div style="font-size:21px;color:{GRIS}">Debería haber</div><div style="font-size:58px;font-weight:800;line-height:1.1">Bs 236,50</div></div><div style="padding:20px 16px;display:flex;flex-direction:column;gap:14px">{f("Empecé el día con","Bs 100,00")}{f("Vendí","+ Bs 187,50",VERDE)}{f("Me pagaron fiado","+ Bs 20,00",VERDE)}{f("Compré mercadería","− Bs 61,00",ROJO)}{f("Gasté","− Bs 10,00",ROJO)}<div style="border-top:3px solid {TINTA};padding-top:14px">{f("Debería haber","Bs 236,50")}</div></div>'
      + f'<div style="margin-top:auto;padding:0 16px 18px;display:flex;flex-direction:column;gap:10px">{a("Monto",f"{LLENO}background:{TINTA};color:#fff;height:80px;font-size:26px","Contar la plata")}<div style="font-size:19px;color:{GRIS};text-align:center;line-height:1.35">Por QR: Bs 13,00. Fiado: Bs 15,00.<br>No están en la caja.</div>{a("Historial",f"{LLENO}background:#fff;color:{TINTA};height:64px;font-size:21px","Ver historial")}</div>')

def anillo(hay, de, s=76):
    """Cuánto queda. Sin conteo: punteado y «?», nunca un número inventado."""
    if hay is None:
        return f'<svg viewBox="0 0 80 80" width="{s}" height="{s}" role="img" aria-label="Sin contar" style="flex:none"><circle cx="40" cy="40" r="33" fill="none" stroke="{GRIS}" stroke-width="5" stroke-dasharray="7 8"/><text x="40" y="51" text-anchor="middle" font-size="32" font-weight="800" fill="{GRIS}">?</text></svg>'
    v = 207.3; c = ROJO if hay/de <= .25 else TINTA
    return f'<svg viewBox="0 0 80 80" width="{s}" height="{s}" role="img" aria-label="Quedan {hay}" style="flex:none"><circle cx="40" cy="40" r="33" fill="none" stroke="#C9D0E4" stroke-width="10"/><circle cx="40" cy="40" r="33" fill="none" stroke="{c}" stroke-width="10" stroke-linecap="round" stroke-dasharray="{v*hay/de:.1f} {v}" transform="rotate(-90 40 40)"/><text x="40" y="51" text-anchor="middle" font-size="30" font-weight="800" fill="#14172B">{hay}</text></svg>'

def numeros():
    P = [('Gaseosa cola 2 L','botella','#A83232',42),('Leche 1 L','caja','#3C78B4',31),('Pan','bolsa','#C77700',28),('Arroz 1 kg','bolsa','#3F7D58',17),('Helado de crema','helado','#D0567A',12)]
    f = ''.join(f'<div style="display:flex;align-items:center;gap:12px">{dib(d,c,50)}<div style="flex:1"><div style="display:flex;justify-content:space-between;font-size:20px;font-weight:700"><span>{n}</span><span>{q}</span></div><div style="height:10px;border-radius:5px;background:{FONDO};margin-top:6px"><div style="height:10px;border-radius:5px;background:{TINTA};width:{q/42*100:.0f}%"></div></div></div></div>' for n,d,c,q in P)
    t = f'{LLENO}border-radius:10px;height:56px;font-size:20px;'
    return pant(cab('Cómo va la tienda')+f'<div style="background:#fff;padding:2px 16px 18px"><div style="display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:8px;margin-bottom:14px"><span style="{t}background:{TINTA};color:#fff">Esta semana</span>{b(t+f"background:{FONDO};color:{TINTA}","Este mes")}</div><div style="font-size:20px;color:{GRIS}">Vendiste</div><div style="font-size:50px;font-weight:800;line-height:1.1">Bs 1.240</div><div style="font-size:19px;color:{VERDE};font-weight:700">Bs 90 más que la semana pasada</div></div>'
      + f'<div style="margin:14px 12px 0;background:#fff;border-radius:14px;padding:14px;display:flex;flex-direction:column;gap:12px"><h2 style="margin:0;font-size:23px;font-weight:800">Lo que más se vende</h2>{f}</div>'
      + f'<div style="margin-top:auto;padding:0 12px 16px">{a("Comprar",f"{LLENO}background:{TINTA};color:#fff;height:76px;font-size:25px","Qué conviene comprar")}</div>')

def comprar():
    P = [('Gaseosa cola 2 L',3,24,'Alcanza para 1 día'),('Leche 1 L',5,12,'Alcanza para 2 días'),('Pan',None,0,'Vendiste 28 esta semana'),('Helado de crema',None,0,'Vendiste 12 esta semana'),('Arroz 1 kg',18,20,'Alcanza para 1 semana')]
    f = ''.join(f'<div style="background:#fff;border-radius:14px;padding:12px 14px;display:flex;align-items:center;gap:14px">{anillo(h,d)}<div><div style="font-size:22px;font-weight:800;line-height:1.15">{n}</div><div style="font-size:18px;color:{GRIS};margin-top:3px;line-height:1.25">{t}{". Fijate si queda" if h is None else ""}</div></div></div>' for n,h,d,t in P)
    return pant(cab('Qué comprar','Numeros')+f'<div style="padding:14px 12px;display:flex;flex-direction:column;gap:10px"><div style="font-size:19px;color:{GRIS};line-height:1.3">Según lo que vendés. Vos decidís qué pedir.</div>{f}</div><div style="margin-top:auto;padding:0 12px 16px">{a("Contar",f"{LLENO}background:{TINTA};color:#fff;height:76px;font-size:25px","Contar 5 productos")}</div>')

def contar():
    def k(t,e): return b(f'background:#fff;border:3px solid {TINTA};color:{TINTA};width:88px;height:88px;border-radius:14px;font-size:44px;font-weight:800',t,e)
    g = f'{LLENO}height:80px;font-size:26px;'
    return pant(cab('Contar','Comprar')+f'<div style="padding:12px 16px;font-size:20px;color:{GRIS}">Producto 2 de 5. Una vez por semana.</div><div style="margin:0 16px;background:#fff;border-radius:14px;padding:22px 16px 26px;display:flex;flex-direction:column;align-items:center;gap:14px">{dib("caja","#3C78B4",140)}<h2 style="margin:0;font-size:29px;font-weight:800">Leche 1 L</h2><div style="font-size:21px;color:{GRIS}">¿Cuántas te quedan?</div></div>'
      + f'<div style="display:flex;align-items:center;justify-content:space-between;padding:26px 24px">{k("−","Una menos")}<span style="font-size:76px;font-weight:800;line-height:1">5</span>{k("+","Una más")}</div>'
      + f'<div style="margin-top:auto;padding:0 16px 18px;display:flex;flex-direction:column;gap:10px">{a("Comprar",g+f"background:{VERDE};color:#fff","Quedan 5")}{a("Comprar",f"{LLENO}background:#fff;color:{TINTA};height:64px;font-size:21px","Ahora no")}</div>')

def historial():
    t = f'{LLENO}border-radius:10px;height:54px;font-size:18px;'
    def v(h,q,m,c,como,anul=False):
        raya = 'text-decoration:line-through;' if anul else ''
        return f'<div style="background:#fff;border-radius:14px;padding:12px 14px;display:flex;justify-content:space-between;gap:12px;align-items:center"><div style="min-width:0"><div style="font-size:20px;font-weight:700;line-height:1.15;{raya}">{q}</div><div style="font-size:18px;color:{ROJO if anul else GRIS};margin-top:3px">{h}{". Anulada: me equivoqué" if anul else ""}</div></div><div style="text-align:right;white-space:nowrap"><div style="font-size:23px;font-weight:800;{raya}">Bs {m}</div><div style="font-size:18px;font-weight:700;color:{c}">{como}</div></div></div>'
    f = v('17:42','Gaseosa cola 2 L','13,00',TINTA,'QR')+v('17:30','Arroz 1 kg y 2 más','32,50',VERDE,'Billetes')+v('16:55','Helado de crema','5,00',GRIS,'Billetes',True)+v('16:10','Leche 1 L','7,00',ROJO,'Fiado')+v('15:48','Monto suelto','3,50',VERDE,'Billetes')
    return pant(cab('Historial','Caja')+f'<div style="background:#fff;padding:0 12px 14px;display:grid;grid-template-columns:.8fr 1.1fr .7fr .9fr;gap:8px"><span style="{t}background:{TINTA};color:#fff">Todo</span>{b(t+f"background:{FONDO};color:{TINTA}","Billetes")}{b(t+f"background:{FONDO};color:{TINTA}","QR")}{b(t+f"background:{FONDO};color:{TINTA}","Fiado")}</div><div style="padding:14px 12px;display:flex;flex-direction:column;gap:10px"><h2 style="margin:0 4px;font-size:22px;font-weight:800">Hoy, martes 15</h2>{f}</div><div style="margin-top:auto;background:#fff;padding:14px 16px;display:flex;justify-content:space-between;font-size:20px"><span>Billetes <b>Bs 36,00</b></span><span>QR <b>Bs 13,00</b></span></div>')

def factura():
    def op(ic,t,sub): return b(f'background:#fff;border-radius:14px;padding:16px;min-height:128px;color:{TINTA};display:flex;align-items:center;gap:16px;text-align:left;width:100%', ico(ic,46)+f'<span><span style="display:block;font-size:24px;font-weight:800;line-height:1.15">{t}</span><span style="display:block;font-size:18px;color:{GRIS};margin-top:4px;line-height:1.25">{sub}</span></span>')
    qr='M4 4h6v6H4zM14 4h6v6h-6zM4 14h6v6H4zM14 14h2v2h-2zM18 18h2v2h-2zM18 14h2M14 18v2'
    return pant(cab('Llegó mercadería')+f'<div style="padding:16px;display:flex;flex-direction:column;gap:12px"><h2 style="margin:0;font-size:24px;font-weight:800">¿Qué papel te dieron?</h2>{op(qr,"Factura con código QR","Apuntá la cámara al cuadrito")}{op(I["camara"],"Nota de entrega o recibo","Sacale una foto y poné el total")}{op(I["gasto"],"Ninguno","Poné solo cuánto pagaste")}</div><div style="margin-top:auto;background:#fff;padding:18px 16px;font-size:19px;line-height:1.35;color:{GRIS}">Después elegís si ya lo pagaste o si lo debés.</div>')

S = [('Main','Inicio',inicio()),('Vender','Vender',vender()),('Estantes','Estantes',estantes()),('Monto','Monto suelto',monto()),('Producto','Producto',producto()),('Repaso','Repasar precios',repaso()),
     ('Cobrar','Cobrar',cobrar()),('Vuelto','Vuelto',vuelto()),('Caja','Caja de hoy',caja()),('Factura','Llegó mercadería (beta 3)',factura()),
     ('Historial','Historial (beta 2.1)',historial()),('Numeros','Cómo va la tienda (beta 2.1)',numeros()),('Comprar','Qué comprar (beta 2.1)',comprar()),('Contar','Contar 5 por semana (beta 2.1)',contar())]
FONT = '<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Atkinson+Hyperlegible+Next:wght@400;700;800&display=swap">'
aqui = pathlib.Path(__file__).parent
cuerpo = ''.join(f'<figure id="{i}" style="margin:0"><figcaption style="font:700 18px Verdana;margin:0 0 10px">{t}</figcaption>{h}</figure>' for i,t,h in S)
import re
cuerpo = re.sub(r'href="(\w+)\.dc\.html"', r'href="#\1"', cuerpo)
(aqui/'beta-2.html').write_text(f'<!doctype html><html lang="es"><meta charset="utf-8"><meta name="viewport" content="width=device-width"><title>Beta 2</title>{FONT}<body style="margin:24px;display:flex;flex-wrap:wrap;gap:40px;background:#C9D0E4">{cuerpo}</body></html>', encoding='utf-8')
if len(sys.argv) > 1:
    p = pathlib.Path(sys.argv[1])/'project'; p.mkdir(parents=True, exist_ok=True)
    for i,t,h in S:
        (p/f'{i}.dc.html').write_text(f'<!doctype html>\n<html lang="es">\n<head>\n<meta charset="utf-8">\n<title>{t}</title>\n<script src="./support.js"></script>\n</head>\n<body>\n<x-dc>\n<helmet>\n{FONT}\n<style>\nbody{{margin:0}}\n</style>\n</helmet>\n{h}\n</x-dc>\n<script type="text/x-dc" data-dc-script data-props=\'{{"$preview":{{"width":{W},"height":{H}}}}}\'>\nclass Component extends DCLogic {{\nrenderVals() {{ return {{}}; }}\n}}\n</script>\n</body>\n</html>\n', encoding='utf-8')
    ix = {"v":3,"createdOnFiles":{"v":1,"at":datetime.datetime.now(datetime.timezone.utc).strftime('%Y-%m-%dT%H:%M:%SZ')},"title":"Pantallas de la beta 2","launch":{"view":"canvas"},"pages":[],"boards":{f'{i}.dc.html':{"x":n%6*(W+80),"y":n//6*(H+120),"w":W,"h":H,"title":t,"is_interactive":True} for n,(i,t,_) in enumerate(S)},"order":[f'{i}.dc.html' for i,_,_ in S],"notes":{},"designSystems":[]}
    (p/'canvas.json').write_text(json.dumps(ix,ensure_ascii=False), encoding='utf-8')
