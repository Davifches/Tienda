import 'package:flutter_test/flutter_test.dart';
import 'package:tienda/datos/estadisticas.dart';
import 'package:tienda/datos/libro.dart';
import 'package:tienda/datos/orden.dart';

ProductoVista p(String nombre, {String? id, int? precio}) => ProductoVista(
  id: id ?? nombre,
  nombre: nombre,
  unidad: 'u',
  estado: EstadoProducto.activo,
  favorito: false,
  precioVenta: precio,
);

VendidoDetalle vendido(
  String nombre, {
  required int cantidad,
  required int centavos,
  required int primera,
  required int ultima,
}) => VendidoDetalle(
  nombre: nombre,
  cantidad: cantidad,
  centavos: centavos,
  billetesCentavos: centavos,
  qrCentavos: 0,
  fiadoCentavos: 0,
  primeraFecha: primera,
  ultimaFecha: ultima,
);

void main() {
  test('tamanoDe saca mililitros o gramos, y NULL si no hay', () {
    expect(tamanoDe('2 L'), 2000);
    expect(tamanoDe('2,5 lt'), 2500);
    expect(tamanoDe('500 ml'), 500);
    expect(tamanoDe('130 g'), 130);
    expect(tamanoDe('1 kg'), 1000);
    expect(tamanoDe('2 litros'), 2000);
    expect(tamanoDe('Coca-Cola 250ml'), 250);
    expect(tamanoDe('1 kilo'), 1000);
    expect(tamanoDe('500 gramos'), 500);
    expect(tamanoDe('1,5 L'), 1500);
    expect(tamanoDe('2l'), 2000);
    expect(tamanoDe('Coca-Cola'), isNull);
    expect(tamanoDe('2 larga'), isNull);
    expect(tamanoDe('Pack 12'), isNull);
  });

  test('ordenar es estable, manda el nombre sin tildes y lo desconocido va al final', () {
    final acido = p('Ácido', id: '1');
    final arroz = p('arroz', id: '2');
    final oscar = p('Óscar', id: '3');
    expect(
      ordenar([oscar, arroz, acido], Orden.abecedario).map((e) => e.id),
      ['1', '2', '3'],
    );

    final a = p('Arroz', id: 'a');
    final b = p('Arroz', id: 'b');
    expect(ordenar([a, b], Orden.abecedario).map((e) => e.id), ['a', 'b']);
    expect(ordenar([b, a], Orden.abecedario).map((e) => e.id), ['b', 'a']);

    expect(
      ordenar(
        [p('Caro', id: 'c', precio: 500), p('Sin', id: 's'), p('Barato', id: 'b', precio: 100)],
        Orden.precio,
      ).map((e) => e.id),
      ['b', 'c', 's'],
    );
    expect(
      ordenar(
        [p('Agua 500 ml', id: 'm'), p('Agua 2 L', id: 'l'), p('Agua', id: 'n')],
        Orden.tamano,
      ).map((e) => e.id),
      ['l', 'm', 'n'],
    );
    expect(
      ordenar(
        [p('Poco', id: 'p'), p('Mucho', id: 'm'), p('Nada', id: 'n')],
        Orden.masVendidos,
        vendidos: {'p': 1, 'm': 9},
      ).map((e) => e.id),
      ['m', 'p', 'n'],
    );
    expect(
      ordenar(
        [p('Viejo', id: 'v'), p('Nuevo', id: 'n'), p('Nunca', id: 'x')],
        Orden.vendidosHacePoco,
        ultimaVenta: {'v': 100, 'n': 300},
      ).map((e) => e.id),
      ['n', 'v', 'x'],
    );
    expect(
      ordenar(
        [p('A', id: 'a'), p('B', id: 'b'), p('C', id: 'c')],
        Orden.masHay,
        stock: {'a': null, 'b': 2, 'c': 5},
      ).map((e) => e.id),
      ['c', 'b', 'a'],
    );
  });

  test('al buscar, lo que empieza va primero y el más grande antes', () {
    final lista = [
      p('Inca Kola 3 L'),
      p('Coca-Cola 500 ml'),
      p('Coca-Cola'),
      p('Coca-Cola 2 L'),
    ];
    expect(
      ordenarAlBuscar(lista, 'coca').map((e) => e.nombre),
      ['Coca-Cola 2 L', 'Coca-Cola 500 ml', 'Coca-Cola', 'Inca Kola 3 L'],
    );
  });

  test('lo vendido se puede ordenar y el empate cae por nombre', () {
    final pan = vendido('Pan', cantidad: 2, centavos: 500, primera: 10, ultima: 40);
    final leche = vendido('Leche', cantidad: 5, centavos: 200, primera: 30, ultima: 30);
    final agua = vendido('Água', cantidad: 5, centavos: 200, primera: 20, ultima: 50);
    expect(
      ordenarVendido([pan, leche, agua], OrdenVendido.masUnidades).map((e) => e.nombre),
      ['Água', 'Leche', 'Pan'],
    );
    expect(
      ordenarVendido([leche, pan], OrdenVendido.masPlata).map((e) => e.nombre),
      ['Pan', 'Leche'],
    );
    expect(
      ordenarVendido([pan, agua, leche], OrdenVendido.ultimo).map((e) => e.nombre),
      ['Água', 'Pan', 'Leche'],
    );
    expect(
      ordenarVendido([pan, agua, leche], OrdenVendido.primero).map((e) => e.nombre),
      ['Pan', 'Água', 'Leche'],
    );
    expect(
      ordenarVendido([pan, agua], OrdenVendido.abecedario).map((e) => e.nombre),
      ['Água', 'Pan'],
    );
  });
}
