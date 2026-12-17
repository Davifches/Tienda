import 'dart:io';

import 'package:drift/drift.dart' show Variable;

import 'estadisticas.dart';
import 'libro.dart';
import 'xlsx.dart';

// El Excel de un mes: una copia para leer. Las cuentas salen siempre de la base del teléfono,
// con las mismas reglas que «Cómo va» y el historial: lo anulado no suma; el fiado con fecha
// dudosa y la «Deuda de antes» no son ventas; «Para la casa» no es venta; el cobro tampoco.

String _dos(int n) => n.toString().padLeft(2, '0');
String _dia(DateTime d) => '${_dos(d.day)}/${_dos(d.month)}/${d.year}';
DateTime _fecha(int ms) => DateTime.fromMillisecondsSinceEpoch(ms);

/// «Varios» es el nombre interno de «Otra cosa».
String _producto(String nombre, String? codigo) =>
    codigo == codigoVarios ? 'Otra cosa' : nombre;

/// Vendido (billetes, QR, fiado) y cobrado de un tramo, en centavos.
class _Suma {
  int billetes = 0, qr = 0, fiado = 0, cobrado = 0;
  int get vendido => billetes + qr + fiado;

  void sumar(VentaHistorial v) {
    if (v.anulada) return;
    if (v.esCobro) {
      cobrado += v.totalCentavos;
    } else if (!v.deudaDeAntes) {
      switch (v.forma) {
        case 'qr':
          qr += v.totalCentavos;
        case 'fiado':
          fiado += v.totalCentavos;
        default:
          billetes += v.totalCentavos;
      }
    }
  }

  bool get vacia => vendido == 0 && cobrado == 0;

  List<Object> fila(String nombre) => [
    nombre,
    Plata(vendido),
    Plata(billetes),
    Plata(qr),
    Plata(fiado),
    Plata(cobrado),
  ];
}

Hoja _porTramo(
  String nombre,
  String titulo,
  List<VentaHistorial> ventas,
  String Function(DateTime) tramo,
) {
  final sumas = <String, _Suma>{};
  final total = _Suma();
  // El historial viene de la más nueva a la más vieja: acá va al derecho.
  for (final v in ventas.reversed) {
    (sumas[tramo(_fecha(v.fecha))] ??= _Suma()).sumar(v);
    total.sumar(v);
  }
  return Hoja(
    nombre,
    [20, 16, 18, 14, 14, 20],
    [
      [
        titulo,
        'Vendido (Bs)',
        'En billetes (Bs)',
        'Por QR (Bs)',
        'Fiado (Bs)',
        'Me pagaron fiado (Bs)',
      ],
      for (final e in sumas.entries)
        if (!e.value.vacia) e.value.fila(e.key),
      total.fila('Total'),
    ],
  );
}

