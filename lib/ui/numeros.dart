import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/estadisticas.dart';
import '../datos/libro.dart';
import '../dinero/dinero.dart';
import 'comprar.dart';
import 'mercaderia.dart';
import 'piezas/ayuda.dart';
import 'piezas/estilo.dart';
import 'piezas/foto_producto.dart';
import 'piezas/nombre_visible.dart';
import 'proveedores.dart';
import 'todo_vendido.dart';

const _gris = Color(0xFF4A5068);

typedef _Numeros = (ComoVa, Map<String, ProductoVista>, Set<String>);

/// «Cómo va la tienda»: cuánto vendió esta semana o este mes, qué sale más y qué no salió.
class PantallaNumeros extends ConsumerStatefulWidget {
  const PantallaNumeros({super.key});

  @override
  ConsumerState<PantallaNumeros> createState() => _PantallaNumerosState();
}

class _PantallaNumerosState extends ConsumerState<PantallaNumeros> {
  /// Cuántos «No se vendió» se ven antes de tocar «Ver todos».
  static const _primeros = 5;

  var _semana = true;
  var _todos = false;
  late Future<_Numeros> _datos = _leer();

  Future<_Numeros> _leer() async {
    final libro = ref.read(libroProvider);
    final v = await ref.read(estadisticasProvider).comoVa(semana: _semana);
    // Para la foto. Con todos los estados: lo vendido se muestra aunque hoy ya no se venda.
    final productos = await libro.buscarProductos(
      '',
      estados: EstadoProducto.values.toSet(),
    );
    // «No se vendió» solo entre los que alguna vez salieron en una venta o un fiado.
    final ahora = ref.read(relojProvider)() + 1;
    final movs = await libro.movimientosEntre(0, ahora);
    final algunaVez = {
      for (final m in movs)
        if (!m.anulado &&
            (m.tipo == 'venta' || m.tipo == 'fiado') &&
            m.producto != null)
          m.producto!,
    };
    return (v, {for (final p in productos) p.id: p}, algunaVez);
  }

  void _elegir(bool semana) {
    if (semana == _semana) return;
    setState(() {
      _semana = semana;
      _todos = false;
      _datos = _leer();
    });
  }

