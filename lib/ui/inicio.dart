import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../datos/respaldo.dart';
import '../dinero/dinero.dart';
import 'caja_hoy.dart';
import 'fiado.dart';
import 'gasto.dart';
import 'piezas/estilo.dart';
import 'productos.dart';
import 'proveedores.dart';
import 'restaurar.dart';
import 'vender.dart';

/// Inicio: Vender al doble, el resto a la vista. Restaurar queda junto a Guardar copia.
class PantallaInicio extends ConsumerStatefulWidget {
  const PantallaInicio({super.key});

  @override
  ConsumerState<PantallaInicio> createState() => _PantallaInicioState();
}

class _Avisos {
  const _Avisos({
    required this.fiado,
    required this.caja,
    required this.repaso,
  });
  final String fiado;
  final String caja;
  final String repaso;

  static const cargando = _Avisos(fiado: '…', caja: '…', repaso: '…');
}

class _PantallaInicioState extends ConsumerState<PantallaInicio> {
  late Future<_Avisos> _avisos;

  @override
  void initState() {
    super.initState();
    _avisos = Future<_Avisos>.value(_Avisos.cargando);
    WidgetsBinding.instance.addPostFrameCallback((_) => _recargar());
  }

  void _recargar() {
    if (!mounted) return;
    setState(() {
      _avisos = _leer();
    });
  }

  Future<_Avisos> _leer() async {
    final libro = ref.read(libroProvider);
    final saldos = await libro.saldosClientes();
    final deuda = saldos.fold<int>(
      0,
      (s, c) => s + (c.saldoCentavos > 0 ? c.saldoCentavos : 0),
    );
    final caja = await libro.cajaEsperada();
    final avance = await libro.avanceRepaso();
    return _Avisos(
      fiado: deuda > 0 ? 'Me deben ${textoDesdeCentavos(deuda)}' : 'Nadie debe',
      caja: caja == null ? 'Sin contar' : textoDesdeCentavos(caja),
      repaso: '${avance.confirmados} de ${avance.total} listos',
    );
  }

  Future<void> _respaldar() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final carpeta = await getApplicationDocumentsDirectory();
      final archivo = await exportarRespaldo(
        ref.read(baseDatosProvider),
        carpeta,
      );
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(archivo.path)],
          text: 'Respaldo de la tienda',
        ),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'No se pudo guardar la copia: $e',
            style: const TextStyle(fontSize: 20),
          ),
        ),
      );
    }
  }

  Future<void> _ir(Widget pantalla) async {
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => pantalla));
    _recargar();
  }

  void _falta(String clase) {
    // Cuando existan, reemplazar por: ir(const PantallaRepaso()) y ir(const PantallaMercaderia()).
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Falta $clase. La arma el otro encargo.',
          style: const TextStyle(fontSize: 20),
        ),
      ),
    );
  }

  String _fecha() {
    const dias = [
      'lunes',
      'martes',
      'miércoles',
      'jueves',
      'viernes',
      'sábado',
      'domingo',
    ];
    final f = DateTime.fromMillisecondsSinceEpoch(ref.watch(relojProvider)());
    return '${dias[f.weekday - 1]} ${f.day}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Estilo.fondo,
      body: SafeArea(
        child: FutureBuilder<_Avisos>(
          future: _avisos,
          builder: (context, snap) {
            final a = snap.data ?? _Avisos.cargando;
            // Columna entera (no ListView perezosa): son pocos botones y todos tienen que existir.
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Mi tienda',
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                            color: Estilo.azul,
                          ),
                        ),
                      ),
                      Text(
                        _fecha(),
                        style: const TextStyle(
                          fontSize: 18,
                          color: Estilo.textoOscuro,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    key: const Key('ir_vender'),
                    style: FilledButton.styleFrom(
                      backgroundColor: Estilo.azul,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(120),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () => _ir(const PantallaVender()),
                    child: const Text(
                      'Vender',
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _par(
                    _tarjeta(
                      'Fiado',
                      a.fiado,
                      Icons.person,
                      Estilo.deuda,
                      () => _ir(const PantallaFiado()),
                      key: const Key('ir_fiado'),
                    ),
                    _tarjeta(
                      'Caja de hoy',
                      a.caja,
                      Icons.account_balance_wallet,
                      Estilo.azul,
                      () => _ir(const PantallaCajaHoy()),
                      key: const Key('ir_caja'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _par(
                    _tarjeta(
                      'Llegó mercadería',
                      'Anotar compra',
                      Icons.local_shipping,
                      Estilo.azul,
                      () => _falta('PantallaMercaderia'),
                      key: const Key('ir_mercaderia'),
                    ),
                    _tarjeta(
                      'Gasté',
                      'Luz, bolsas, pasaje',
                      Icons.south,
                      Estilo.azul,
                      () async {
                        final nota = await Navigator.of(context).push<String>(
                          MaterialPageRoute<String>(
                            builder: (_) => const PantallaGasto(),
                          ),
                        );
                        if (!context.mounted || nota == null) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Anotado: $nota',
                              style: const TextStyle(fontSize: 20),
                            ),
                          ),
                        );
                        _recargar();
                      },
                      key: const Key('ir_gaste'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _par(
                    _tarjeta(
                      'Productos',
                      'Foto, precio, cantidad',
                      Icons.inventory_2,
                      Estilo.azul,
                      () => _ir(const PantallaProductos()),
                      key: const Key('ir_productos'),
                    ),
                    _tarjeta(
                      'Repasar precios',
                      a.repaso,
                      Icons.sell,
                      Estilo.azul,
                      () => _falta('PantallaRepaso'),
                      key: const Key('ir_repaso'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    key: const Key('ir_guardar'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Estilo.azul,
                      minimumSize: const Size.fromHeight(Estilo.botonAlto),
                      side: const BorderSide(color: Estilo.azul, width: 2),
                      textStyle: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: _respaldar,
                    child: const Text(
                      'Guardar copia',
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton(
                    key: const Key('ir_restaurar'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Estilo.azul,
                      minimumSize: const Size.fromHeight(Estilo.botonAlto),
                      side: const BorderSide(color: Estilo.azul, width: 2),
                      textStyle: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () => _ir(const PantallaRestaurar()),
                    child: const Text(
                      'Restaurar una copia',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _par(Widget a, Widget b) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(child: a),
      const SizedBox(width: 12),
      Expanded(child: b),
    ],
  );

  Widget _tarjeta(
    String titulo,
    String sub,
    IconData icono,
    Color colorIcono,
    VoidCallback onTap, {
    Key? key,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        key: key,
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 132),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icono, size: 36, color: colorIcono),
                const SizedBox(height: 10),
                Text(
                  titulo,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Estilo.azul,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  sub,
                  style: TextStyle(
                    fontSize: 18,
                    height: 1.15,
                    color: colorIcono == Estilo.deuda
                        ? Estilo.deuda
                        : Estilo.textoOscuro,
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
