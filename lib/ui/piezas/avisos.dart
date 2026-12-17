import 'package:material_ui/material_ui.dart';

// PROVISIONAL: otro Grok está haciendo la pieza de verdad, con esta misma API.
enum TipoAviso { bien, atencion, error }

OverlayEntry? _actual;

void quitarAviso(BuildContext context) {
  _actual?.remove();
  _actual = null;
}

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
  quitarAviso(context);
  final entrada = OverlayEntry(
    builder: (c) => Align(
      alignment: Alignment.topCenter,
      child: SafeArea(
        child: Material(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(titulo),
              if (detalle != null) Text(detalle),
              if (boton != null)
                FilledButton(
                  key: claveBoton,
                  onPressed: () {
                    quitarAviso(c);
                    alTocarBoton?.call();
                  },
                  child: Text(boton),
                ),
            ],
          ),
        ),
      ),
    ),
  );
  _actual = entrada;
  Navigator.of(context, rootNavigator: true).overlay!.insert(entrada);
}
