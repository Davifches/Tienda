import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'estilo.dart';

enum TipoAviso { bien, atencion, error }

/// Muestra el aviso arriba. Reemplaza al que hubiera. Se va solo.
void avisar(
  BuildContext context,
  String titulo, {
  String? detalle,
  TipoAviso tipo = TipoAviso.bien,
  String? boton,
  VoidCallback? alTocarBoton,
  Key? claveBoton,
  Duration? duracion,
}) {
  final overlay = Navigator.of(context, rootNavigator: true).overlay;
  if (overlay == null) {
    throw FlutterError('avisar necesita un Navigator con overlay.');
  }
  _retirar();
  final puesto = _Puesto();
  final entrada = OverlayEntry(
    builder: (contexto) => _TarjetaAviso(
      titulo: titulo,
      detalle: detalle,
      tipo: tipo,
      boton: boton,
      alTocarBoton: alTocarBoton,
      claveBoton: claveBoton,
      duracion: duracion,
      alTerminar: () => _sacar(puesto),
    ),
  );
  puesto.entrada = entrada;
  _puesto = puesto;
  overlay.insert(entrada);
}

/// Saca el aviso que esté a la vista (si hay).
void quitarAviso(BuildContext context) {
  Navigator.of(context, rootNavigator: true);
  _retirar();
}

class _Puesto {
  late final OverlayEntry entrada;
  var activo = true;
}

_Puesto? _puesto;

void _sacar(_Puesto puesto) {
  if (!puesto.activo) return;
  puesto.activo = false;
  if (identical(_puesto, puesto)) _puesto = null;
  puesto.entrada.remove();
  puesto.entrada.dispose();
}

void _retirar() {
  final puesto = _puesto;
  if (puesto == null) return;
  _sacar(puesto);
}

class _Pinta {
  const _Pinta(this.fondo, this.tinta, this.icono, this.nombre);
  final Color fondo;
  final Color tinta;
  final IconData icono;
  final String nombre;
}

_Pinta _pinta(TipoAviso tipo) => switch (tipo) {
  TipoAviso.bien => const _Pinta(
    Estilo.cobrar,
    Colors.white,
    Icons.check_circle,
    'Listo',
  ),
  TipoAviso.atencion => const _Pinta(
    Estilo.cartelito,
    Estilo.textoOscuro,
    Icons.warning_amber_rounded,
    'Atención',
  ),
  TipoAviso.error => const _Pinta(
    Estilo.deuda,
    Colors.white,
    Icons.error,
    'No se anotó',
  ),
};

class _TarjetaAviso extends StatefulWidget {
  const _TarjetaAviso({
    required this.titulo,
    required this.detalle,
    required this.tipo,
    required this.boton,
    required this.alTocarBoton,
    required this.claveBoton,
    required this.duracion,
    required this.alTerminar,
  });

  final String titulo;
  final String? detalle;
  final TipoAviso tipo;
  final String? boton;
  final VoidCallback? alTocarBoton;
  final Key? claveBoton;
  final Duration? duracion;
  final VoidCallback alTerminar;

  @override
  State<_TarjetaAviso> createState() => _TarjetaAvisoState();
}

class _TarjetaAvisoState extends State<_TarjetaAviso>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entrada;
  late final Animation<Offset> _deslizar;
  final ScrollController _scroll = ScrollController();
  Timer? _reloj;
  var _ya = false;
  double? _y;

  @override
  void initState() {
    super.initState();
    _entrada = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _deslizar = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _entrada, curve: Curves.easeOutCubic));
    _entrada.forward();
    _reloj = Timer(
      widget.duracion ??
          (widget.boton == null
              ? const Duration(seconds: 4)
              : const Duration(seconds: 10)),
      _cerrar,
    );
  }

  void _cerrar() => _terminar();

  void _terminar({VoidCallback? despues}) {
    if (_ya) return;
    _ya = true;
    _reloj?.cancel();
    widget.alTerminar();
    despues?.call();
  }

  void _alSoltar(PointerUpEvent evento) {
    final inicio = _y;
    _y = null;
    if (inicio == null || _ya) return;
    final enTope = !_scroll.hasClients || _scroll.position.pixels <= 1;
    if (enTope && inicio - evento.position.dy >= 48) _cerrar();
  }

  @override
  void dispose() {
    _reloj?.cancel();
    _entrada.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pinta = _pinta(widget.tipo);
    final claro = pinta.tinta != Colors.white;
    final titulo = TextStyle(
      color: pinta.tinta,
      fontSize: 22,
      fontWeight: FontWeight.w800,
      height: 1.25,
    );
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.5,
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: SlideTransition(
              position: _deslizar,
              child: Material(
                color: pinta.fondo,
                elevation: 8,
                shadowColor: const Color(0x66000000),
                borderRadius: BorderRadius.circular(18),
                clipBehavior: Clip.antiAlias,
                child: Semantics(
                  liveRegion: true,
                  child: Listener(
                    behavior: HitTestBehavior.opaque,
                    onPointerDown: (evento) => _y = evento.position.dy,
                    onPointerUp: _alSoltar,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _cerrar,
                      child: SingleChildScrollView(
                        controller: _scroll,
                        primary: false,
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  pinta.icono,
                                  color: pinta.tinta,
                                  size: 32,
                                  semanticLabel: pinta.nombre,
                                  applyTextScaling: true,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(widget.titulo, style: titulo),
                                      if (widget.detalle != null) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          widget.detalle!,
                                          style: titulo.copyWith(
                                            fontSize: 20,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            if (widget.boton != null) ...[
                              const SizedBox(height: 12),
                              FilledButton(
                                key: widget.claveBoton,
                                style: FilledButton.styleFrom(
                                  backgroundColor: claro
                                      ? Estilo.textoOscuro
                                      : Colors.white,
                                  foregroundColor: claro
                                      ? Colors.white
                                      : Estilo.textoOscuro,
                                  minimumSize: const Size.fromHeight(
                                    Estilo.botonAlto,
                                  ),
                                  textStyle: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                onPressed: () =>
                                    _terminar(despues: widget.alTocarBoton),
                                child: Text(widget.boton!),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
