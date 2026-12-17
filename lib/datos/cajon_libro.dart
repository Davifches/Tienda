part of 'libro.dart';

/// Plata que entra o sale de la caja sin ser venta, cobro, compra ni gasto (v9).
enum QuePlata { puso, saco, presto, devolvio }

/// Una anotación de plata de la caja, para la pantalla.
class PlataCajonVista {
  PlataCajonVista({
    required this.id,
    required this.que,
    required this.centavos,
    required this.fecha,
    required this.anulada,
    this.cuenta,
    this.nota,
  });
  final String id;
  final QuePlata que;
  final int centavos, fecha;
  final bool anulada;

  /// A quién le prestó o quién le devolvió.
  final String? cuenta;
  final String? nota;

  /// + entra, − sale, 0 si está anulada.
  int get efecto => anulada
      ? 0
      : (que == QuePlata.puso || que == QuePlata.devolvio ? centavos : -centavos);
}

/// Un momento del día en que la tienda abrió o cerró.
class MomentoTienda {
  MomentoTienda({required this.abre, required this.fecha, required this.conConteo});
  final bool abre;
  final int fecha;

  /// false = salió un rato o volvió, sin contar la plata.
  final bool conConteo;
}

extension CajonDeLibro on Libro {
  /// Anota plata que puso, sacó, prestó o le devolvieron. [billetes] = con cuáles, si lo dijo: tienen que
  /// sumar justo. Un préstamo va a nombre de una persona y no se mezcla con lo que debe de fiado.
  Future<String> registrarPlataCajon(
    QuePlata que,
    int centavos, {
    String? cuentaId,
    Map<int, int>? billetes,
    String? nota,
  }) async {
    if (centavos <= 0) throw ReglaRota('Poné cuánta plata fue.');
    final b = {
      for (final e in (billetes ?? const <int, int>{}).entries)
        if (e.value != 0) e.key: e.value,
    };
    if (b.isNotEmpty) {
      if (b.keys.any((d) => !denominacionesCentavos.contains(d)) ||
          b.values.any((n) => n < 0)) {
        throw ReglaRota('Ese billete o moneda no existe.');
      }
      if (sumaPiezas(b) != centavos) {
        throw ReglaRota('Los billetes no suman ese monto.');
      }
    }
    final conPersona = que == QuePlata.presto || que == QuePlata.devolvio;
    return db.transaction(() async {
      if (conPersona) {
        if (cuentaId == null) throw ReglaRota('Falta elegir a quién.');
        if (await _tipoCuenta(cuentaId) != 'cliente') {
          throw ReglaRota('Elegí a una persona.');
        }
        if (que == QuePlata.devolvio && centavos > await prestadoA(cuentaId)) {
          throw ReglaRota('Es más de lo que le prestaste.');
        }
      }
      final id = _nuevoId();
      final ahora = _reloj();
      await _insertarPlata(
        id,
        que.name,
        centavos,
        ahora,
        cuentaId: conPersona ? cuentaId : null,
        nota: nota,
      );
      for (final e in b.entries) {
        await db.customInsert(
          'INSERT INTO plata_cajon_billetes (id, plata_id, denominacion_centavos, cantidad, creado_en) '
          'VALUES (?, ?, ?, ?, ?)',
          variables: [
            Variable.withString(_nuevoId()),
            Variable.withString(id),
            Variable.withInt(e.key),
            Variable.withInt(e.value),
            Variable.withInt(ahora),
          ],
          updates: {db.plataCajonBilletes},
        );
      }
      return id;
    });
  }

  Future<void> _insertarPlata(
    String id,
    String que,
    int centavos,
    int ahora, {
    String? cuentaId,
    String? anulaId,
    String? motivo,
    String? nota,
  }) => db.customInsert(
    'INSERT INTO plata_cajon (id, que, centavos, cuenta_id, anula_id, motivo, nota, fecha, usuario, creado_en) '
    'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
    variables: [
      Variable.withString(id),
      Variable.withString(que),
      Variable.withInt(centavos),
      Variable<String>(cuentaId),
      Variable<String>(anulaId),
      Variable<String>(motivo),
      Variable<String>(nota),
      Variable.withInt(ahora),
      Variable.withString(Usuario.abuela.name),
      Variable.withInt(ahora),
    ],
    updates: {db.plataCajon},
  );

  /// Corrige una anotación de plata sin borrarla.
  Future<void> anularPlataCajon(String id, String motivo) async {
    if (motivo.trim().isEmpty) throw ReglaRota('Escribí por qué se anula.');
    await db.transaction(() async {
      final f = await db
          .customSelect(
            'SELECT que, centavos, cuenta_id FROM plata_cajon_vigente WHERE id = ?',
            variables: [Variable.withString(id)],
          )
          .getSingleOrNull();
      if (f == null) throw ReglaRota('Eso no existe o ya está anulado.');
      final centavos = f.read<int>('centavos');
      if (f.read<String>('que') == 'presto' &&
          await prestadoA(f.read<String>('cuenta_id')) < centavos) {
        throw ReglaRota('Ya te devolvió una parte. Anulá primero esa devolución.');
      }
      await _insertarPlata(
        _nuevoId(),
        'anulacion',
        centavos,
        _reloj(),
        anulaId: id,
        motivo: motivo.trim(),
      );
    });
  }

