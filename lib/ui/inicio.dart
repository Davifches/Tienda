import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../datos/estadisticas.dart';
import '../datos/libro.dart';
import '../dinero/dinero.dart';
import 'caja_hoy.dart';
import 'cambiar_foto.dart';
import 'contar.dart';
import 'copia.dart';
import 'fiado.dart';
import 'gasto.dart';
import 'piezas/ayuda.dart';
import 'piezas/aviso_caja.dart';
import 'piezas/avisos.dart';
import 'piezas/estado_tienda.dart';
import 'piezas/estilo.dart';
import 'piezas/paso_caja.dart';
import 'plata_caja.dart';
import 'mercaderia.dart';
import 'numeros.dart';
import 'productos.dart';
import 'proveedores.dart';
import 'repaso.dart';
import 'repaso_fotos.dart';
import 'restaurar.dart';
import 'vender.dart';
import 'venta_guardada.dart';

/// Inicio: Vender al doble, el resto a la vista. Lo de vez en cuando va abajo.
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

  /// NULL hasta que se pudo leer. No anota nada: solo muestra.
  int? _hoyCentavos;
  var _hoyListo = false;
  String? _fraseTienda;
  Color _fondoTienda = Estilo.cartelito;
  Color _tintaTienda = Estilo.textoOscuro;
  int? _afueraDesde;
  String? _avisoCaja;

  ConsejoConteo? _consejo;

  /// Cambia en cada lectura, para que la tarjeta de la caja también se lea de nuevo.
  var _vuelta = 0;
  late final AppLifecycleListener _alVolver;

  @override
  void initState() {
    super.initState();
    // La app queda abierta de un día para otro: al volver, todo se lee de nuevo.
    _alVolver = AppLifecycleListener(onResume: _recargar);
    _avisos = Future<_Avisos>.value(_Avisos.cargando);
    WidgetsBinding.instance.addPostFrameCallback((_) => _recargar());
  }

  @override
  void dispose() {
    _alVolver.dispose();
    super.dispose();
  }

  void _recargar() {
    if (!mounted) return;
    setState(() {
      _vuelta++;
      _avisos = _leer();
    });
    _leerHoy();
    _leerConsejo();
    _leerEstado();
  }

  Future<void> _leerEstado() async {
    try {
      final libro = ref.read(libroProvider);
      final estado = await libro.cajaDelDia();
      String? aviso;
      if (estado.tocaCerrar) {
        final esperada = await libro.cajaEsperada();
        final cajon = await libro.cajonEstimado();
        aviso = avisoDeCaja(esperada, cajon);
      }
      if (!mounted) return;
      final (fondo, tinta) = coloresEstadoTienda(estado);
      setState(() {
        _fraseTienda = fraseEstadoTienda(estado);
        _fondoTienda = fondo;
        _tintaTienda = tinta;
        _afueraDesde = estado.afueraDesde;
        _avisoCaja = aviso;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _fraseTienda = null;
          _avisoCaja = null;
          _afueraDesde = null;
        });
      }
    }
  }

  Future<void> _volvi() async {
    try {
      await ref.read(libroProvider).registrarPausa(salio: false);
    } catch (_) {
      if (mounted) avisar(context, 'No se anotó. Probá otra vez.', tipo: TipoAviso.error);
      return;
    }
    _recargar();
  }

  Future<void> _leerHoy() async {
    try {
      final filas = await ref.read(estadisticasProvider).vendidoEn(Periodo.dia);
      final total = filas.fold<int>(0, (s, f) => s + f.centavos);
      if (!mounted) return;
      setState(() {
        _hoyListo = true;
        _hoyCentavos = total;
      });
    } catch (_) {
      if (mounted) setState(() => _hoyListo = false);
    }
  }

  Future<void> _leerConsejo() async {
    try {
      final c = await ref.read(estadisticasProvider).consejoDeConteo();
      if (!mounted) return;
      setState(() => _consejo = c);
    } catch (_) {
      if (mounted) setState(() => _consejo = null);
    }
  }

  Future<void> _despues() async {
    final c = _consejo;
    if (c == null) return;
    await ref.read(estadisticasProvider).despuesContar(c.producto.id);
    if (mounted) await _leerConsejo();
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
      caja: caja == null ? 'Todavía no la contaste' : textoDesdeCentavos(caja),
      repaso: '${avance.confirmados} de ${avance.total} listos',
      fotos: fotos.terminado ? 'Todo listo' : fotos.texto,
      fotosListas: fotos.terminado,
    );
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
    oirAvisoVenta(ref, context);
    final enCurso = ref.watch(ventaProvider);
    return Scaffold(
      backgroundColor: Estilo.fondo,
      body: SafeArea(
        child: FutureBuilder<_Avisos>(
          future: _avisos,
          builder: (context, snap) {
            final a = snap.data ?? _Avisos.cargando;
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Align(
                    alignment: Alignment.centerRight,
                    child: BotonAyuda(Ayuda.inicio),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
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
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          _fecha(),
                          textAlign: TextAlign.end,
                          style: const TextStyle(
                            fontSize: 18,
                            color: Estilo.textoOscuro,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_fraseTienda != null) ...[
                    const SizedBox(height: 8),
                    FranjaEstadoTienda(
                      key: const Key('estado_tienda'),
                      texto: _fraseTienda!,
                      fondo: _fondoTienda,
                      tinta: _tintaTienda,
                      alTocar: () => _ir(const PantallaCajaHoy()),
                      accion: _afueraDesde == null ? null : 'Ya volví',
                      claveAccion: const Key('ya_volvi'),
                      alAccion: _volvi,
                    ),
                  ],
                  if (_avisoCaja != null) ...[
                    const SizedBox(height: 8),
                    GestureDetector(
                      key: const Key('aviso_caja'),
                      onTap: () => _ir(const PantallaCajaHoy()),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: altoConLetra(context, Estilo.botonAlto),
                        ),
                        child: AvisoCaja(texto: _avisoCaja!),
                      ),
                    ),
                  ],
                  if (_hoyListo) ...[
                    const SizedBox(height: 6),
                    Text(
                      _hoyCentavos == null || _hoyCentavos == 0
                          ? 'Hoy todavía no vendiste'
                          : 'Hoy vendiste ${textoDesdeCentavos(_hoyCentavos!)}',
                      key: const Key('hoy_vendiste'),
                      style: const TextStyle(
                        fontSize: 20,
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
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
                    child: Text(
                      enCurso.vacia
                          ? 'Vender'
                          : 'Seguir la venta · ${textoDesdeCentavos(enCurso.total())}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  TarjetaPasoCaja(
                    key: ValueKey('paso_caja_$_vuelta'),
                    alVolver: _recargar,
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    key: const Key('poner_sacar'),
                    style: botonGrande(Colors.white, Estilo.azul, letra: 22).copyWith(
                      side: const WidgetStatePropertyAll(
                        BorderSide(color: Estilo.azul, width: 2),
                      ),
                    ),
                    onPressed: () => _ir(const PantallaPlataCaja()),
                    child: const Text(
                      'Poner o sacar plata',
                      textAlign: TextAlign.center,
                    ),
                  ),
                  if (_consejo != null) ...[
                    const SizedBox(height: 12),
                    _consejoTarjeta(_consejo!),
                  ],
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
                        avisar(context, 'Anotado: $nota');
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
                  _tarjeta(
                    'Cómo va',
                    'Lo que vendiste',
                    Icons.bar_chart,
                    Estilo.azul,
                    () => _ir(const PantallaNumeros()),
                    key: const Key('ir_numeros'),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Cuando tengas un rato',
                    key: Key('cuando_tengas'),
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Estilo.azul,
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    key: const Key('ir_repasar_cantidades'),
                    style: botonGrande(Colors.white, Estilo.azul, letra: 20),
                    onPressed: () => _ir(const PantallaContar()),
                    child: const Text(
                      'Repasar cantidades',
                      textAlign: TextAlign.center,
                    ),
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
                  const SizedBox(height: 12),
                  const BotonGuardarCopia(),
                  const SizedBox(height: 8),
                  const AvisoUltimaCopia(),
                  const SizedBox(height: 10),
                  const BotonExcelDelMes(),
                  const SizedBox(height: 10),
                  OutlinedButton(
                    key: const Key('ir_restaurar'),
                    style: estiloContorno,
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

  Widget _consejoTarjeta(ConsejoConteo c) => Container(
    key: const Key('consejo_inicio'),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          fraseConteo(c),
          style: const TextStyle(
            fontSize: 22,
            height: 1.25,
            fontWeight: FontWeight.w800,
            color: Estilo.azul,
          ),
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
                key: const Key('inicio_despues'),
                style: botonGrande(Estilo.fondo, Estilo.azul, letra: 20),
                onPressed: _despues,
                child: const Text('Después', textAlign: TextAlign.center),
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
