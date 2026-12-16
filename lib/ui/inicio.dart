import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../datos/respaldo.dart';
import '../dinero/dinero.dart';
import 'caja_hoy.dart';
import 'cambiar_foto.dart';
import 'contar.dart';
import 'fiado.dart';
import 'gasto.dart';
import 'piezas/estilo.dart';
import 'mercaderia.dart';
import 'numeros.dart';
import 'productos.dart';
import 'proveedores.dart';
import 'repaso.dart';
import 'repaso_fotos.dart';
import 'restaurar.dart';
import 'vender.dart';
import 'venta_guardada.dart';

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
    required this.fotos,
    this.fotosListas = false,
  });
  final String fiado;
  final String caja;
  final String repaso;
  final String fotos;
  final bool fotosListas;

  static const cargando = _Avisos(
    fiado: '…',
    caja: '…',
    repaso: '…',
    fotos: '…',
  );
}

class _PantallaInicioState extends ConsumerState<PantallaInicio> {
  late Future<_Avisos> _avisos;

  /// Cuántos productos se ofrece contar esta semana. 0 = no se ofrece.
  var _porContar = 0;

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
    _leerPorContar();
  }

  /// Aparte de los avisos: si falla o tarda, el resto de Inicio no lo espera.
  Future<void> _leerPorContar() async {
    var n = 0;
    try {
      final est = ref.read(estadisticasProvider);
      n = (await est.contarCinco()).length;
      // Los primeros días espera a tener 5: contar uno solo porque fue la primera venta cansa.
      if (n > 0 && n < 5 && (await est.comoVa(semana: true)).pocosDias) n = 0;
    } catch (_) {
      // Es solo un ofrecimiento: sin él, Inicio sirve igual.
    }
    if (mounted && n != _porContar) setState(() => _porContar = n);
  }

  Future<void> _ahoraNo() async {
    setState(() => _porContar = 0);
    await ref.read(estadisticasProvider).ahoraNoContarCinco();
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
    final fotos = await ref.read(fotosProvider).avance();
    return _Avisos(
      fiado: deuda > 0 ? 'Me deben ${textoDesdeCentavos(deuda)}' : 'Nadie debe',
      caja: caja == null ? 'Sin contar' : textoDesdeCentavos(caja),
      repaso: '${avance.confirmados} de ${avance.total} listos',
      // Sin nada por repasar deja de llamar la atención.
      fotos: fotos.terminado ? 'Todo listo' : fotos.texto,
      fotosListas: fotos.terminado,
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
    final enCurso = ref.watch(ventaProvider);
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
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        enCurso.vacia
                            ? 'Vender'
                            : 'Seguir la venta · ${textoDesdeCentavos(enCurso.total())}',
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w800,
                        ),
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
                      () => _ir(const PantallaMercaderia()),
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
                  _tarjeta(
                    'Productos',
                    'Foto, precio, cantidad',
                    Icons.inventory_2,
                    Estilo.azul,
                    () => _ir(const PantallaProductos()),
                    key: const Key('ir_productos'),
                  ),
                  const SizedBox(height: 12),
                  _par(
                    _tarjeta(
                      'Repasar precios',
                      a.repaso,
                      Icons.sell,
                      Estilo.azul,
                      () => _ir(const PantallaRepaso()),
                      key: const Key('ir_repaso'),
                    ),
                    RecuperarFoto(
                      alGuardar: _recargar,
                      child: _tarjeta(
                        'Repasar fotos',
                        a.fotos,
                        Icons.photo_camera,
                        a.fotosListas ? Colors.grey : Estilo.azul,
                        () => _ir(const PantallaRepasoFotos()),
                        key: const Key('ir_repaso_fotos'),
                      ),
                    ),
                  ),
                  // Abajo de los botones de siempre: cuando aparece no corre ninguno de lugar.
                  if (_porContar > 0) ...[
                    const SizedBox(height: 12),
                    _ofrecerContar(),
                  ],
                  const SizedBox(height: 16),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            key: const Key('ir_numeros'),
                            style: botonGrande(
                              Colors.white,
                              Estilo.azul,
                              letra: 20,
                            ),
                            onPressed: () => _ir(const PantallaNumeros()),
                            icon: const Icon(Icons.bar_chart, size: 28),
                            label: const Text(
                              'Cómo va',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton(
                            key: const Key('ir_guardar'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Estilo.azul,
                              minimumSize: const Size.fromHeight(64),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 12,
                              ),
                              side: const BorderSide(
                                color: Estilo.azul,
                                width: 2,
                              ),
                              textStyle: const TextStyle(
                                fontSize: 20,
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
                        ),
                      ],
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

  Widget _ofrecerContar() => Container(
    key: const Key('ofrecer_contar'),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _porContar == 1
              ? '¿Contamos 1 producto?'
              : '¿Contamos $_porContar productos?',
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: Estilo.azul,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Los que más vendés. Una vez por semana.',
          style: TextStyle(fontSize: 18, height: 1.2),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: FilledButton(
                key: const Key('inicio_contar'),
                style: botonGrande(Estilo.azul, Colors.white, letra: 20),
                onPressed: () => _ir(const PantallaContar()),
                child: const Text('Contar', textAlign: TextAlign.center),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton(
                key: const Key('inicio_ahora_no'),
                style: botonGrande(Estilo.fondo, Estilo.azul, letra: 20),
                onPressed: _ahoraNo,
                child: const Text('Ahora no', textAlign: TextAlign.center),
              ),
            ),
          ],
        ),
      ],
    ),
  );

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
