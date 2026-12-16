"""Simula pedidos semanales con ventas INVENTADAS (no son datos de la tienda).

Pregunta: si la app sugiere cuánto comprar, ¿cuántas semanas faltaría producto y cuánto sobraría?
Regla probada: pedir = venta esperada de 7 días + colchón, menos lo que queda.
  esperada = unidades de los últimos N días / N * 7;  colchón = k * raíz(esperada), hacia arriba.
Uso: python datos/scripts/simular_pedidos.py
"""
import math
import random

SEMANA = [0.9, 0.9, 0.9, 0.95, 1.1, 1.25, 1.0]  # fin de semana vende más (supuesto)


def poisson(r, lam):
    limite, k, p = math.exp(-lam), 0, 1.0
    while True:
        p *= r.random()
        if p <= limite:
            return k
        k += 1


def simular(por_semana, ventana, k, olvido, semanas=26, veces=400):
    """olvido: parte de las ventas que no se anotan. Cada lunes se cuenta y se pide."""
    r = random.Random(7)
    falto = pedido_total = 0
    sobra = vendido = 0.0
    for _ in range(veces):
        dias = [poisson(r, por_semana / 7 * SEMANA[d % 7]) for d in range(ventana)]
        hist = [sum(r.random() >= olvido for _ in range(n)) for n in dias]
        stock = 0
        for _s in range(semanas):
            esperada = sum(hist[-ventana:]) / ventana * 7
            meta = math.ceil(esperada + k * math.sqrt(esperada))
            stock += max(0, meta - stock)
            quiso = vend = 0
            for d in range(7):
                n = poisson(r, por_semana / 7 * SEMANA[d])
                v = min(n, stock)
                stock -= v
                quiso += n
                vend += v
                hist.append(sum(r.random() >= olvido for _ in range(v)))
            falto += vend < quiso
            vendido += vend
            sobra += stock
            pedido_total += 1
    return 100 * falto / pedido_total, 100 * sobra / max(vendido, 1)


if __name__ == '__main__':
    print('vende/sem  historia  colchon  olvido | semanas que falto  sobra vs vendido')
    for lam in (2, 7, 20, 60):
        for ventana, k, olvido in ((7, 0, 0), (14, 0, 0), (14, 1, 0), (28, 1, 0), (28, 1.6, 0), (28, 1.6, 0.2)):
            f, s = simular(lam, ventana, k, olvido)
            print(f'{lam:8}  {ventana:8}  {k:7}  {olvido:6.0%} | {f:16.0f}%  {s:15.0f}%')
