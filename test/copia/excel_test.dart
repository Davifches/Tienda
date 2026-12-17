// El Excel del mes: mismos totales que «Cómo va» y el historial.
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/estadisticas.dart';
import 'package:tienda/datos/excel_mes.dart';
import 'package:tienda/datos/libro.dart';

/// Lee una hoja del xlsx: filas de celdas (texto, o el número tal cual está escrito).
Map<String, List<List<String>>> leer(List<int> bytes) {
  final z = ZipDecoder().decodeBytes(bytes, verify: true);
  String texto(String n) => utf8.decode(z.findFile(n)!.content);
  String sinEscapes(String s) => s
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&amp;', '&');
  final hojas = RegExp(r'<sheet name="([^"]+)"')
      .allMatches(texto('xl/workbook.xml'));
  var i = 0;
  return {
    for (final h in hojas)
      sinEscapes(h[1]!): [
        for (final f in RegExp(
          r'<row[^>]*>(.*?)</row>',
          dotAll: true,
        ).allMatches(texto('xl/worksheets/sheet${++i}.xml')))
          [
            for (final c in RegExp(
              r'<c [^>]*?(?:/>|>(.*?)</c>)',
              dotAll: true,
            ).allMatches(f[1]!))
              sinEscapes(
                RegExp(
                      r'<(?:v|t)[^>]*>(.*?)</(?:v|t)>',
                      dotAll: true,
                    ).firstMatch(c[1] ?? '')?[1] ??
                    '',
              ),
          ],
      ],
  };
}

int centavos(String s) => int.parse(s.replaceAll('.', ''));

