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
        'SELECT p.nombre, p.codigo_origen, '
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
  var unidades = 0, plata = 0, casa = 0;
  final lineas = <List<Object>>[];
  for (final f in filas) {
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
    ]);
  }
  return Hoja(
    'Productos',
    [34, 20, 14, 24],
    [
      ['Producto', 'Unidades vendidas', 'Sumó (Bs)', 'Para la casa (unidades)'],
      ...lineas,
      ['Total', unidades, Plata(plata), casa],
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

/// Los bytes del `.xlsx` de ese mes (hora del teléfono, igual que «Cómo va»).
Future<List<int>> armarExcelMes(Estadisticas est, int anio, int mes) async {
  final desde = DateTime(anio, mes).millisecondsSinceEpoch;
  final hasta = DateTime(anio, mes + 1).millisecondsSinceEpoch;
  // En una transacción: todas las hojas salen de la misma foto de la base.
  return est.db.transaction(() async {
    final ventas = await est.historialEntre(desde, hasta);
    return armarXlsx([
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
