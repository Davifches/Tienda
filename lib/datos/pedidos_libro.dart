part of 'libro.dart';

/// Un renglón de un pedido o de una llegada. En un pedido, [cantidad] NULL = no dijo cuántos.
class RenglonMercaderia {
  RenglonMercaderia(this.productoId, this.nombre, this.cantidad, {this.fotoRuta});
  final String productoId, nombre;
  final int? cantidad;
  final String? fotoRuta;
}

/// Un pedido a un proveedor. Está [abierto] hasta que llega o dice que ya no viene.
class PedidoVista {
  PedidoVista({
    required this.id,
    required this.fecha,
    required this.renglones,
    required this.llego,
    required this.cancelado,
    this.proveedor,
    this.paraCuando,
    this.nota,
  });
  final String id;
  final String? proveedor, nota;
  final int fecha;
  final int? paraCuando;
  final List<RenglonMercaderia> renglones;
  final bool llego, cancelado;
  bool get abierto => !llego && !cancelado;
}

/// Mercadería que llegó, con todos sus productos.
class LlegadaVista {
  LlegadaVista({
    required this.id,
    required this.fecha,
    required this.renglones,
    required this.anulada,
    this.proveedor,
    this.nota,
    this.pagadoCentavos,
  });
  final String id;
  final String? proveedor, nota;
  final int fecha;
  final List<RenglonMercaderia> renglones;
  final bool anulada;

  /// Lo que salió de la caja por esta llegada. NULL = no anotó ningún pago.
  final int? pagadoCentavos;
}

String? _oNada(String? s) => s == null || s.trim().isEmpty ? null : s.trim();

extension PedidosDeLibro on Libro {
  /// Anota lo que pidió. No suma stock ni sale de la caja. Cantidad NULL = no sabe cuántos.
  Future<String> registrarPedido(
    Map<String, int?> lineas, {
    String? proveedor,
    int? paraCuando,
    String? nota,
  }) async {
    if (lineas.isEmpty) throw ReglaRota('Elegí qué pediste.');
    if (lineas.values.any((n) => n != null && n <= 0)) {
      throw ReglaRota('La cantidad tiene que ser 1 o más.');
    }
    return db.transaction(() async {
      final id = _nuevoId(), ahora = _reloj();
      await db.customInsert(
        'INSERT INTO pedidos (id, proveedor, fecha, para_cuando, nota, creado_en) VALUES (?, ?, ?, ?, ?, ?)',
        variables: [
          Variable.withString(id),
          Variable<String>(_oNada(proveedor)),
          Variable.withInt(ahora),
          Variable<int>(paraCuando),
          Variable<String>(_oNada(nota)),
          Variable.withInt(ahora),
        ],
        updates: {db.pedidos},
      );
      for (final e in lineas.entries) {
        await db.customInsert(
          'INSERT INTO pedido_lineas (id, pedido_id, producto_id, cantidad, creado_en) VALUES (?, ?, ?, ?, ?)',
          variables: [
            Variable.withString(_nuevoId()),
            Variable.withString(id),
            Variable.withString(e.key),
            Variable<int>(e.value),
            Variable.withInt(ahora),
          ],
          updates: {db.pedidoLineas},
        );
      }
      return id;
    });
  }

