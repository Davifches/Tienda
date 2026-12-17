// Beta 2.3, pantallas de plata: caja por tramo, fiado pagado que se anula, la casa, doble toque.
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tienda/datos/base_datos.dart';
import 'package:tienda/datos/libro.dart';
import 'package:tienda/ui/caja_hoy.dart';
import 'package:tienda/ui/fiado.dart';
import 'package:tienda/ui/piezas/avisos.dart';
import 'package:tienda/ui/historial.dart';
import 'package:tienda/ui/proveedores.dart';
import 'package:tienda/ui/tema.dart';

void main() {
  late BaseDatos db;
  late Libro libro;
  final ahora = DateTime(2026, 12, 15, 12).millisecondsSinceEpoch;
  var reloj = ahora;

  setUp(() {
    reloj = ahora;
    db = BaseDatos(NativeDatabase.memory());
    libro = Libro(db, reloj: () => reloj);
  });
  tearDown(() => db.close());

  Future<void> abrir(WidgetTester tester, Widget pantalla) async {
    tester.view.physicalSize = const Size(1080, 4400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          baseDatosProvider.overrideWithValue(db),
          relojProvider.overrideWithValue(() => reloj),
        ],
        child: MaterialApp(theme: temaTienda(), home: pantalla),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> esperar(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
      await tester.pumpAndSettle();
    }
  }

  Future<void> tocar(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await esperar(tester);
  }

  Finder llave(String k) => find.byKey(Key(k));
  String texto(WidgetTester tester, String k) => tester.widget<Text>(llave(k)).data!;

  late String juan, arroz;
  Future<void> datos() async {
    arroz = await libro.crearProducto('Arroz', estado: EstadoProducto.activo);
    final antes = reloj;
    reloj = DateTime(2025).millisecondsSinceEpoch;
    await libro.nuevoPrecio(arroz, esVenta: true, centavos: 1000);
    reloj = antes;
    juan = await libro.crearCuenta('Juan');
  }

  CuentaVista cuentaJuan() => CuentaVista(juan, 'Juan', false);

  group('hallazgo 4: doble toque', () {
    testWidgets('dos toques seguidos en «Pagó con billetes» anotan un solo pago', (tester) async {
      await tester.runAsync(() async {
        await datos();
        await libro.registrarFiado(juan, montoSuelto: 4000);
      });
      await abrir(tester, PantallaCuenta(cuenta: cuentaJuan()));
      await esperar(tester);
      await tocar(tester, llave('me_pago'));
      await tocar(tester, llave('pago_todo'));
      await tocar(tester, llave('pago_parte'));
      await tester.enterText(llave('monto_parte'), '10');
      await tester.pumpAndSettle();
      final boton = llave('pago_billetes');
      await tester.tap(boton);
      await tester.tap(boton, warnIfMissed: false); // segundo toque antes de que se dibuje el diálogo
      await tester.tap(llave('pago_qr'), warnIfMissed: false); // el otro botón también está muerto
      await tester.pumpAndSettle();
      expect(find.text('¿Anotar este pago?'), findsOneWidget);
      // Dice a qué fiado va.
      expect(find.textContaining('Se anota primero en el fiado más viejo: '), findsOneWidget);
      await tocar(tester, llave('confirmar_pago'));
      // Si hubiera quedado un segundo aviso abierto, ella también lo confirmaría.
      for (var i = 0; i < 3 && llave('confirmar_pago').evaluate().isNotEmpty; i++) {
        await tocar(tester, llave('confirmar_pago'));
      }
      final n = await tester.runAsync(() async {
        final f = await db.customSelect("SELECT count(*) AS n FROM movimientos WHERE tipo = 'cobro'").getSingle();
        return f.read<int>('n');
      });
      expect(n, 1);
      expect(await tester.runAsync(() => libro.saldoCuenta(juan)), 3000);
      quitarAviso(tester.element(find.byType(Scaffold).first));
      await tester.pump();
    });
  });

  group('hallazgo 2: anular un fiado que ya tiene pagos', () {
    Future<(String, String)> dosFiados() async {
      await datos();
      await libro.registrarFiado(juan, montoSuelto: 1000, fecha: ahora - 2 * Duration.millisecondsPerDay);
      await libro.registrarFiado(juan, montoSuelto: 1100, fecha: ahora - Duration.millisecondsPerDay);
      final p = await libro.fiadosPendientes(juan);
      await libro.registrarPago(juan, fiadoIds: [p.first.id]);
      return (p.first.id, p.last.id);
    }

    testWidgets('pregunta, y «Le devolví la plata» anula también el pago', (tester) async {
      final ids = (await tester.runAsync(dosFiados))!;
      await abrir(tester, PantallaCuenta(cuenta: cuentaJuan()));
      await esperar(tester);
      await tocar(tester, llave('anular_${ids.$1}'));
      expect(texto(tester, 'ya_pago'), 'Juan ya pagó Bs 10,00 de esto');
      expect(tester.widget<FilledButton>(llave('devolvi_plata')).onPressed, isNull); // sin motivo no
      await tester.enterText(llave('motivo'), 'me lo devolvió');
      await tester.pumpAndSettle();
      await tocar(tester, llave('devolvi_plata'));
      // El otro fiado sigue debiendo entero.
      expect(texto(tester, 'saldo'), 'Bs 11,00');
      final pend = await tester.runAsync(() => libro.fiadosPendientes(juan));
      expect(pend!.single.id, ids.$2);
      expect(pend.single.pendienteCentavos, 1100);
      quitarAviso(tester.element(find.byType(Scaffold).first));
      await tester.pump();
    });

    testWidgets('«Queda a su favor» deja el pago y se descuenta de lo que debe', (tester) async {
      final ids = (await tester.runAsync(dosFiados))!;
      await abrir(tester, PantallaCuenta(cuenta: cuentaJuan()));
      await esperar(tester);
      await tocar(tester, llave('anular_${ids.$1}'));
      expect(find.textContaining('se descuenta de lo que debe'), findsOneWidget);
      await tester.enterText(llave('motivo'), 'mal anotado');
      await tester.pumpAndSettle();
      await tocar(tester, llave('queda_a_favor'));
      expect(texto(tester, 'saldo'), 'Bs 1,00'); // 11 − 10
      quitarAviso(tester.element(find.byType(Scaffold).first));
      await tester.pump();
    });

    testWidgets('con saldo a favor dice «A favor Bs X», nunca «Debe -Bs X»', (tester) async {
      await tester.runAsync(() async {
        await datos();
        await libro.registrarFiado(juan, montoSuelto: 1000);
        await libro.registrarPago(juan);
        final g = (await libro.movimientosDeCuenta(juan)).firstWhere((m) => m.tipo == 'fiado');
        await libro.anularFiado(movimientoId: g.id, motivo: 'x');
      });
      await abrir(tester, PantallaCuenta(cuenta: cuentaJuan()));
      await esperar(tester);
      expect(texto(tester, 'rotulo_saldo'), 'Pagó de más');
      expect(texto(tester, 'saldo'), 'Bs 10,00');
      expect(find.text('Debe'), findsNothing);
      expect(find.textContaining('-'), findsNothing);
    });

    testWidgets('si el pago cubría otros fiados, solo se ofrece «Queda a su favor»', (tester) async {
      late String a;
      await tester.runAsync(() async {
        await datos();
        await libro.registrarFiado(juan, montoSuelto: 1000, fecha: ahora - 2 * Duration.millisecondsPerDay);
        await libro.registrarFiado(juan, montoSuelto: 1100, fecha: ahora - Duration.millisecondsPerDay);
        final p = await libro.fiadosPendientes(juan);
        a = p.first.id;
        await libro.registrarPago(juan, fiadoIds: [p.first.id, p.last.id], montoCentavos: 1500);
      });
      await abrir(tester, PantallaCuenta(cuenta: cuentaJuan()));
      await esperar(tester);
      await tocar(tester, llave('anular_$a'));
      expect(llave('devolvi_plata'), findsNothing);
      expect(llave('queda_a_favor'), findsOneWidget);
      expect(find.textContaining('no se puede anular entero'), findsOneWidget);
    });

    testWidgets('anular dos veces dice «Eso ya está anulado» y no se rompe', (tester) async {
      late String cobro;
      await tester.runAsync(() async {
        await datos();
        await libro.registrarFiado(juan, montoSuelto: 1000);
        cobro = await libro.registrarPago(juan);
      });
      await abrir(tester, PantallaCuenta(cuenta: cuentaJuan()));
      await esperar(tester);
      // Se anula por atrás (como desde otra pantalla) y después ella toca Anular en la lista vieja.
      await tester.runAsync(() => libro.anular(cobro, 'x'));
      await tocar(tester, llave('anular_$cobro'));
      await tester.enterText(llave('motivo'), 'otra vez');
      await tester.pumpAndSettle();
      await tocar(tester, llave('confirmar_anular'));
      expect(find.text('Eso ya está anulado.'), findsOneWidget);
      quitarAviso(tester.element(find.byType(Scaffold).first));
      await tester.pump();
    });
  });

  group('hallazgo 3: la casa', () {
    testWidgets('la cuenta de la casa dice «Sacaste» y no tiene «Me pagó» ni «Debe»', (tester) async {
      late String propia;
      await tester.runAsync(() async {
        await datos();
        propia = await libro.cuentaPropia();
        await libro.registrarSalida(arroz, 2, tipo: TipoSalida.consumoPropio, cuentaId: propia);
      });
      await abrir(tester, PantallaCuenta(cuenta: CuentaVista(propia, 'Para mí', true)));
      await esperar(tester);
      expect(texto(tester, 'rotulo_saldo'), 'Sacaste');
      expect(texto(tester, 'saldo'), 'Bs 20,00');
      expect(llave('me_pago'), findsNothing);
      expect(llave('anotar_fiado_cuenta'), findsNothing);
      expect(find.text('Debe'), findsNothing);
      // Lo ya anotado se sigue viendo y se puede anular.
      expect(find.text('Para la casa · 2 Arroz'), findsOneWidget);
      expect(find.text('Anular'), findsOneWidget);
    });
  });

  group('hallazgo 1: Caja y Historial', () {
    testWidgets('la caja dice desde cuándo, lista solo ese tramo con día y hora, y separa lo que no toca el cajón', (tester) async {
      await tester.runAsync(() async {
        await datos();
        reloj = DateTime(2026, 12, 14, 9).millisecondsSinceEpoch; // lunes 14
        await libro.registrarVentaVarios({arroz: 9}); // antes del conteo
        reloj += 1000;
        await libro.registrarConteoCaja(10000);
        reloj = DateTime(2026, 12, 15, 10, 30).millisecondsSinceEpoch;
        await libro.registrarVentaVarios({arroz: 2});
        await libro.registrarFiado(juan, cantidades: {arroz: 1});
        await libro.registrarGasto(300, nota: 'Luz');
        reloj = ahora;
      });
      await abrir(tester, const PantallaCajaHoy());
      await esperar(tester);
      expect(texto(tester, 'caja_esperada'), 'Bs 117,00');
      expect(texto(tester, 'desde_conteo'), contains('Desde que contaste el lunes 14'));
      expect(find.text('Entró o salió plata del cajón'), findsOneWidget);
      expect(find.text('No tocó el cajón (QR, fiado, casa)'), findsOneWidget);
      expect(find.textContaining('mar 15 · 10:30'), findsWidgets);
      expect(find.text('Venta · 9 Arroz'), findsNothing); // es de antes del conteo
    });

    testWidgets('el historial llama «Vendido» al filtro de todo', (tester) async {
      await tester.runAsync(() async {
        await datos();
        await libro.registrarVentaVarios({arroz: 1});
      });
      await abrir(tester, const PantallaHistorial());
      await esperar(tester);
      expect(find.text('Vendido'), findsOneWidget);
      expect(find.text('Todo'), findsNothing);
      expect(texto(tester, 'total_todo'), 'Bs 10,00');
    });
  });
}
