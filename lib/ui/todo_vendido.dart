import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/estadisticas.dart';
import '../datos/orden.dart';
import '../dinero/dinero.dart';
import 'mercaderia.dart';
import 'piezas/estilo.dart';
import 'piezas/ordenar.dart';
import 'piezas/foto_producto.dart';
import 'piezas/nombre_visible.dart';
import 'proveedores.dart';

const _gris = Color(0xFF4A5068);

/// Todo lo vendido, con foto, cantidad y plata. El total es el de «Cómo va».
class PantallaTodoVendido extends ConsumerStatefulWidget {
  const PantallaTodoVendido({
    super.key,
    this.periodo = Periodo.semana,
    this.desde,
    this.hasta,
  });

  final Periodo periodo;

  /// Tramo del registro, si se abrió desde ahí. Si no, vale [periodo].
  final int? desde, hasta;

  @override
  ConsumerState<PantallaTodoVendido> createState() =>
      _PantallaTodoVendidoState();
}

class _PantallaTodoVendidoState extends ConsumerState<PantallaTodoVendido> {
  late Periodo _periodo = widget.periodo;
  late int? _desde = widget.desde;
  late int? _hasta = widget.hasta;
  late Future<List<VendidoDetalle>> _datos = _leer();

  Future<List<VendidoDetalle>> _leer() {
    final est = ref.read(estadisticasProvider);
    final desde = _desde;
    final hasta = _hasta;
    if (desde != null && hasta != null) return est.vendidoEntre(desde, hasta);
    return est.vendidoEn(_periodo);
  }

  void _elegir(Periodo p) {
    if (p == _periodo && _desde == null) return;
    setState(() {
      _periodo = p;
      _desde = null;
      _hasta = null;
      _datos = _leer();
    });
  }

  OrdenVendido get _orden {
    final id = ordenRecordado('vendido') ?? OrdenVendido.ultimo.name;
    return OrdenVendido.values.byName(id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Estilo.fondo,
      body: Column(
        children: [
          const BarraVolver('Lo que vendiste'),
          Expanded(
            child: FutureBuilder(
              future: _datos,
              builder: (context, snap) {
                if (snap.hasError) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'No pude leer las ventas.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 22),
                      ),
                    ),
                  );
                }
                final cruda = snap.connectionState == ConnectionState.done
                    ? snap.data
                    : null;
                final lista = cruda == null ? null : ordenarVendido(cruda, _orden);
                return _cuerpo(lista);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _cuerpo(List<VendidoDetalle>? lista) {
    final total = lista?.fold<int>(0, (s, e) => s + e.centavos);
    return CustomScrollView(
      primary: false,
      slivers: [
        SliverToBoxAdapter(child: _encabezado(total)),
        if (lista != null && lista.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                _vacio(),
                key: const Key('todo_vacio'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 22, height: 1.25),
              ),
            ),
          )
        else if (lista != null)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
            sliver: SliverToBoxAdapter(
              child: Column(
                children: [for (final d in lista) _renglon(d)],
              ),
            ),
          ),
      ],
    );
  }

  String _vacio() => switch (_periodo) {
    Periodo.dia => 'Hoy todavía no vendiste.',
    Periodo.semana => 'Todavía no vendiste esta semana.',
    Periodo.mes => 'Todavía no vendiste este mes.',
  };

  Widget _encabezado(int? total) {
    Widget opcion(String texto, Periodo p) {
      final elegido = p == _periodo;
      return Expanded(
        child: Semantics(
          selected: elegido,
          child: FilledButton(
            key: Key('todo_${p.name}'),
            style: botonGrande(
              elegido ? Estilo.azul : Estilo.fondo,
              elegido ? Colors.white : Estilo.azul,
              letra: 18,
            ),
            onPressed: () => _elegir(p),
            child: Text(texto, textAlign: TextAlign.center),
          ),
        ),
      );
    }

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              opcion('Hoy', Periodo.dia),
              const SizedBox(width: 8),
              opcion('Esta semana', Periodo.semana),
              const SizedBox(width: 8),
              opcion('Este mes', Periodo.mes),
            ],
          ),
          const SizedBox(height: 14),
          const Text('Vendiste', style: TextStyle(fontSize: 20, color: _gris)),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              total == null ? '…' : textoDesdeCentavos(total),
              key: const Key('total_todo'),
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
          const SizedBox(height: 12),
          BotonOrdenar(
            pantalla: 'vendido',
            opciones: opcionesVendido,
            porDefecto: OrdenVendido.ultimo.name,
            alElegir: (_) => setState(() {}),
          ),
        ],
      ),
    );
  }

  Widget _renglon(VendidoDetalle d) {
    final p = d.producto;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          key: Key('vendido_${d.productoId ?? 'varios'}'),
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FotoProducto(
                fotoRuta: p?.fotoRuta,
                codigoOrigen: p?.codigoOrigen,
                estante: p?.estante,
                lado: 64,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nombreVisible(d.nombre),
                      style: const TextStyle(
                        fontSize: 22,
                        height: 1.15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${d.cantidad}  ·  ${textoDesdeCentavos(d.centavos)}',
                      style: const TextStyle(fontSize: 20, height: 1.2),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