Future<Hoja> _productos(Estadisticas est, int desde, int hasta) async {
  final filas = await est.db
      .customSelect(
        'SELECT p.id, p.nombre, p.codigo_origen, '
        "sum(CASE WHEN v.tipo <> 'consumo_propio' THEN v.cantidad ELSE 0 END) AS unidades, "
        "sum(CASE WHEN v.tipo <> 'consumo_propio' THEN v.monto_centavos ELSE 0 END) AS plata, "
        "sum(CASE WHEN v.tipo = 'consumo_propio' THEN v.cantidad ELSE 0 END) AS casa "
        'FROM movimientos_vigentes v JOIN movimientos m ON m.id = v.id '
        'JOIN productos p ON p.id = v.producto_id '
        "WHERE v.tipo IN ('venta', 'fiado', 'consumo_propio') AND m.revisar_fecha = 0 "
        "AND coalesce(m.nota, '') <> ? AND coalesce(m.nota, '') NOT LIKE '$notaDelCuaderno%' AND v.fecha >= ? AND v.fecha < ? "
        'GROUP BY p.id ORDER BY plata DESC, unidades DESC, lower(p.nombre)',
        variables: [
          Variable.withString(notaDeudaDeAntes),
          Variable.withInt(desde),
          Variable.withInt(hasta),
        ],
      )
      .get();
  // Lo nuevo (estante, precio, forma de pago, primera y última venta) sale de «vendidoEntre»,
  // la misma cuenta que usa la pantalla. «Otra cosa» no tiene id ahí: se une por su código.
  final productos = {
    for (final p in await est.libro.buscarProductos('')) p.id: p,
  };
  final vendido = {
    for (final v in await est.vendidoEntre(desde, hasta))
      v.productoId ?? codigoVarios: v,
  };
  String hora(int ms) {
    final d = _fecha(ms);
    return '${_dia(d)} ${_dos(d.hour)}:${_dos(d.minute)}';
  }

  var unidades = 0, plata = 0, casa = 0, bill = 0, qr = 0, fiado = 0;
  final lineas = <List<Object>>[];
  for (final f in filas) {
    final id = f.read<String>('id');
    final v =
        vendido[f.read<String?>('codigo_origen') == codigoVarios
            ? codigoVarios
            : id];
    final ficha = productos[id];
    bill += v?.billetesCentavos ?? 0;
    qr += v?.qrCentavos ?? 0;
    fiado += v?.fiadoCentavos ?? 0;
    final u = f.read<int>('unidades'),
        p = f.read<int>('plata'),
        c = f.read<int>('casa');
    unidades += u;
    plata += p;
    casa += c;
    lineas.add([
      _producto(f.read<String>('nombre'), f.read<String?>('codigo_origen')),
      u,
      Plata(p),
      c,
      ficha?.estante ?? '',
      if (ficha?.precioVenta case final precio?) Plata(precio) else '',
      Plata(v?.billetesCentavos ?? 0),
      Plata(v?.qrCentavos ?? 0),
      Plata(v?.fiadoCentavos ?? 0),
      v == null ? '' : hora(v.primeraFecha),
      v == null ? '' : hora(v.ultimaFecha),
    ]);
  }
  return Hoja(
    'Productos',
    [34, 20, 14, 24, 16, 16, 18, 14, 14, 18, 18],
    [
      [
        'Producto',
        'Unidades vendidas',
        'Sumó (Bs)',
        'Para la casa (unidades)',
        'Estante',
        'Precio actual (Bs)',
        'En billetes (Bs)',
        'Por QR (Bs)',
        'Fiado (Bs)',
        'Primera venta del mes',
        'Última venta del mes',
      ],
      ...lineas,
      [
        'Total',
        unidades,
        Plata(plata),
        casa,
        '',
        '',
        Plata(bill),
        Plata(qr),
        Plata(fiado),
        '',
        '',
      ],
    ],
  );
}

/// Un renglón por día y producto, con la misma cuenta que «Productos» (vendidoEntre día por día).
Future<Hoja> _vendidoPorDia(Estadisticas est, int anio, int mes) async {
  final ultimo = DateTime(anio, mes + 1, 0).day;
  var cant = 0, total = 0, bill = 0, qr = 0, fiado = 0;
  final lineas = <List<Object>>[];
  for (var d = 1; d <= ultimo; d++) {
    final desde = DateTime(anio, mes, d).millisecondsSinceEpoch;
    final hasta = DateTime(anio, mes, d + 1).millisecondsSinceEpoch;
    for (final v in await est.vendidoEntre(desde, hasta)) {
      cant += v.cantidad;
      total += v.centavos;
      bill += v.billetesCentavos;
      qr += v.qrCentavos;
      fiado += v.fiadoCentavos;
      lineas.add([
        _dia(DateTime(anio, mes, d)),
        v.productoId == null ? 'Otra cosa' : v.nombre,
        v.cantidad,
        Plata(v.centavos),
        Plata(v.billetesCentavos),
        Plata(v.qrCentavos),
        Plata(v.fiadoCentavos),
      ]);
    }
  }
  return Hoja(
    'Vendido por día',
    [12, 34, 10, 14, 16, 12, 12],
    [
      [
        'Día',
        'Producto',
        'Cantidad',
        'Total (Bs)',
        'En billetes (Bs)',
        'Por QR (Bs)',
        'Fiado (Bs)',
      ],
      ...lineas,
      ['Total', '', cant, Plata(total), Plata(bill), Plata(qr), Plata(fiado)],
    ],
  );
}

/// Un renglón por conteo de caja: solo lo que ella contó. Sin conteo por billete, esas celdas quedan vacías.
Future<Hoja> _caja(Estadisticas est, int desde, int hasta) async {
  String plataTexto(int c) => Plata(c).numero;
  final lineas = <List<Object>>[];
  for (final c in await est.libro.conteosCajaEntre(desde, hasta)) {
    final d = _fecha(c.fecha);
    final dif = c.diferencia;
    lineas.add([
      '${_dia(d)} ${_dos(d.hour)}:${_dos(d.minute)}',
      switch (c.momento) {
        MomentoCaja.abrir => 'Abrir',
        MomentoCaja.cerrar => 'Cerrar',
        MomentoCaja.otro => 'Otro conteo',
        null => 'Sin anotar',
      },
      Plata(c.centavos),
      if (c.deberiaHaber case final debe?) Plata(debe) else '',
      if (dif != null) Plata(dif) else '',
      dif == null ? '' : (dif < 0 ? 'Falta' : (dif > 0 ? 'Sobra' : 'Cuadra')),
      for (final den in denominacionesCentavos)
        c.billetes.isEmpty ? '' : (c.billetes[den] ?? 0),
    ]);
  }
  return Hoja(
    'Caja',
    [18, 14, 14, 18, 16, 12, ...denominacionesCentavos.map((_) => 12)],
    [
      [
        'Fecha y hora',
        'Momento',
        'Contado (Bs)',
        'Debería haber (Bs)',
        'Diferencia (Bs)',
        'Resultado',
        for (final den in denominacionesCentavos)
          '${den >= 1000 ? 'Billetes' : 'Monedas'} de ${plataTexto(den).replaceAll(RegExp(r'\.00$'), '')}',
      ],
      ...lineas,
    ],
  );
}