void main() {
  late BaseDatos db;
  late Libro libro;
  late Estadisticas est;
  var ahora = 0;
  int t(int mes, int dia, [int hora = 10]) =>
      DateTime(2026, mes, dia, hora).millisecondsSinceEpoch;

  setUp(() async {
    db = BaseDatos(NativeDatabase.memory());
    libro = Libro(db, reloj: () => ahora);
    est = Estadisticas(libro, reloj: () => ahora);

    ahora = t(11, 2);
    final arroz = await libro.crearProducto(
      'Arroz <1 kg> & más',
      estado: EstadoProducto.activo,
    );
    await libro.nuevoPrecio(arroz, esVenta: true, centavos: 1010);
    final pan = await libro.crearProducto('Pan', estado: EstadoProducto.activo);
    await libro.nuevoPrecio(pan, esVenta: true, centavos: 35);
    final ana = await libro.crearCuenta('Doña Ana');
    final propia = await libro.crearCuenta('Para la casa', propia: true);
    await libro.registrarSalida(pan, 2); // noviembre

    ahora = t(11, 30, 23);
    await libro.registrarSalida(
      arroz,
      1,
      tipo: TipoSalida.fiado,
      cuentaId: ana,
    );

    ahora = t(12, 1, 0);
    await libro.registrarSalida(arroz, 3);
    final mal = await libro.registrarSalida(arroz, 7);
    await libro.anular(mal, 'me equivoqué');
    await libro.registrarMontoSuelto(550, medio: MedioPago.qr);
    ahora = t(12, 9);
    await libro.registrarSalida(pan, 3, tipo: TipoSalida.fiado, cuentaId: ana);
    await libro.registrarSalida(
      pan,
      4,
      tipo: TipoSalida.consumoPropio,
      cuentaId: propia,
    );
    await libro.registrarFiado(ana, montoSuelto: 9999, fechaDudosa: true);
    await libro.registrarDeudaDeAntes(ana, 5000);
    await libro.registrarCobro(ana, 700);
    await libro.registrarGasto(250, nota: 'bolsas');
    await libro.registrarCompra(4000);
    ahora = t(12, 15);
  });
  tearDown(() => db.close());

  test(
    'las hojas, y los totales coinciden con Cómo va y el historial',
    () async {
      final x = leer(await armarExcelMes(est, 2026, 12));
      expect(x.keys, [
        'Ventas',
        'Por día',
        'Por semana',
        'Productos',
        'Vendido por día',
        'Caja',
        'Plata de la caja',
        'Mercadería',
        'Fiado',
        'Anotaciones',
      ]);

      final historial = await est.historialEntre(t(12, 1, 0), t(12, 31, 23));
      final total = Estadisticas.totalesPorForma(historial)['todo']!;
      expect(total, (await est.comoVa(semana: false)).totalCentavos);
      // 3 arroz + otra cosa 5,50 + 3 panes fiados.
      expect(total, 3030 + 550 + 105);

      for (final hoja in ['Por día', 'Por semana']) {
        final fila = x[hoja]!.last;
        expect(fila.first, 'Total', reason: hoja);
        expect(centavos(fila[1]), total, reason: hoja);
        final suma = x[hoja]!
            .sublist(1, x[hoja]!.length - 1)
            .fold(0, (s, f) => s + centavos(f[1]));
        expect(suma, total, reason: hoja);
        expect(
          centavos(fila[2]) + centavos(fila[3]) + centavos(fila[4]),
          total,
          reason: hoja,
        );
      }
      expect(x['Por día']!.sublist(1, 3).map((f) => f.first), [
        '01/12/2026',
        '09/12/2026',
      ]);
      expect(x['Por día']![2].sublist(1), [
        '1.05',
        '0.00',
        '0.00',
        '1.05',
        '7.00',
      ]);
    },
  );

  test(
    'productos: unidades y plata; lo de la casa aparte; la suma es el total',
    () async {
      final p = leer(await armarExcelMes(est, 2026, 12))['Productos']!;
      expect(p[0].sublist(0, 4), [
        'Producto',
        'Unidades vendidas',
        'Sumó (Bs)',
        'Para la casa (unidades)',
      ]);
      expect(p[1].sublist(0, 4), ['Arroz <1 kg> & más', '3', '30.30', '0']);
      expect(p[2].sublist(0, 4), ['Otra cosa', '1', '5.50', '0']);
      expect(p[3].sublist(0, 4), ['Pan', '3', '1.05', '4']);
      expect(p.last.sublist(0, 4), ['Total', '7', '36.85', '4']);
    },
  );

  test('productos: precio, forma de pago y primera/última venta', () async {
    final p = leer(await armarExcelMes(est, 2026, 12))['Productos']!;
    expect(p[0].sublist(4), [
      'Estante',
      'Precio actual (Bs)',
      'En billetes (Bs)',
      'Por QR (Bs)',
      'Fiado (Bs)',
      'Primera venta del mes',
      'Última venta del mes',
    ]);
    expect(p[1].sublist(4), [
      '',
      '10.10',
      '30.30',
      '0.00',
      '0.00',
      '01/12/2026 00:00',
      '01/12/2026 00:00',
    ]);
    expect(p[2].sublist(4, 9), ['', '', '0.00', '5.50', '0.00']);
    expect(p[3].sublist(4), [
      '',
      '0.35',
      '0.00',
      '0.00',
      '1.05',
      '09/12/2026 10:00',
      '09/12/2026 10:00',
    ]);
    expect(p.last.sublist(6, 9), ['30.30', '5.50', '1.05']);
  });

  test(
    'vendido por día: un renglón por día y producto; suma igual a Productos',
    () async {
      final x = leer(await armarExcelMes(est, 2026, 12));
      final v = x['Vendido por día']!;
      expect(v[0], [
        'Día',
        'Producto',
        'Cantidad',
        'Total (Bs)',
        'En billetes (Bs)',
        'Por QR (Bs)',
        'Fiado (Bs)',
      ]);
      expect(v.sublist(1, v.length - 1).map((f) => [f[0], f[1], f[2]]), [
        ['01/12/2026', 'Arroz <1 kg> & más', '3'],
        ['01/12/2026', 'Otra cosa', '1'],
        ['09/12/2026', 'Pan', '3'],
      ]);
      final total = v
          .sublist(1, v.length - 1)
          .fold(0, (s, f) => s + centavos(f[3]));
      expect(total, centavos(v.last[3]));
      expect(total, centavos(x['Productos']!.last[2]));
    },
  );

  test(
    'caja: un renglón por conteo, billetes vacíos si no se contó por billete',
    () async {
      ahora = t(12, 10, 8);
      await libro.registrarConteoCaja(
        10000,
        momento: MomentoCaja.abrir,
        billetes: {5000: 1, 1000: 5},
      );
      ahora = t(12, 10, 20);
      await libro.registrarConteoCaja(11000);
      final c = leer(await armarExcelMes(est, 2026, 12))['Caja']!;
      expect(c, hasLength(3));
      expect(c[0].sublist(0, 6), [
        'Fecha y hora',
        'Momento',
        'Contado (Bs)',
        'Debería haber (Bs)',
        'Diferencia (Bs)',
        'Resultado',
      ]);
      expect(c[0].length, 6 + 11);
      expect(c[1].sublist(0, 3), ['10/12/2026 08:00', 'Abrir', '100.00']);
      expect(c[1].sublist(6), [
        '0',
        '0',
        '1',
        '0',
        '5',
        '0',
        '0',
        '0',
        '0',
        '0',
        '0',
      ]);
      expect(c[2].sublist(0, 3), ['10/12/2026 20:00', 'Sin anotar', '110.00']);
      expect(c[2].sublist(6).every((e) => e.isEmpty), isTrue);
      expect(['Falta', 'Sobra', 'Cuadra', ''], contains(c[2][5]));
    },
  );

  test(
    'fiado: lo que se debía al cerrar el mes y lo que se debe hoy',
    () async {
      final nov = leer(await armarExcelMes(est, 2026, 11))['Fiado']!;
      expect(nov[0], ['Quién', 'Debía al cerrar el mes (Bs)', 'Debe hoy (Bs)']);
      final hoy = (await libro.saldosClientes()).single.saldoCentavos;
      expect(nov[1].first, 'Doña Ana');
      expect(centavos(nov[1][1]), 1010);
      expect(centavos(nov[1][2]), hoy);
      final dic = leer(await armarExcelMes(est, 2026, 12))['Fiado']!;
      expect(centavos(dic[1][1]), hoy);
      expect(dic.last.first, 'Total');
    },
  );

  test('anotaciones: todas, con lo anulado y lo dudoso marcado', () async {
    final a = leer(await armarExcelMes(est, 2026, 12))['Anotaciones']!;
    final filas = a.sublist(1);
    expect(filas, hasLength(10));
    expect(filas.where((f) => f.last == 'ANULADO: me equivoqué'), hasLength(1));
    expect(
      filas.where((f) => f.last == 'Fecha dudosa: no suma como venta'),
      hasLength(1),
    );
    expect(
      filas.where((f) => f.last == 'Deuda de antes: no suma como venta'),
      hasLength(1),
    );
    expect(
      filas.map((f) => f[1]),
      containsAll([
        'Venta',
        'Fiado',
        'Para la casa',
        'Me pagaron',
        'Gasto',
        'Compra',
      ]),
    );
  });

  test('un mes vacío se arma igual', () async {
    final x = leer(await armarExcelMes(est, 2026, 1));
    expect(x['Por día']!.last, [
      'Total',
      '0.00',
      '0.00',
      '0.00',
      '0.00',
      '0.00',
    ]);
  });

  test('se guarda entero; el del mes terminado se arma una sola vez', () async {
    final carpeta = await Directory.systemTemp.createTemp('excel_');
    addTearDown(() => carpeta.delete(recursive: true));
    expect(await mesesConAnotaciones(est, ahora), [
      DateTime(2026, 12),
      DateTime(2026, 11),
    ]);
    final f = await excelDelMesTerminado(est, carpeta, ahora);
    expect(f!.path, endsWith('tienda-2026-11.xlsx'));
    expect(await excelDelMesTerminado(est, carpeta, ahora), isNull);
    expect(carpeta.listSync(recursive: true).whereType<File>(), hasLength(1));
    ahora = t(11, 15);
    expect(
      await excelDelMesTerminado(est, carpeta, ahora),
      isNull,
    ); // octubre: nada anotado
  });
}