  Future<void> _comprar() async {
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const PantallaComprar()));
    if (mounted) setState(() => _datos = _leer());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Estilo.fondo,
      body: Column(
        children: [
          const BarraVolver('Cómo va la tienda', ayuda: Ayuda.comoVa),
          Expanded(
            child: FutureBuilder(
              future: _datos,
              builder: (context, snap) {
                if (snap.hasError) {
                  return const Center(
                    child: Text(
                      'No pude leer las ventas.',
                      style: TextStyle(fontSize: 22),
                    ),
                  );
                }
                // Mientras lee el otro período no se muestra el número del anterior.
                final v = snap.connectionState == ConnectionState.done
                    ? snap.data
                    : null;
                return _cuerpo(v);
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
          child: FilledButton(
            key: const Key('ir_comprar'),
            style: botonGrande(Estilo.azul, Colors.white),
            onPressed: _comprar,
            child: const Text(
              'Qué conviene comprar',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }

  Widget _cuerpo(_Numeros? datos) {
    final v = datos?.$1;
    final algunaVez = datos?.$3 ?? const <String>{};
    // El catálogo entero no entra: solo lo que ella ya vendió alguna vez.
    final noVendidos = [
      for (final nombre in v?.noSeVendio ?? const <String>[])
        if (algunaVez.contains(nombre)) nombre,
    ];
    final vistos = _todos ? noVendidos : noVendidos.take(_primeros).toList();
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _total(v)),
        if (v != null)
          SliverPadding(
            padding: const EdgeInsets.all(12),
            sliver: SliverToBoxAdapter(child: _ranking(v, datos!.$2)),
          ),
        if (noVendidos.isNotEmpty) ...[
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('No se vendió', style: _titulo),
                  Text(
                    _contados(noVendidos.length),
                    key: const Key('no_vendidos'),
                    style: const TextStyle(fontSize: 18, color: _gris),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
          // Pueden ser cientos: se arma solo lo que se ve.
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList.builder(
              itemCount: vistos.length,
              itemBuilder: (_, i) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child:                   Text(
                    nombreVisible(vistos[i]),
                    style: const TextStyle(fontSize: 20, height: 1.2),
                  ),
              ),
            ),
          ),
          if (vistos.length < noVendidos.length)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
              sliver: SliverToBoxAdapter(
                child: FilledButton(
                  key: const Key('ver_no_vendidos'),
                  style: botonGrande(Colors.white, Estilo.azul, letra: 20),
                  onPressed: () => setState(() => _todos = true),
                  child: Text(
                    'Ver los ${noVendidos.length}',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
        ],
      ],
    );
  }

  String _contados(int n) {
    final cuando = _semana ? 'esta semana' : 'este mes';
    return n == 1 ? '1 producto $cuando' : '$n productos $cuando';
  }

  Widget _total(ComoVa? v) {
    Widget opcion(String texto, bool semana) {
      final elegido = semana == _semana;
      return Expanded(
        child: Semantics(
          selected: elegido,
          child: FilledButton(
            key: Key(semana ? 'periodo_semana' : 'periodo_mes'),
            style: botonGrande(
              elegido ? Estilo.azul : Estilo.fondo,
              elegido ? Colors.white : Estilo.azul,
              letra: 20,
            ),
            onPressed: () => _elegir(semana),
            child: Text(texto, textAlign: TextAlign.center),
          ),
        ),
      );
    }

    final (texto, color) = v == null ? ('', _gris) : _comparacion(v);
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              opcion('Esta semana', true),
              const SizedBox(width: 8),
              opcion('Este mes', false),
            ],
          ),
          const SizedBox(height: 14),
          const Text('Vendiste', style: TextStyle(fontSize: 20, color: _gris)),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              v == null ? '…' : textoDesdeCentavos(v.totalCentavos),
              key: const Key('total_vendido'),
              style: const TextStyle(
                fontSize: 48,
                height: 1.15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const Text(
            'Con lo fiado. Sin lo de la casa.',
            style: TextStyle(fontSize: 18, color: _gris),
          ),
          const SizedBox(height: 8),
          Text(
            texto,
            key: const Key('comparacion'),
            style: TextStyle(
              fontSize: 19,
              height: 1.25,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 14),
          FilledButton(
            key: const Key('ver_todo_vendido'),
            style: botonGrande(Estilo.azul, Colors.white, letra: 22),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => PantallaTodoVendido(
                  periodo: _semana ? Periodo.semana : Periodo.mes,
                ),
              ),
            ),
            child: const Text(
              'Ver todo lo que vendiste',
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  (String, Color) _comparacion(ComoVa v) {
    if (v.pocosDias) {
      return ('Todavía hay pocos días anotados.', _gris);
    }
    final d = v.diferenciaCentavos;
    if (d == null) {
      return (
        _semana
            ? 'Todavía no hay una semana pasada completa para comparar.'
            : 'Todavía no hay un mes pasado completo para comparar.',
        _gris,
      );
    }
    final antes = _semana ? 'la semana pasada' : 'el mes pasado';
    if (d == 0) return ('Igual que $antes a esta altura.', _gris);
    final monto = textoDesdeCentavos(d.abs());
    return d > 0
        ? ('$monto más que $antes a esta altura.', Estilo.cobrar)
        : ('$monto menos que $antes a esta altura.', Estilo.deuda);
  }

  Widget _ranking(ComoVa v, Map<String, ProductoVista> productos) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Lo que más se vende', style: _titulo),
          const SizedBox(height: 12),
          if (v.masVendidos.isEmpty)
            Text(
              _semana
                  ? 'Todavía no hay productos vendidos esta semana.'
                  : 'Todavía no hay productos vendidos este mes.',
              style: const TextStyle(fontSize: 20, height: 1.25),
            )
          else
            for (final m in v.masVendidos)
              _renglon(
                m,
                productos[m.productoId],
                v.masVendidos.first.cantidad,
              ),
        ],
      ),
    );
  }

  Widget _renglon(VendidoVista m, ProductoVista? p, int mayor) {
    return MergeSemantics(
      child: Padding(
        key: Key('mas_vendido_${m.productoId}'),
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            FotoProducto(
              fotoRuta: p?.fotoRuta,
              codigoOrigen: p?.codigoOrigen,
              estante: p?.estante,
              lado: 50,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(nombreVisible(m.nombre), style: _fuerte),
                      ),
                      const SizedBox(width: 8),
                      Text('${m.cantidad}', style: _fuerte),
                    ],
                  ),
                  const SizedBox(height: 6),
                  // La barra repite el número de al lado: no hace falta leerla en voz alta.
                  ExcludeSemantics(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(5),
                      child: LinearProgressIndicator(
                        minHeight: 10,
                        value: m.cantidad / mayor,
                        color: Estilo.azul,
                        backgroundColor: Estilo.fondo,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const _titulo = TextStyle(fontSize: 23, fontWeight: FontWeight.w800);
const _fuerte = TextStyle(
  fontSize: 20,
  height: 1.2,
  fontWeight: FontWeight.w700,
);