Future<Hoja> _fiado(Estadisticas est, int hasta) async {
  // Misma cuenta que el saldo de cada cliente, cortada al final del mes.
  final filas = await est.db
      .customSelect(
        'SELECT cuenta_id AS id, sum(CASE '
        "WHEN tipo IN ('fiado', 'consumo_propio') THEN monto_centavos "
        "WHEN tipo = 'cobro' THEN -monto_centavos ELSE 0 END) AS saldo "
        'FROM movimientos_vigentes WHERE cuenta_id IS NOT NULL AND (fecha IS NULL OR fecha < ?) '
        'GROUP BY cuenta_id',
        variables: [Variable.withInt(hasta)],
      )
      .get();
  final alCierre = {
    for (final f in filas) f.read<String>('id'): f.read<int>('saldo'),
  };
  var cierre = 0, hoy = 0;
  final lineas = <List<Object>>[];
  for (final s in await est.libro.saldosClientes()) {
    final antes = alCierre[s.cuenta.id] ?? 0;
    if (antes == 0 && s.saldoCentavos == 0) continue;
    // Igual que «Me deben» de Inicio: un saldo a favor no resta a lo que deben otros.
    if (antes > 0) cierre += antes;
    if (s.saldoCentavos > 0) hoy += s.saldoCentavos;
    lineas.add([s.cuenta.nombre, Plata(antes), Plata(s.saldoCentavos)]);
  }
  return Hoja(
    'Fiado',
    [30, 32, 18],
    [
      ['Quién', 'Debía al cerrar el mes (Bs)', 'Debe hoy (Bs)'],
      ...lineas,
      ['Total', Plata(cierre), Plata(hoy)],
    ],
  );
}

Future<Hoja> _anotaciones(Estadisticas est, int desde, int hasta) async {
  final filas = await est.db
      .customSelect(
        'SELECT m.tipo, m.fecha, m.cantidad, m.monto_centavos, m.nota, m.revisar_fecha, '
        'p.nombre AS producto, p.codigo_origen AS codigo, c.nombre AS cuenta, mp.medio, '
        '(SELECT a.motivo FROM movimientos a WHERE a.anula_id = m.id) AS anulado '
        'FROM movimientos m LEFT JOIN productos p ON p.id = m.producto_id '
        'LEFT JOIN cuentas c ON c.id = m.cuenta_id '
        'LEFT JOIN medios_pago mp ON mp.movimiento_id = m.id '
        "WHERE m.tipo <> 'anulacion' AND m.fecha >= ? AND m.fecha < ? "
        'ORDER BY m.fecha, m.creado_en, m.rowid',
        variables: [Variable.withInt(desde), Variable.withInt(hasta)],
      )
      .get();
  const que = {
    'venta': 'Venta',
    'fiado': 'Fiado',
    'consumo_propio': 'Para la casa',
    'cobro': 'Me pagaron',
    'compra': 'Compra',
    'gasto': 'Gasto',
  };
  final lineas = <List<Object>>[];
  for (final f in filas) {
    final tipo = f.read<String>('tipo');
    final d = _fecha(f.read<int>('fecha'));
    final producto = f.read<String?>('producto');
    final anulado = f.read<String?>('anulado');
    final estado = anulado != null
        ? 'ANULADO: $anulado'
        : f.read<int>('revisar_fecha') == 1
        ? 'Fecha dudosa: no suma como venta'
        : f.read<String?>('nota') == notaDeudaDeAntes
        ? 'Deuda de antes: no suma como venta'
        : '';
    lineas.add([
      _dia(d),
      que[tipo] ?? tipo,
      producto == null ? '' : _producto(producto, f.read<String?>('codigo')),
      f.read<int?>('cantidad') ?? '',
      Plata(f.read<int>('monto_centavos')),
      switch (tipo) {
        'venta' ||
        'cobro' => f.read<String?>('medio') == 'qr' ? 'QR' : 'Billetes',
        _ => '',
      },
      f.read<String?>('cuenta') ?? '',
      '${_dos(d.hour)}:${_dos(d.minute)}',
      f.read<String?>('nota') ?? '',
      estado,
    ]);
  }
  return Hoja(
    'Anotaciones',
    [12, 14, 30, 10, 12, 10, 22, 8, 22, 36],
    [
      [
        'Día',
        'Qué',
        'Producto',
        'Cantidad',
        'Monto (Bs)',
        'Forma',
        'Quién',
        'Hora',
        'Nota',
        'Estado',
      ],
      ...lineas,
    ],
  );
}

