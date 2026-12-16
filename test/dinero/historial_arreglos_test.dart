// Beta 2.1: arreglos del historial y «Deuda de antes». Datos INVENTADOS.
// Reglas 1 (nada se borra), 6 (totales se calculan) y 5 (dinero en centavos) de AGENTS.md.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/estadisticas.dart';
import 'package:tienda/datos/libro.dart';

const dia = Duration.millisecondsPerDay;

void main() {
  late BaseDatos db;
  late Libro libro;
  late Estadisticas est;
  final miercoles = DateTime.utc(2026, 12, 16, 16).millisecondsSinceEpoch;
  var t = 0;

  setUp(() {
    db = BaseDatos(NativeDatabase.memory());
    t = miercoles;
    libro = Libro(db, reloj: () => t);
    est = Estadisticas(libro, reloj: () => t);
  });
  tearDown(() => db.close());

  Future<String> prod(String nombre, int precio) async {
    final p = await libro.crearProducto(nombre, estado: EstadoProducto.activo);
    await libro.nuevoPrecio(p, esVenta: true, centavos: precio, vigenteDesde: 0);
    return p;
  }

  Future<List<VentaHistorial>> hoy() =>
      est.historialEntre(miercoles - 1000, miercoles + dia);

  test('venta de 1300 + 100 con un renglón anulado: el total es solo lo vigente', () async {
    final a = await prod('Coca', 1300);
    final b = await prod('Caramelo', 100);
    await libro.registrarConteoCaja(0);
    t += 10;
    await libro.registrarVentaVarios({a: 1, b: 1});
    final movs = await libro.movimientosEntre(miercoles, miercoles + dia);
    final linea100 = movs.firstWhere((m) => m.montoCentavos == 100);
    await libro.anular(linea100.id, 'Se arrepintió');
    final ventas = await hoy();
    expect(ventas.length, 1);
    expect(ventas.first.totalCentavos, 1300);
    expect(ventas.first.anulada, isFalse);
    expect(ventas.first.lineas.where((l) => l.anulada).length, 1);
    expect(ventas.first.lineas.firstWhere((l) => l.anulada).montoCentavos, 100);
    expect(Estadisticas.totalesPorForma(ventas)['todo'], 1300);
    expect(await libro.cajaEsperada(), 1300);
  });

  test('«Todo» no suma los cobros de fiado', () async {
    final c = await libro.crearCuenta('Cliente');
    await libro.registrarMontoSuelto(1000, tipo: TipoSalida.fiado, cuentaId: c);
    t += 10;
    await libro.registrarCobro(c, 1000);
    final tot = Estadisticas.totalesPorForma(await hoy());
    expect(tot['todo'], 1000);
    expect(tot['fiado'], 1000);
    expect(tot['billetes'], 1000); // lo que entró en mano
  });

  test('una venta anulada entera trae el motivo', () async {
    final a = await prod('Coca', 1300);
    t += 10;
    final g = await libro.registrarVentaVarios({a: 1});
    await libro.anularGrupo(g, 'Me equivoqué de producto');
    final v = (await hoy()).single;
    expect(v.anulada, isTrue);
    expect(v.motivoAnulacion, 'Me equivoqué de producto');
    expect(Estadisticas.totalesPorForma([v])['todo'], 0);
  });

  group('Deuda de antes', () {
    test('suma al saldo como fiado, con la nota fija', () async {
      final c = await libro.crearCuenta('Cliente');
      await libro.registrarDeudaDeAntes(c, 5000);
      expect(await libro.saldoCuenta(c), 5000);
      final m = (await libro.movimientosDeCuenta(c)).single;
      expect(m.tipo, 'fiado');
      expect(m.nota, notaDeudaDeAntes);
    });

    test('no cuenta como venta: ni en el historial, ni en Cómo va, ni en el primer día', () async {
      final c = await libro.crearCuenta('Cliente');
      t -= 30 * dia; // la deuda se anota «hace un mes»
      await libro.registrarDeudaDeAntes(c, 5000);
      t += 30 * dia;
      final a = await prod('Coca', 1300);
      await libro.registrarVentaVarios({a: 1});
      final ahora = await hoy();
      expect(Estadisticas.totalesPorForma(ahora)['todo'], 1300);
      final cv = await est.comoVa(semana: false);
      expect(cv.totalCentavos, 1300);
      // El primer día de historia es hoy (la deuda vieja no lo adelanta): todavía son pocos días.
      expect(cv.pocosDias, isTrue);
    });

    test('al pagarla baja el saldo, y se puede anular (nada se borra)', () async {
      final c = await libro.crearCuenta('Cliente');
      final id = await libro.registrarDeudaDeAntes(c, 5000);
      t += 10;
      await libro.registrarCobro(c, 2000);
      expect(await libro.saldoCuenta(c), 3000);
      await libro.anular(id, 'Anoté mal');
      expect(await libro.saldoCuenta(c), -2000);
    });
  });
}