  /// Lo que esa persona todavía no devolvió de los préstamos (no incluye el fiado).
  Future<int> prestadoA(String cuentaId) async =>
      (await db
              .customSelect(
                "SELECT coalesce(sum(CASE que WHEN 'presto' THEN centavos WHEN 'devolvio' THEN -centavos "
                'ELSE 0 END), 0) AS n FROM plata_cajon_vigente WHERE cuenta_id = ?',
                variables: [Variable.withString(cuentaId)],
                readsFrom: {db.plataCajon},
              )
              .getSingle())
          .read<int>('n');

  /// Quiénes deben plata prestada, del que más debe al que menos.
  Future<List<SaldoCuenta>> prestamosPendientes() async {
    final r = <SaldoCuenta>[];
    for (final c in await cuentasClientes()) {
      final n = await prestadoA(c.id);
      if (n > 0) r.add(SaldoCuenta(c, n));
    }
    r.sort((a, b) => b.saldoCentavos.compareTo(a.saldoCentavos));
    return r;
  }

  /// Plata puesta, sacada, prestada y devuelta entre [desde] (incluido) y [hasta] (excluido), de la más
  /// nueva a la más vieja. Las anuladas vienen marcadas.
  Future<List<PlataCajonVista>> plataCajonEntre(int desde, int hasta) async {
    final filas = await db
        .customSelect(
          'SELECT p.id, p.que, p.centavos, p.fecha, p.nota, c.nombre AS cuenta, '
          'EXISTS (SELECT 1 FROM plata_cajon a WHERE a.anula_id = p.id) AS anulada '
          'FROM plata_cajon p LEFT JOIN cuentas c ON c.id = p.cuenta_id '
          "WHERE p.que <> 'anulacion' AND p.fecha >= ? AND p.fecha < ? "
          'ORDER BY p.fecha DESC, p.creado_en DESC, p.rowid DESC',
          variables: [Variable.withInt(desde), Variable.withInt(hasta)],
          readsFrom: {db.plataCajon, db.cuentas},
        )
        .get();
    return [
      for (final f in filas)
        PlataCajonVista(
          id: f.read<String>('id'),
          que: QuePlata.values.byName(f.read<String>('que')),
          centavos: f.read<int>('centavos'),
          fecha: f.read<int>('fecha'),
          anulada: f.read<int>('anulada') == 1,
          cuenta: f.read<String?>('cuenta'),
          nota: f.read<String?>('nota'),
        ),
    ];
  }