String _hora(int ms) {
  final d = _fecha(ms);
  return '${_dos(d.hour)}:${_dos(d.minute)}';
}

String _formaVenta(String forma) => switch (forma) {
  'qr' => 'QR',
  'fiado' => 'Fiado',
  _ => 'Billetes',
};

String _estadoAnulada(String? motivo) {
  final m = motivo?.trim();
  if (m == null || m.isEmpty) return 'ANULADA';
  return 'ANULADA: $m';
}

/// Un renglón por producto, agrupado por venta. Lo anulado se ve y no suma.
Hoja _hojaVentas(List<VentaHistorial> ventas) {
  final suma = _Suma();
  for (final v in ventas) {
    suma.sumar(v);
  }
  final lineas = <List<Object>>[];
  for (final v in ventas.reversed) {
    if (v.esCobro || v.deudaDeAntes || v.lineas.isEmpty) continue;
    final vuelto = v.recibidoCentavos == null
        ? null
        : v.recibidoCentavos! - v.lineas.fold<int>(0, (s, l) => s + l.montoCentavos);
    for (var i = 0; i < v.lineas.length; i++) {
      final l = v.lineas[i];
      final primero = i == 0;
      final anulada = v.anulada || l.anulada;
      lineas.add([
        v.numero ?? '',
        _dia(_fecha(v.fecha)),
        _hora(v.fecha),
        l.producto == 'Varios' ? 'Otra cosa' : l.producto,
        l.cantidad ?? '',
        if (l.precioCentavos case final precio?) Plata(precio) else '',
        Plata(l.montoCentavos),
        primero && !v.anulada ? Plata(v.totalCentavos) : '',
        _formaVenta(v.forma),
        primero && v.recibidoCentavos != null ? Plata(v.recibidoCentavos!) : '',
        primero && vuelto != null ? Plata(vuelto) : '',
        v.cuenta ?? '',
        anulada ? _estadoAnulada(l.motivoAnulacion ?? v.motivoAnulacion) : '',
      ]);
    }
  }
  return Hoja(
    'Ventas',
    [14, 12, 8, 28, 10, 12, 14, 20, 12, 14, 12, 18, 28],
    [
      [
        'N.º de venta',
        'Día',
        'Hora',
        'Producto',
        'Cantidad',
        'Precio (Bs)',
        'Subtotal (Bs)',
        'Total de la venta (Bs)',
        'Forma',
        'Pagó con (Bs)',
        'Vuelto (Bs)',
        'Quién',
        'Estado',
      ],
      ...lineas,
      ['Total', '', '', '', '', '', '', Plata(suma.vendido), '', '', '', '', ''],
    ],
  );
}

Future<Hoja> _plataCaja(Estadisticas est, int desde, int hasta) async {
  final lineas = <List<Object>>[];
  for (final p in (await est.libro.plataCajonEntre(desde, hasta)).reversed) {
    final entra = p.que == QuePlata.puso || p.que == QuePlata.devolvio;
    lineas.add([
      _dia(_fecha(p.fecha)),
      _hora(p.fecha),
      switch (p.que) {
        QuePlata.puso => 'Puso',
        QuePlata.saco => 'Sacó',
        QuePlata.presto => 'Prestó',
        QuePlata.devolvio => 'Le devolvieron',
      },
      entra ? Plata(p.centavos) : '',
      entra ? '' : Plata(p.centavos),
      p.cuenta ?? '',
      p.nota ?? '',
      p.anulada ? 'ANULADA' : '',
    ]);
  }
  return Hoja(
    'Plata de la caja',
    [12, 8, 16, 12, 12, 18, 24, 14],
    [
      ['Día', 'Hora', 'Qué', 'Entra (Bs)', 'Sale (Bs)', 'Quién', 'Nota', 'Estado'],
      ...lineas,
    ],
  );
}

