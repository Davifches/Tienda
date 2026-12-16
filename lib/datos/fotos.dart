// Lo que la abuela decidió sobre las fotos. Se guarda en `ajustes`, una clave por producto:
//   foto:<id>            1 = lista (dijo que sí o sacó una) · 2 = quitada (se ve el dibujo)
//   foto_despues:<id>    cuándo tocó «Después»: vuelve a aparecer al final
//   foto_pendiente:<id>  se abrió la cámara para este producto (por si Android cierra la app)
import 'package:drift/drift.dart';

import 'base_datos.dart';
import 'libro.dart';

enum MarcaFoto {
  lista(1),
  quitada(2);

  const MarcaFoto(this.valor);
  final int valor;

  static MarcaFoto? de(int? v) => switch (v) {
    1 => lista,
    2 => quitada,
    _ => null,
  };
}

/// Fotos que no se muestran: la del catálogo (por código) y la propia (por archivo).
class FotosOcultas {
  const FotosOcultas({this.codigos = const {}, this.rutas = const {}});
  final Set<String> codigos;
  final Set<String> rutas;

  static const ninguna = FotosOcultas();
}

class AvanceFotos {
  const AvanceFotos(this.listos, this.total);
  final int listos;
  final int total;

  bool get terminado => listos >= total;
  String get texto => '$listos de $total listos';
}

class RepasoFotos {
  const RepasoFotos(this.pendientes, this.todos, this.marcas, this.avance);

  /// Lo que falta, en el orden en que se muestra.
  final List<ProductoVista> pendientes;
  final Map<String, ProductoVista> todos;
  final Map<String, MarcaFoto> marcas;
  final AvanceFotos avance;
}

const _foto = 'foto:';
const _despues = 'foto_despues:';
const _pendiente = 'foto_pendiente:';

class Fotos {
  Fotos(this.libro, {required this._reloj});

  final Libro libro;
  final int Function() _reloj;
  BaseDatos get db => libro.db;

  Future<Map<String, int>> _leer(String prefijo) async {
    final filas = await db
        .customSelect(
          'SELECT clave, valor FROM ajustes WHERE substr(clave, 1, ?) = ?',
          variables: [
            Variable.withInt(prefijo.length),
            Variable.withString(prefijo),
          ],
          readsFrom: {db.ajustes},
        )
        .get();
    return {
      for (final f in filas)
        f.read<String>('clave').substring(prefijo.length): f.read<int>('valor'),
    };
  }

  Future<void> _poner(String clave, int valor) => db.customInsert(
    'INSERT OR REPLACE INTO ajustes (clave, valor) VALUES (?, ?)',
    variables: [Variable.withString(clave), Variable.withInt(valor)],
    updates: {db.ajustes},
  );

  Future<void> _borrar(String clave) => db.customUpdate(
    'DELETE FROM ajustes WHERE clave = ?',
    variables: [Variable.withString(clave)],
    updates: {db.ajustes},
    updateKind: UpdateKind.delete,
  );

  Future<Map<String, MarcaFoto>> marcas() async => {
    for (final e in (await _leer(_foto)).entries)
      e.key: ?MarcaFoto.de(e.value),
  };

  /// null = sin decidir.
  Future<void> marcar(String id, MarcaFoto? marca) =>
      marca == null ? _borrar('$_foto$id') : _poner('$_foto$id', marca.valor);

  Future<void> dejarParaDespues(String id) => _poner('$_despues$id', _reloj());

  /// La foto que sacó o eligió ella. Cuenta como lista.
  Future<void> fotoNueva(String id, String ruta) => db.transaction(() async {
    await libro.ponerFoto(id, ruta);
    await marcar(id, MarcaFoto.lista);
  });

  /// Vuelve a la foto que trae la app (también después de quitarla).
  Future<void> usarCatalogo(String id) => db.transaction(() async {
    await libro.ponerFoto(id, null);
    await marcar(id, MarcaFoto.lista);
  });

  Future<List<ProductoVista>> _enVenta() => libro.buscarProductos(
    '',
    estados: {EstadoProducto.activo, EstadoProducto.pendienteVerificar},
  );

  static bool _listo(ProductoVista p, Map<String, MarcaFoto> marcas) =>
      marcas.containsKey(p.id) || p.fotoRuta != null;

  Future<AvanceFotos> avance() async {
    final todos = await _enVenta();
    final m = await marcas();
    return AvanceFotos(todos.where((p) => _listo(p, m)).length, todos.length);
  }

  /// Primero lo que más se vende; lo dejado para después, al final.
  Future<RepasoFotos> repaso() async {
    final todos = await _enVenta();
    final m = await marcas();
    final despues = await _leer(_despues);
    final vendidos = {
      for (final (i, v) in (await libro.masVendidos(limite: 100000)).indexed)
        v.id: i,
    };
    final orden = {for (final (i, p) in todos.indexed) p.id: i};
    final pendientes = todos.where((p) => !_listo(p, m)).toList()
      ..sort((a, b) {
        var c = (despues[a.id] ?? 0).compareTo(despues[b.id] ?? 0);
        if (c != 0) return c;
        c = (vendidos[a.id] ?? 1 << 30).compareTo(vendidos[b.id] ?? 1 << 30);
        return c != 0 ? c : orden[a.id]!.compareTo(orden[b.id]!);
      });
    return RepasoFotos(
      pendientes,
      {for (final p in todos) p.id: p},
      m,
      AvanceFotos(todos.length - pendientes.length, todos.length),
    );
  }

  Future<FotosOcultas> ocultas() async {
    final filas = await db
        .customSelect(
          'SELECT p.codigo_origen AS codigo, p.foto_ruta AS ruta FROM ajustes a '
          'JOIN productos p ON a.clave = ? || p.id WHERE a.valor = ?',
          variables: [
            Variable.withString(_foto),
            Variable.withInt(MarcaFoto.quitada.valor),
          ],
          readsFrom: {db.ajustes, db.productos},
        )
        .get();
    return FotosOcultas(
      codigos: {for (final f in filas) ?f.read<String?>('codigo')},
      rutas: {for (final f in filas) ?f.read<String?>('ruta')},
    );
  }

  Future<void> esperarCamara(String id) => _poner('$_pendiente$id', _reloj());

  /// El producto para el que se abrió la cámara y nunca volvió (o null).
  Future<String?> camaraPendiente() async {
    final p = (await _leer(_pendiente)).entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return p.isEmpty ? null : p.first.key;
  }

  Future<void> camaraCerrada() async {
    for (final id in (await _leer(_pendiente)).keys) {
      await _borrar('$_pendiente$id');
    }
  }
}