  /// Pedidos, del más nuevo al más viejo. [soloAbiertos]: los que todavía espera.
  Future<List<PedidoVista>> pedidos({bool soloAbiertos = true, String? id}) async {
    final filas = await db
        .customSelect(
          'SELECT p.id, p.proveedor, p.nota, p.fecha, p.para_cuando, '
          'EXISTS (SELECT 1 FROM llegadas l WHERE l.pedido_id = p.id '
          'AND NOT EXISTS (SELECT 1 FROM llegada_anulaciones a WHERE a.llegada_id = l.id)) AS llego, '
          'EXISTS (SELECT 1 FROM pedido_cancelaciones x WHERE x.pedido_id = p.id) AS cancelado '
          'FROM pedidos p ${id == null ? '' : 'WHERE p.id = ?'} '
          'ORDER BY p.fecha DESC, p.creado_en DESC, p.rowid DESC',
          variables: [if (id != null) Variable.withString(id)],
          readsFrom: {db.pedidos, db.pedidoLineas, db.llegadas, db.llegadaAnulaciones, db.pedidoCancelaciones},
        )
        .get();
    return [
      for (final f in filas)
        if (!soloAbiertos || (f.read<int>('llego') == 0 && f.read<int>('cancelado') == 0))
          PedidoVista(
            id: f.read<String>('id'),
            proveedor: f.read<String?>('proveedor'),
            nota: f.read<String?>('nota'),
            fecha: f.read<int>('fecha'),
            paraCuando: f.read<int?>('para_cuando'),
            llego: f.read<int>('llego') == 1,
            cancelado: f.read<int>('cancelado') == 1,
            renglones: await _renglones('pedido', f.read<String>('id')),
          ),
    ];
  }

  Future<List<RenglonMercaderia>> _renglones(String de, String id) async {
    final filas = await db
        .customSelect(
          'SELECT x.producto_id AS pid, x.cantidad AS n, p.nombre, p.foto_ruta FROM ${de}_lineas x '
          'JOIN productos p ON p.id = x.producto_id WHERE x.${de}_id = ? ORDER BY x.rowid',
          variables: [Variable.withString(id)],
        )
        .get();
    return [
      for (final r in filas)
        RenglonMercaderia(
          r.read<String>('pid'),
          r.read<String>('nombre'),
          r.read<int?>('n'),
          fotoRuta: r.read<String?>('foto_ruta'),
        ),
    ];
  }

  Future<PedidoVista> _pedidoAbierto(String id) async {
    final p = await pedidos(soloAbiertos: false, id: id);
    if (p.isEmpty) throw ReglaRota('Ese pedido no existe.');
    if (!p.single.abierto) throw ReglaRota('Ese pedido ya está cerrado.');
    return p.single;
  }

  /// «Ya no viene». Queda en la lista de pedidos viejos.
  Future<void> cancelarPedido(String pedidoId) => db.transaction(() async {
    await _pedidoAbierto(pedidoId);
    final ahora = _reloj();
    await db.customInsert(
      'INSERT INTO pedido_cancelaciones (id, pedido_id, fecha, creado_en) VALUES (?, ?, ?, ?)',
      variables: [
        Variable.withString(_nuevoId()),
        Variable.withString(pedidoId),
        Variable.withInt(ahora),
        Variable.withInt(ahora),
      ],
      updates: {db.pedidoCancelaciones},
    );
  });

  /// Llegó mercadería: varios productos juntos y, si pagó de la caja, el total en UN solo movimiento.
  /// Suma al stock de lo que ya está contado; lo que nunca se contó sigue sin saberse (regla 4).
  /// [pagadoCentavos] NULL = no sale nada de la caja (todavía no pagó).
  Future<String> registrarLlegada(
    Map<String, int> lineas, {
    String? pedidoId,
    String? proveedor,
    int? pagadoCentavos,
    String? nota,
  }) async {
    if (lineas.isEmpty) throw ReglaRota('Elegí qué llegó.');
    if (lineas.values.any((n) => n <= 0)) {
      throw ReglaRota('La cantidad tiene que ser 1 o más.');
    }
    if (pagadoCentavos != null && pagadoCentavos <= 0) {
      throw ReglaRota('Escribí cuánto pagaste.');
    }
    return db.transaction(() async {
      var quien = _oNada(proveedor);
      if (pedidoId != null) {
        final p = await _pedidoAbierto(pedidoId);
        quien ??= p.proveedor;
      }
      final id = _nuevoId(), ahora = _reloj();
      await db.customInsert(
        'INSERT INTO llegadas (id, pedido_id, proveedor, fecha, nota, creado_en) VALUES (?, ?, ?, ?, ?, ?)',
        variables: [
          Variable.withString(id),
          Variable<String>(pedidoId),
          Variable<String>(quien),
          Variable.withInt(ahora),
          Variable<String>(_oNada(nota)),
          Variable.withInt(ahora),
        ],
        updates: {db.llegadas},
      );
      for (final e in lineas.entries) {
        await db.customInsert(
          'INSERT INTO llegada_lineas (id, llegada_id, producto_id, cantidad, creado_en) VALUES (?, ?, ?, ?, ?)',
          variables: [
            Variable.withString(_nuevoId()),
            Variable.withString(id),
            Variable.withString(e.key),
            Variable.withInt(e.value),
            Variable.withInt(ahora),
          ],
          updates: {db.llegadaLineas},
        );
      }
      if (pagadoCentavos != null) {
        await _insertar(
          tipo: 'compra',
          monto: pagadoCentavos,
          grupoId: id,
          nota: quien == null ? 'Llegó mercadería' : 'Llegó mercadería de $quien',
        );
      }
      return id;
    });
  }