Future<Hoja> _mercaderia(Estadisticas est, int desde, int hasta) async {
  final lineas = <List<Object>>[];
  for (final l in (await est.libro.llegadasEntre(desde, hasta)).reversed) {
    final renglones = l.renglones.isEmpty ? [null] : l.renglones;
    for (var i = 0; i < renglones.length; i++) {
      final r = renglones[i];
      lineas.add([
        _dia(_fecha(l.fecha)),
        _hora(l.fecha),
        l.proveedor ?? '',
        r == null ? '' : r.nombre,
        r?.cantidad ?? '',
        i == 0 && l.pagadoCentavos != null ? Plata(l.pagadoCentavos!) : '',
        l.anulada ? 'ANULADA' : '',
      ]);
    }
  }
  return Hoja(
    'Mercadería',
    [12, 8, 22, 28, 12, 14, 14],
    [
      ['Día', 'Hora', 'Proveedor', 'Producto', 'Cantidad', 'Pagado (Bs)', 'Estado'],
      ...lineas,
    ],
  );
}

/// Los bytes del `.xlsx` de ese mes (hora del teléfono, igual que «Cómo va»).
Future<List<int>> armarExcelMes(Estadisticas est, int anio, int mes) async {
  final desde = DateTime(anio, mes).millisecondsSinceEpoch;
  final hasta = DateTime(anio, mes + 1).millisecondsSinceEpoch;
  // En una transacción: todas las hojas salen de la misma foto de la base.
  return est.db.transaction(() async {
    final ventas = await est.historialEntre(desde, hasta);
    return armarXlsx([
      _hojaVentas(ventas),
      _porTramo('Por día', 'Día', ventas, _dia),
      _porTramo('Por semana', 'Semana', ventas, (d) {
        // De lunes a domingo, sin salirse del mes.
        final lunes = d.day - (d.weekday - DateTime.monday);
        final ultimo = DateTime(anio, mes + 1, 0).day;
        final a = lunes < 1 ? 1 : lunes;
        final b = lunes + 6 > ultimo ? ultimo : lunes + 6;
        return '$a/$mes al $b/$mes';
      }),
      await _productos(est, desde, hasta),
      await _vendidoPorDia(est, anio, mes),
      await _caja(est, desde, hasta),
      await _plataCaja(est, desde, hasta),
      await _mercaderia(est, desde, hasta),
      await _fiado(est, hasta),
      await _anotaciones(est, desde, hasta),
    ]);
  });
}

File _archivoDe(Directory carpeta, int anio, int mes) => File(
  '${carpeta.path}${Platform.pathSeparator}excel${Platform.pathSeparator}tienda-$anio-${_dos(mes)}.xlsx',
);

/// Arma (o rehace) el Excel del mes y lo deja en `excel/`. Nunca queda a medias.
Future<File> guardarExcelMes(
  Estadisticas est,
  Directory carpeta,
  int anio,
  int mes,
) async {
  final destino = _archivoDe(carpeta, anio, mes);
  final parcial = File('${destino.path}.parcial');
  try {
    final bytes = await armarExcelMes(est, anio, mes);
    await destino.parent.create(recursive: true);
    await parcial.writeAsBytes(bytes, flush: true);
    return await parcial.rename(destino.path);
  } finally {
    if (await parcial.exists()) await parcial.delete();
  }
}

/// Meses que tienen algo anotado, más el de ahora, del más nuevo al más viejo.
Future<List<DateTime>> mesesConAnotaciones(Estadisticas est, int ahora) async {
  final filas = await est.db
      .customSelect('SELECT fecha FROM movimientos WHERE fecha IS NOT NULL')
      .get();
  final hoy = _fecha(ahora);
  final meses = {
    DateTime(hoy.year, hoy.month),
    for (final f in filas)
      () {
        final d = _fecha(f.read<int>('fecha'));
        return DateTime(d.year, d.month);
      }(),
  };
  return meses.toList()..sort((a, b) => b.compareTo(a));
}

/// El del mes que terminó, la primera vez que se abre la app en un mes nuevo.
/// NULL si ya estaba armado o si ese mes no tiene nada anotado.
Future<File?> excelDelMesTerminado(
  Estadisticas est,
  Directory carpeta,
  int ahora,
) async {
  final hoy = _fecha(ahora);
  final mes = DateTime(hoy.year, hoy.month - 1);
  if (await _archivoDe(carpeta, mes.year, mes.month).exists()) return null;
  if (!(await mesesConAnotaciones(est, ahora)).contains(mes)) return null;
  return guardarExcelMes(est, carpeta, mes.year, mes.month);
}