  /// Qué billetes y monedas hay más o menos ahora: el último conteo por billetes y todo lo de después.
  /// NULL = no se sabe (nunca contó, contó solo el total, o salió más de lo que había).
  /// El total es siempre igual a [cajaEsperada]; con qué billete pagaron es lo más probable.
  Future<Cajon?> cajonEstimado() async {
    final c = await db
        .customSelect(
          'SELECT id, centavos, fecha FROM conteos_caja ORDER BY fecha DESC, creado_en DESC, rowid DESC LIMIT 1',
          readsFrom: {db.conteosCaja},
        )
        .getSingleOrNull();
    if (c == null) return null;
    final filas = await db
        .customSelect(
          'SELECT denominacion_centavos AS d, cantidad AS n FROM conteo_billetes WHERE conteo_id = ?',
          variables: [Variable.withString(c.read<String>('id'))],
          readsFrom: {db.conteoBilletes},
        )
        .get();
    final contados = {for (final f in filas) f.read<int>('d'): f.read<int>('n')};
    if (sumaPiezas(contados) != c.read<int>('centavos')) return null;
    final rango = [
      Variable.withInt(c.read<int>('fecha')),
      Variable.withInt(_reloj()),
    ];
    const pago =
        'SELECT pv.recibido_centavos FROM pagos_venta pv WHERE pv.grupo_id = v.grupo_id ORDER BY pv.rowid';
    final movs = await db
        .customSelect(
          'SELECT v.tipo, sum(v.monto_centavos) AS monto, min(v.fecha) AS fecha, min(v.creado_en) AS creado, '
          'min(m.rowid) AS fila, ($pago LIMIT 1) AS primero, ($pago DESC LIMIT 1) AS ultimo '
          'FROM movimientos_vigentes v JOIN movimientos m ON m.id = v.id '
          "WHERE v.tipo IN ('venta', 'cobro', 'compra', 'gasto') AND m.revisar_fecha = 0 "
          'AND v.fecha > ? AND v.fecha <= ? '
          "AND NOT EXISTS (SELECT 1 FROM medios_pago mp WHERE mp.movimiento_id = v.id AND mp.medio = 'qr') "
          'GROUP BY v.tipo, coalesce(v.grupo_id, v.id)',
          variables: rango,
          readsFrom: {db.movimientos, db.mediosPago, db.pagosVenta},
        )
        .get();
    final plata = await db
        .customSelect(
          'SELECT p.id, p.que, p.centavos AS monto, p.fecha, p.creado_en AS creado FROM plata_cajon_vigente p '
          'WHERE p.fecha > ? AND p.fecha <= ?',
          variables: rango,
          readsFrom: {db.plataCajon},
        )
        .get();
    final con = <String, Map<int, int>>{};
    if (plata.isNotEmpty) {
      final b = await db
          .customSelect(
            'SELECT plata_id AS id, denominacion_centavos AS d, cantidad AS n FROM plata_cajon_billetes',
            readsFrom: {db.plataCajonBilletes},
          )
          .get();
      for (final f in b) {
        (con[f.read<String>('id')] ??= {})[f.read<int>('d')] = f.read<int>('n');
      }
    }

    Cajon? movimiento(Cajon caja, QueryRow m) {
      final monto = m.read<int>('monto');
      final tipo = m.read<String>('tipo');
      final ultimo = m.read<int?>('ultimo');
      if (tipo == 'venta' && ultimo != null && ultimo >= monto) {
        return caja
            .entra(ultimo, piezasDelPago(m.read<int>('primero'), ultimo))
            .sale(ultimo - monto);
      }
      return tipo == 'venta' || tipo == 'cobro' ? caja.entra(monto) : caja.sale(monto);
    }

    Cajon? mano(Cajon caja, QueryRow p) {
      final monto = p.read<int>('monto');
      final b = con[p.read<String>('id')];
      final que = p.read<String>('que');
      return que == 'puso' || que == 'devolvio' ? caja.entra(monto, b) : caja.sale(monto, b);
    }

    final pasos = [
      for (final m in movs) (fila: m, orden: m.read<int>('fila'), hacer: movimiento),
      for (final p in plata) (fila: p, orden: 0, hacer: mano),
    ]..sort((a, b) {
        var r = a.fila.read<int>('fecha').compareTo(b.fila.read<int>('fecha'));
        if (r == 0) r = a.fila.read<int>('creado').compareTo(b.fila.read<int>('creado'));
        return r == 0 ? a.orden.compareTo(b.orden) : r;
      });
    Cajon? caja = Cajon(contados);
    for (final p in pasos) {
      caja = p.hacer(caja!, p.fila);
      if (caja == null) return null;
    }
    return caja;
  }

  // ===== Salió un rato =====

  /// «Salgo un rato» o «Ya volví». No cuenta la plata ni la cambia.
  Future<void> registrarPausa({required bool salio}) async {
    final ahora = _reloj();
    await db.customInsert(
      'INSERT INTO pausas (id, que, fecha, creado_en) VALUES (?, ?, ?, ?)',
      variables: [
        Variable.withString(_nuevoId()),
        Variable.withString(salio ? 'salio' : 'volvio'),
        Variable.withInt(ahora),
        Variable.withInt(ahora),
      ],
      updates: {db.pausas},
    );
  }

  /// Desde cuándo está afuera, si salió un rato y todavía no volvió.
  Future<int?> _afueraDesde(int desde, int hasta) async {
    final f = await db
        .customSelect(
          'SELECT que, fecha FROM pausas WHERE fecha >= ? AND fecha < ? '
          'ORDER BY fecha DESC, creado_en DESC, rowid DESC LIMIT 1',
          variables: [Variable.withInt(desde), Variable.withInt(hasta)],
          readsFrom: {db.pausas},
        )
        .getSingleOrNull();
    if (f == null || f.read<String>('que') != 'salio') return null;
    return f.read<int>('fecha');
  }

  /// Cuándo abrió, salió, volvió y cerró ese día, en orden.
  Future<List<MomentoTienda>> horariosDelDia([DateTime? dia]) async {
    final d = dia ?? DateTime.fromMillisecondsSinceEpoch(_reloj());
    final rango = [
      Variable.withInt(DateTime(d.year, d.month, d.day).millisecondsSinceEpoch),
      Variable.withInt(DateTime(d.year, d.month, d.day + 1).millisecondsSinceEpoch),
    ];
    final filas = await db
        .customSelect(
          'SELECT momento AS que, fecha, creado_en AS creado FROM conteos_caja '
          "WHERE momento IN ('abrir', 'cerrar') AND fecha >= ? AND fecha < ? "
          'UNION ALL SELECT que, fecha, creado_en FROM pausas WHERE fecha >= ? AND fecha < ? '
          'ORDER BY fecha, creado',
          variables: [...rango, ...rango],
          readsFrom: {db.conteosCaja, db.pausas},
        )
        .get();
    return [
      for (final f in filas)
        MomentoTienda(
          abre: const {'abrir', 'volvio'}.contains(f.read<String>('que')),
          fecha: f.read<int>('fecha'),
          conConteo: const {'abrir', 'cerrar'}.contains(f.read<String>('que')),
        ),
    ];
  }
}
