import 'package:drift/drift.dart';

import 'libro.dart';

/// Cómo quedó cada venta: con billetes, en QR o fiada.
enum ComoPago { billetes, qr, fiado }

/// Un producto (o un monto suelto) dentro de una venta del historial.
class RenglonHistorial {
  RenglonHistorial({
    required this.producto,
    required this.cantidad,
    required this.montoCentavos,
    required this.anulado,
    required this.suelto,
  });

  /// NULL en un cobro de fiado: no tiene producto.
  final String? producto;
  final int? cantidad;
  final int montoCentavos;
  final bool anulado;

  /// true = «Monto suelto» (producto reservado «Varios»).
  final bool suelto;
}

/// Una venta entera, o un cobro de fiado, como se ve en el historial.
class VentaHistorial {
  VentaHistorial({
    required this.clave,
    required this.movimientoId,
    required this.grupoId,
    required this.fecha,
    required this.como,
    required this.esCobro,
    required this.renglones,
    this.cliente,
    this.motivo,
  });

  /// Única en la lista: el grupo, o el movimiento si no tiene grupo.
  final String clave;
  final String movimientoId;

  /// NULL = movimiento suelto, sin grupo (ventas viejas, cobros): se anula por su id.
  final String? grupoId;
  final int fecha;
  final ComoPago como;

  /// true = un cliente pagó lo que debía. Entra plata, pero no es una venta nueva.
  final bool esCobro;
  final List<RenglonHistorial> renglones;
  final String? cliente;

  /// Por qué se anuló (si se anuló).
  final String? motivo;

  bool get anulada => renglones.every((r) => r.anulado);

  /// Lo que vale hoy: sin los renglones anulados. Una venta anulada vale 0.
  int get totalCentavos => _sumar(renglones.where((r) => !r.anulado));

  /// Lo que se ve escrito: en una anulada, lo que valía (va tachado).
  int get montoVisible => anulada ? _sumar(renglones) : totalCentavos;

  static int _sumar(Iterable<RenglonHistorial> r) =>
      r.fold<int>(0, (s, x) => s + x.montoCentavos);
}

/// Las ventas de un período y sus totales. Se calcula de los movimientos: no se guarda nada (regla 6).
class Historial {
  Historial(this.ventas);

  /// De la más nueva a la más vieja.
  final List<VentaHistorial> ventas;

  /// Todo lo vendido, se haya pagado como se haya pagado. Los cobros no son ventas nuevas.
  int get vendido => _sumar(ventas.where((v) => !v.esCobro));

  /// Fiado cobrado: ya está dentro de los totales de billetes y de QR.
  int get cobrado => _sumar(ventas.where((v) => v.esCobro));

  /// Lo que entró en billetes o en QR (ventas y cobros), o lo que se fio.
  int total(ComoPago como) => _sumar(de(como));

  List<VentaHistorial> de(ComoPago? como) =>
      como == null ? ventas : ventas.where((v) => v.como == como).toList();

  static int _sumar(Iterable<VentaHistorial> v) =>
      v.fold<int>(0, (s, x) => s + x.totalCentavos);
}

/// Lecturas del historial de ventas. Solo lee: para anular están [Libro.anular] y [Libro.anularGrupo].
extension HistorialDelLibro on Libro {
  // Ventas, fiados y cobros. Compras, gastos y lo sacado para la casa no son ventas.
  // Las fechas dudosas (regla 8) quedan fuera, igual que en la caja.
  static const _filtro =
      "m.tipo IN ('venta', 'fiado', 'cobro') AND m.revisar_fecha = 0";

  /// Ventas y cobros entre [desde] (incluido) y [hasta] (excluido), también las anuladas.
  Future<Historial> historialEntre(int desde, int hasta) async {
    final filas = await db
        .customSelect(
          'SELECT m.id, m.tipo, m.fecha, m.grupo_id, m.monto_centavos, m.cantidad, '
          'p.nombre AS producto, p.codigo_origen AS codigo, c.nombre AS cuenta, '
          'a.id IS NOT NULL AS anulado, a.motivo AS motivo, '
          'm.id IN (SELECT id FROM movimientos_qr) AS en_qr '
          'FROM movimientos m LEFT JOIN productos p ON p.id = m.producto_id '
          'LEFT JOIN cuentas c ON c.id = m.cuenta_id '
          'LEFT JOIN movimientos a ON a.anula_id = m.id '
          'WHERE $_filtro AND m.fecha >= ? AND m.fecha < ? '
          'ORDER BY m.fecha DESC, m.creado_en DESC, m.rowid DESC',
          variables: [Variable.withInt(desde), Variable.withInt(hasta)],
          readsFrom: {db.movimientos, db.productos, db.cuentas, db.formasPago},
        )
        .get();
    // Un grupo es una sola venta. El mapa respeta el orden: queda donde está su renglón más nuevo.
    final grupos = <String, List<QueryRow>>{};
    for (final f in filas) {
      final clave = f.read<String?>('grupo_id') ?? f.read<String>('id');
      (grupos[clave] ??= []).add(f);
    }
    return Historial([
      for (final g in grupos.entries) _venta(g.key, g.value),
    ]);
  }

  VentaHistorial _venta(String clave, List<QueryRow> filas) {
    final f = filas.first;
    final tipo = f.read<String>('tipo');
    return VentaHistorial(
      clave: clave,
      movimientoId: f.read<String>('id'),
      grupoId: f.read<String?>('grupo_id'),
      fecha: f.read<int>('fecha'),
      como: tipo == 'fiado'
          ? ComoPago.fiado
          : f.read<int>('en_qr') == 1
          ? ComoPago.qr
          : ComoPago.billetes,
      esCobro: tipo == 'cobro',
      cliente: f.read<String?>('cuenta'),
      motivo: filas
          .map((r) => r.read<String?>('motivo'))
          .firstWhere((m) => m != null, orElse: () => null),
      renglones: [
        // Se leen del más nuevo al más viejo; adentro de la venta, en el orden en que se anotaron.
        for (final r in filas.reversed)
          RenglonHistorial(
            producto: r.read<String?>('producto'),
            cantidad: r.read<int?>('cantidad'),
            montoCentavos: r.read<int>('monto_centavos'),
            anulado: r.read<int>('anulado') == 1,
            suelto: r.read<String?>('codigo') == codigoVarios,
          ),
      ],
    );
  }

  /// Fecha de la última venta o cobro anterior a [momento], o NULL si no hay: para saltar los días vacíos.
  Future<int?> ventaAntesDe(int momento) => _borde('max', '<', momento);

  /// Fecha de la primera venta o cobro desde [momento] (incluido), o NULL si no hay.
  Future<int?> ventaDesde(int momento) => _borde('min', '>=', momento);

  Future<int?> _borde(String cual, String signo, int momento) async {
    final f = await db
        .customSelect(
          'SELECT $cual(m.fecha) AS fecha FROM movimientos m '
          'WHERE $_filtro AND m.fecha $signo ?',
          variables: [Variable.withInt(momento)],
          readsFrom: {db.movimientos},
        )
        .getSingle();
    return f.read<int?>('fecha');
  }
}