  /// Llegadas entre [desde] (incluido) y [hasta] (excluido), de la más nueva a la más vieja.
  Future<List<LlegadaVista>> llegadasEntre(int desde, int hasta) async {
    final filas = await db
        .customSelect(
          'SELECT l.id, l.proveedor, l.nota, l.fecha, '
          'EXISTS (SELECT 1 FROM llegada_anulaciones a WHERE a.llegada_id = l.id) AS anulada, '
          "(SELECT m.monto_centavos FROM movimientos m WHERE m.grupo_id = l.id AND m.tipo = 'compra') AS pagado "
          'FROM llegadas l WHERE l.fecha >= ? AND l.fecha < ? ORDER BY l.fecha DESC, l.creado_en DESC, l.rowid DESC',
          variables: [Variable.withInt(desde), Variable.withInt(hasta)],
          readsFrom: {db.llegadas, db.llegadaLineas, db.llegadaAnulaciones, db.movimientos},
        )
        .get();
    return [
      for (final f in filas)
        LlegadaVista(
          id: f.read<String>('id'),
          proveedor: f.read<String?>('proveedor'),
          nota: f.read<String?>('nota'),
          fecha: f.read<int>('fecha'),
          anulada: f.read<int>('anulada') == 1,
          pagadoCentavos: f.read<int?>('pagado'),
          renglones: await _renglones('llegada', f.read<String>('id')),
        ),
    ];
  }

  /// Anula una llegada entera: deja de sumar stock y, si pagó, se anula también ese pago.
  /// El pedido vuelve a quedar esperando.
  Future<void> anularLlegada(String llegadaId, String motivo) async {
    if (motivo.trim().isEmpty) throw ReglaRota('Escribí por qué se anula.');
    await db.transaction(() async {
      final pago = await db
          .customSelect(
            "SELECT id FROM movimientos_vigentes WHERE grupo_id = ? AND tipo = 'compra'",
            variables: [Variable.withString(llegadaId)],
          )
          .getSingleOrNull();
      if (pago != null) {
        await _anular(pago.read<String>('id'), motivo); // anula también la llegada
      } else if (!await _anularLlegadaSola(llegadaId, motivo)) {
        throw ReglaRota('Eso no existe o ya está anulado.');
      }
    });
  }

  /// false = ese id no es una llegada, o ya está anulada.
  Future<bool> _anularLlegadaSola(String id, String motivo) async {
    final hay = await db
        .customSelect(
          'SELECT 1 FROM llegadas l WHERE l.id = ? '
          'AND NOT EXISTS (SELECT 1 FROM llegada_anulaciones a WHERE a.llegada_id = l.id)',
          variables: [Variable.withString(id)],
        )
        .getSingleOrNull();
    if (hay == null) return false;
    final ahora = _reloj();
    await db.customInsert(
      'INSERT INTO llegada_anulaciones (id, llegada_id, motivo, fecha, creado_en) VALUES (?, ?, ?, ?, ?)',
      variables: [
        Variable.withString(_nuevoId()),
        Variable.withString(id),
        Variable.withString(motivo.trim()),
        Variable.withInt(ahora),
        Variable.withInt(ahora),
      ],
      updates: {db.llegadaAnulaciones},
    );
    return true;
  }
}
