import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/estadisticas.dart';
import 'contar.dart';
import 'mercaderia.dart';
import 'piezas/anillo_stock.dart';
import 'piezas/estilo.dart';
import 'producto.dart';
import 'proveedores.dart';

const _gris = Color(0xFF4A5068);

typedef _Consejo = (CompraSugerida, AnilloStock);

/// «Qué comprar»: según lo que se vende, primero lo que se acaba antes. Solo aconseja.
class PantallaComprar extends ConsumerStatefulWidget {
  const PantallaComprar({super.key});

  @override
  ConsumerState<PantallaComprar> createState() => _PantallaComprarState();
}

class _PantallaComprarState extends ConsumerState<PantallaComprar> {
  late Future<List<_Consejo>> _datos = _leer();

  /// Cuántas anotaciones «No me acuerdo» hay: no bajan lo que queda hasta que se revisen.
  int _sinDia = 0;

  Future<List<_Consejo>> _leer() async {
    final est = ref.read(estadisticasProvider);
    _sinDia = await ref.read(libroProvider).porRevisarFecha();
    return [
      for (final c in await est.queComprar())
        // Sin contar no hay nada que leer: el anillo va punteado.
        (c, c.stock == null ? AnilloStock() : await est.anillo(c.producto.id)),
    ];
  }

  Future<void> _ir(Widget pantalla) async {
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => pantalla));
    if (mounted) setState(() => _datos = _leer());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Estilo.fondo,
      body: Column(
        children: [
          const BarraVolver('Qué comprar'),
          Expanded(
            child: FutureBuilder(
              future: _datos,
              builder: (context, snap) {
                if (snap.hasError) return _aviso('No pude leer las ventas.');
                final lista = snap.data;
                if (lista == null) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (lista.isEmpty) {
                  return _aviso(
                    'No hay ventas anotadas en los últimos 14 días. '
                    'Cuando vendas, acá vas a ver qué se está acabando.',
                  );
                }
                return ListView.builder(
                  key: const Key('consejos'),
                  padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
                  itemCount: lista.length + 1,
                  itemBuilder: (_, i) => i == 0
                      ? Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Text(
                            'Según lo que vendés. Vos decidís qué pedir.'
                            '${_sinDia > 0 ? '\nLo que anotaste con «No me acuerdo» no baja lo que queda hasta que lo revises.' : ''}',
                            key: const Key('nota_comprar'),
                            style: const TextStyle(
                              fontSize: 19,
                              height: 1.3,
                              color: _gris,
                            ),
                          ),
                        )
                      : _renglon(lista[i - 1]),
                );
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
            key: const Key('ir_contar'),
            style: botonGrande(Estilo.azul, Colors.white),
            onPressed: () => _ir(const PantallaContar()),
            child: const Text(
              'Contar 5 productos',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }

  Widget _aviso(String texto) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(
        texto,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 22, height: 1.25),
      ),
    ),
  );

  Widget _renglon(_Consejo consejo) {
    final (c, anillo) = consejo;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          key: Key('consejo_${c.producto.id}'),
          borderRadius: BorderRadius.circular(14),
          onTap: () => _ir(PantallaProducto(id: c.producto.id)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                AnilloCantidad(anillo),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.producto.nombre,
                        style: const TextStyle(
                          fontSize: 22,
                          height: 1.15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        textoConsejo(c),
                        style: TextStyle(
                          fontSize: 18,
                          height: 1.25,
                          color: anillo.rojo || c.revisar
                              ? Estilo.deuda
                              : _gris,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Lo que se le dice de un producto. Sin contar nunca se promete una cantidad.
String textoConsejo(CompraSugerida c) {
  if (c.revisar) return 'Salió más de lo contado. Contá de nuevo.';
  final dias = c.diasAlcanza;
  if (dias != null) {
    if (c.stock == 0) return 'Se acabó';
    final texto = dias == 0
        ? 'Alcanza para menos de 1 día'
        : dias == 1
        ? 'Alcanza para 1 día'
        : 'Alcanza para $dias días';
    // Con poca historia el cálculo es una idea nomás.
    return c.recienCargado ? '$texto (recién lo cargaste, es aproximado)' : texto;
  }
  // Un lunes temprano «0 esta semana» confunde: se dice lo de los 14 días.
  return c.vendidosSemana > 0
      ? 'Vendiste ${c.vendidosSemana} esta semana. Fijate si queda.'
      : 'Vendiste ${c.vendidos14} en 14 días. Fijate si queda.';
}
