// Hojas nuevas del Excel: Ventas suma lo mismo que «Por día», con anulada, parcial, QR y fiado.
import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/estadisticas.dart';
import 'package:tienda/datos/excel_mes.dart';
import 'package:tienda/datos/libro.dart';

Map<String, List<List<String>>> leer(List<int> bytes) {
  final z = ZipDecoder().decodeBytes(bytes, verify: true);
  String texto(String n) => utf8.decode(z.findFile(n)!.content);
  String sinEscapes(String s) => s
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&amp;', '&');
  final hojas = RegExp(r'<sheet name="([^"]+)"').allMatches(texto('xl/workbook.xml'));
  var i = 0;
  return {
    for (final h in hojas)
      sinEscapes(h[1]!): [
        for (final f in RegExp(r'<row[^>]*>(.*?)</row>', dotAll: true).allMatches(
          texto('xl/worksheets/sheet${++i}.xml'),
        ))
          [
            for (final c in RegExp(r'<c [^>]*?(?:/>|>(.*?)</c>)', dotAll: true).allMatches(f[1]!))
              sinEscapes(
                RegExp(r'<(?:v|t)[^>]*>(.*?)</(?:v|t)>', dotAll: true).firstMatch(c[1] ?? '')?[1] ?? '',
              ),
          ],
      ],
  };
}

int centavos(String s) => s.isEmpty ? 0 : int.parse(s.replaceAll('.', ''));

void main() {
  late BaseDatos db;
  late Libro libro;
  late Estadisticas est;
  var ahora = 0;
  int t(int dia, int hora, [int minuto = 0]) =>
      DateTime(2026, 12, dia, hora, minuto).millisecondsSinceEpoch;

  setUp(() async {
    db = BaseDatos(NativeDatabase.memory());
    libro = Libro(db, reloj: () => ahora);
    est = Estadisticas(libro, reloj: () => ahora);

    final coca = await libro.crearProducto('Coca 2 L', estado: EstadoProducto.activo);
    await libro.nuevoPrecio(coca, esVenta: true, centavos: 1300);
    final arroz = await libro.crearProducto('Arroz', estado: EstadoProducto.activo);
    await libro.nuevoPrecio(arroz, esVenta: true, centavos: 1000);
    final pan = await libro.crearProducto('Pan', estado: EstadoProducto.activo);
    await libro.nuevoPrecio(pan, esVenta: true, centavos: 200);
    final ana = await libro.crearCuenta('Ana');

    ahora = t(5, 10);
    final idCoca = await libro.registrarSalida(coca, 2, grupoId: 'parcial');
    await libro.registrarSalida(arroz, 1, grupoId: 'parcial');
    await libro.anular(idCoca, 'se rompió');

    ahora = t(6, 11);
    final mal = await libro.registrarVentaVarios({pan: 3});
    await libro.anularGrupo(mal, 'me equivoqué');

    ahora = t(7, 12, 15);
    await libro.registrarVentaVarios({coca: 1}, medio: MedioPago.qr);

    ahora = t(8, 18, 40);
    await libro.registrarVentaVarios({arroz: 2}, tipo: TipoSalida.fiado, cuentaId: ana);

    ahora = t(9, 9, 5);
    final pago = await libro.registrarVentaVarios({pan: 2});
    await libro.registrarPagoVenta(pago, 1000);

    ahora = t(9, 9, 30);
    await libro.registrarCobro(ana, 500);
    await libro.registrarDeudaDeAntes(ana, 3000);

    ahora = t(10, 8);
    await libro.registrarPlataCajon(QuePlata.puso, 5000, nota: 'cambio');
    final saco = await libro.registrarPlataCajon(QuePlata.saco, 1500, nota: 'helado');
    await libro.anularPlataCajon(saco, 'no era');
    await libro.registrarPlataCajon(QuePlata.presto, 800, cuentaId: ana);
    await libro.registrarPlataCajon(QuePlata.devolvio, 300, cuentaId: ana);

    ahora = t(11, 16);
    await libro.registrarLlegada({coca: 6, arroz: 2}, proveedor: 'Embol', pagadoCentavos: 4000);
    ahora = t(12, 17);
    final llegada = await libro.registrarLlegada({pan: 5}, proveedor: 'Panadería', pagadoCentavos: 500);
    await libro.anularLlegada(llegada, 'no llegó');
  });

  tearDown(() => db.close());

  test('Ventas suma lo mismo que Por día, y se ven la anulada, el QR y el fiado', () async {
    final x = leer(await armarExcelMes(est, 2026, 12));
    expect(x.keys.first, 'Ventas');
    expect(x.keys, containsAll(['Por día', 'Plata de la caja', 'Mercadería', 'Anotaciones']));

    final porDia = x['Por día']!;
    final vendido = centavos(porDia.last[1]);
    final ventas = x['Ventas']!;
    expect(ventas.first[7], 'Total de la venta (Bs)');
    expect(ventas.last.first, 'Total');
    expect(centavos(ventas.last[7]), vendido);

    final cuerpo = ventas.sublist(1, ventas.length - 1);
    final suma = cuerpo.fold<int>(0, (s, f) => s + centavos(f[7]));
    expect(suma, vendido);
    // Parcial 10,00 + QR 13,00 + fiado 20,00 + pan 4,00. La anulada entera no entra.
    expect(vendido, 4700);

    expect(cuerpo.where((f) => f[12].startsWith('ANULADA')).length, greaterThan(1));
    expect(cuerpo.where((f) => f[12] == 'ANULADA: me equivoqué' && f[7].isEmpty), isNotEmpty);
    expect(cuerpo.where((f) => f[12] == 'ANULADA: se rompió'), isNotEmpty);
    expect(cuerpo.where((f) => f[8] == 'QR'), isNotEmpty);
    expect(cuerpo.where((f) => f[11] == 'Ana' && f[8] == 'Fiado'), isNotEmpty);
    expect(cuerpo.where((f) => f[9] == '10.00' && f[10] == '6.00'), isNotEmpty);
    // Del más viejo al más nuevo: el parcial es el primero.
    expect(cuerpo.first[3], 'Coca 2 L');
    expect(cuerpo.last[3], 'Pan');

    final plata = x['Plata de la caja']!;
    expect(plata.first, ['Día', 'Hora', 'Qué', 'Entra (Bs)', 'Sale (Bs)', 'Quién', 'Nota', 'Estado']);
    expect(plata.any((f) => f[2] == 'Puso' && f[3] == '50.00'), isTrue);
    expect(plata.any((f) => f[2] == 'Sacó' && f[7] == 'ANULADA'), isTrue);
    expect(plata.any((f) => f[2] == 'Prestó' && f[5] == 'Ana'), isTrue);
    expect(plata.any((f) => f[2] == 'Le devolvieron'), isTrue);

    final mercaderia = x['Mercadería']!;
    expect(mercaderia.first[5], 'Pagado (Bs)');
    expect(mercaderia[1][2], 'Embol');
    expect(mercaderia[1][3], 'Coca 2 L');
    expect(mercaderia[1][5], '40.00');
    expect(mercaderia[2][3], 'Arroz');
    expect(mercaderia[2][5], isEmpty);
    expect(mercaderia.any((f) => f[2] == 'Panadería' && f[6] == 'ANULADA'), isTrue);
  });
}
