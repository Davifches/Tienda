// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'base_datos.dart';

// ignore_for_file: type=lint
class Productos extends Table with TableInfo<Productos, Producto> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Productos(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) = 36 AND id NOT GLOB \'*[^0-9a-f-]*\' AND substr(id, 9, 1) = \'-\' AND substr(id, 14, 1) = \'-\' AND substr(id, 19, 1) = \'-\' AND substr(id, 24, 1) = \'-\')',
  );
  static const VerificationMeta _codigoOrigenMeta = const VerificationMeta(
    'codigoOrigen',
  );
  late final GeneratedColumn<String> codigoOrigen = GeneratedColumn<String>(
    'codigo_origen',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(nombre)) > 0)',
  );
  static const VerificationMeta _unidadMeta = const VerificationMeta('unidad');
  late final GeneratedColumn<String> unidad = GeneratedColumn<String>(
    'unidad',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'unidad\'',
    defaultValue: const CustomExpression('\'unidad\''),
  );
  static const VerificationMeta _estadoMeta = const VerificationMeta('estado');
  late final GeneratedColumn<String> estado = GeneratedColumn<String>(
    'estado',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'pendiente_verificar\' CHECK (estado IN (\'activo\', \'inactivo\', \'pendiente_verificar\', \'descontinuado\'))',
    defaultValue: const CustomExpression('\'pendiente_verificar\''),
  );
  static const VerificationMeta _fotoRutaMeta = const VerificationMeta(
    'fotoRuta',
  );
  late final GeneratedColumn<String> fotoRuta = GeneratedColumn<String>(
    'foto_ruta',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _favoritoMeta = const VerificationMeta(
    'favorito',
  );
  late final GeneratedColumn<int> favorito = GeneratedColumn<int>(
    'favorito',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0 CHECK (favorito IN (0, 1))',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  late final GeneratedColumn<int> creadoEn = GeneratedColumn<int>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _estanteMeta = const VerificationMeta(
    'estante',
  );
  late final GeneratedColumn<String> estante = GeneratedColumn<String>(
    'estante',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    codigoOrigen,
    nombre,
    unidad,
    estado,
    fotoRuta,
    favorito,
    creadoEn,
    estante,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'productos';
  @override
  VerificationContext validateIntegrity(
    Insertable<Producto> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('codigo_origen')) {
      context.handle(
        _codigoOrigenMeta,
        codigoOrigen.isAcceptableOrUnknown(
          data['codigo_origen']!,
          _codigoOrigenMeta,
        ),
      );
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('unidad')) {
      context.handle(
        _unidadMeta,
        unidad.isAcceptableOrUnknown(data['unidad']!, _unidadMeta),
      );
    }
    if (data.containsKey('estado')) {
      context.handle(
        _estadoMeta,
        estado.isAcceptableOrUnknown(data['estado']!, _estadoMeta),
      );
    }
    if (data.containsKey('foto_ruta')) {
      context.handle(
        _fotoRutaMeta,
        fotoRuta.isAcceptableOrUnknown(data['foto_ruta']!, _fotoRutaMeta),
      );
    }
    if (data.containsKey('favorito')) {
      context.handle(
        _favoritoMeta,
        favorito.isAcceptableOrUnknown(data['favorito']!, _favoritoMeta),
      );
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    if (data.containsKey('estante')) {
      context.handle(
        _estanteMeta,
        estante.isAcceptableOrUnknown(data['estante']!, _estanteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Producto map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Producto(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      codigoOrigen: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}codigo_origen'],
      ),
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      unidad: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unidad'],
      )!,
      estado: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}estado'],
      )!,
      fotoRuta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}foto_ruta'],
      ),
      favorito: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}favorito'],
      )!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}creado_en'],
      )!,
      estante: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}estante'],
      ),
    );
  }

  @override
  Productos createAlias(String alias) {
    return Productos(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class Producto extends DataClass implements Insertable<Producto> {
  final String id;
  final String? codigoOrigen;

  /// P-xxxx / T-xxx de los datos viejos
  final String nombre;
  final String unidad;
  final String estado;
  final String? fotoRuta;

  /// archivo chico en el teléfono; NULL = sin foto
  final int favorito;
  final int creadoEn;

  /// v3: estante (Bebidas, Abarrotes...). NULL = sin estante todavía; la lista de estantes puede crecer.
  final String? estante;
  const Producto({
    required this.id,
    this.codigoOrigen,
    required this.nombre,
    required this.unidad,
    required this.estado,
    this.fotoRuta,
    required this.favorito,
    required this.creadoEn,
    this.estante,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || codigoOrigen != null) {
      map['codigo_origen'] = Variable<String>(codigoOrigen);
    }
    map['nombre'] = Variable<String>(nombre);
    map['unidad'] = Variable<String>(unidad);
    map['estado'] = Variable<String>(estado);
    if (!nullToAbsent || fotoRuta != null) {
      map['foto_ruta'] = Variable<String>(fotoRuta);
    }
    map['favorito'] = Variable<int>(favorito);
    map['creado_en'] = Variable<int>(creadoEn);
    if (!nullToAbsent || estante != null) {
      map['estante'] = Variable<String>(estante);
    }
    return map;
  }

  ProductosCompanion toCompanion(bool nullToAbsent) {
    return ProductosCompanion(
      id: Value(id),
      codigoOrigen: codigoOrigen == null && nullToAbsent
          ? const Value.absent()
          : Value(codigoOrigen),
      nombre: Value(nombre),
      unidad: Value(unidad),
      estado: Value(estado),
      fotoRuta: fotoRuta == null && nullToAbsent
          ? const Value.absent()
          : Value(fotoRuta),
      favorito: Value(favorito),
      creadoEn: Value(creadoEn),
      estante: estante == null && nullToAbsent
          ? const Value.absent()
          : Value(estante),
    );
  }

  factory Producto.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Producto(
      id: serializer.fromJson<String>(json['id']),
      codigoOrigen: serializer.fromJson<String?>(json['codigo_origen']),
      nombre: serializer.fromJson<String>(json['nombre']),
      unidad: serializer.fromJson<String>(json['unidad']),
      estado: serializer.fromJson<String>(json['estado']),
      fotoRuta: serializer.fromJson<String?>(json['foto_ruta']),
      favorito: serializer.fromJson<int>(json['favorito']),
      creadoEn: serializer.fromJson<int>(json['creado_en']),
      estante: serializer.fromJson<String?>(json['estante']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'codigo_origen': serializer.toJson<String?>(codigoOrigen),
      'nombre': serializer.toJson<String>(nombre),
      'unidad': serializer.toJson<String>(unidad),
      'estado': serializer.toJson<String>(estado),
      'foto_ruta': serializer.toJson<String?>(fotoRuta),
      'favorito': serializer.toJson<int>(favorito),
      'creado_en': serializer.toJson<int>(creadoEn),
      'estante': serializer.toJson<String?>(estante),
    };
  }

  Producto copyWith({
    String? id,
    Value<String?> codigoOrigen = const Value.absent(),
    String? nombre,
    String? unidad,
    String? estado,
    Value<String?> fotoRuta = const Value.absent(),
    int? favorito,
    int? creadoEn,
    Value<String?> estante = const Value.absent(),
  }) => Producto(
    id: id ?? this.id,
    codigoOrigen: codigoOrigen.present ? codigoOrigen.value : this.codigoOrigen,
    nombre: nombre ?? this.nombre,
    unidad: unidad ?? this.unidad,
    estado: estado ?? this.estado,
    fotoRuta: fotoRuta.present ? fotoRuta.value : this.fotoRuta,
    favorito: favorito ?? this.favorito,
    creadoEn: creadoEn ?? this.creadoEn,
    estante: estante.present ? estante.value : this.estante,
  );
  Producto copyWithCompanion(ProductosCompanion data) {
    return Producto(
      id: data.id.present ? data.id.value : this.id,
      codigoOrigen: data.codigoOrigen.present
          ? data.codigoOrigen.value
          : this.codigoOrigen,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      unidad: data.unidad.present ? data.unidad.value : this.unidad,
      estado: data.estado.present ? data.estado.value : this.estado,
      fotoRuta: data.fotoRuta.present ? data.fotoRuta.value : this.fotoRuta,
      favorito: data.favorito.present ? data.favorito.value : this.favorito,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      estante: data.estante.present ? data.estante.value : this.estante,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Producto(')
          ..write('id: $id, ')
          ..write('codigoOrigen: $codigoOrigen, ')
          ..write('nombre: $nombre, ')
          ..write('unidad: $unidad, ')
          ..write('estado: $estado, ')
          ..write('fotoRuta: $fotoRuta, ')
          ..write('favorito: $favorito, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('estante: $estante')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    codigoOrigen,
    nombre,
    unidad,
    estado,
    fotoRuta,
    favorito,
    creadoEn,
    estante,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Producto &&
          other.id == this.id &&
          other.codigoOrigen == this.codigoOrigen &&
          other.nombre == this.nombre &&
          other.unidad == this.unidad &&
          other.estado == this.estado &&
          other.fotoRuta == this.fotoRuta &&
          other.favorito == this.favorito &&
          other.creadoEn == this.creadoEn &&
          other.estante == this.estante);
}

class ProductosCompanion extends UpdateCompanion<Producto> {
  final Value<String> id;
  final Value<String?> codigoOrigen;
  final Value<String> nombre;
  final Value<String> unidad;
  final Value<String> estado;
  final Value<String?> fotoRuta;
  final Value<int> favorito;
  final Value<int> creadoEn;
  final Value<String?> estante;
  final Value<int> rowid;
  const ProductosCompanion({
    this.id = const Value.absent(),
    this.codigoOrigen = const Value.absent(),
    this.nombre = const Value.absent(),
    this.unidad = const Value.absent(),
    this.estado = const Value.absent(),
    this.fotoRuta = const Value.absent(),
    this.favorito = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.estante = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductosCompanion.insert({
    required String id,
    this.codigoOrigen = const Value.absent(),
    required String nombre,
    this.unidad = const Value.absent(),
    this.estado = const Value.absent(),
    this.fotoRuta = const Value.absent(),
    this.favorito = const Value.absent(),
    required int creadoEn,
    this.estante = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       nombre = Value(nombre),
       creadoEn = Value(creadoEn);
  static Insertable<Producto> custom({
    Expression<String>? id,
    Expression<String>? codigoOrigen,
    Expression<String>? nombre,
    Expression<String>? unidad,
    Expression<String>? estado,
    Expression<String>? fotoRuta,
    Expression<int>? favorito,
    Expression<int>? creadoEn,
    Expression<String>? estante,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (codigoOrigen != null) 'codigo_origen': codigoOrigen,
      if (nombre != null) 'nombre': nombre,
      if (unidad != null) 'unidad': unidad,
      if (estado != null) 'estado': estado,
      if (fotoRuta != null) 'foto_ruta': fotoRuta,
      if (favorito != null) 'favorito': favorito,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (estante != null) 'estante': estante,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductosCompanion copyWith({
    Value<String>? id,
    Value<String?>? codigoOrigen,
    Value<String>? nombre,
    Value<String>? unidad,
    Value<String>? estado,
    Value<String?>? fotoRuta,
    Value<int>? favorito,
    Value<int>? creadoEn,
    Value<String?>? estante,
    Value<int>? rowid,
  }) {
    return ProductosCompanion(
      id: id ?? this.id,
      codigoOrigen: codigoOrigen ?? this.codigoOrigen,
      nombre: nombre ?? this.nombre,
      unidad: unidad ?? this.unidad,
      estado: estado ?? this.estado,
      fotoRuta: fotoRuta ?? this.fotoRuta,
      favorito: favorito ?? this.favorito,
      creadoEn: creadoEn ?? this.creadoEn,
      estante: estante ?? this.estante,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (codigoOrigen.present) {
      map['codigo_origen'] = Variable<String>(codigoOrigen.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (unidad.present) {
      map['unidad'] = Variable<String>(unidad.value);
    }
    if (estado.present) {
      map['estado'] = Variable<String>(estado.value);
    }
    if (fotoRuta.present) {
      map['foto_ruta'] = Variable<String>(fotoRuta.value);
    }
    if (favorito.present) {
      map['favorito'] = Variable<int>(favorito.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<int>(creadoEn.value);
    }
    if (estante.present) {
      map['estante'] = Variable<String>(estante.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductosCompanion(')
          ..write('id: $id, ')
          ..write('codigoOrigen: $codigoOrigen, ')
          ..write('nombre: $nombre, ')
          ..write('unidad: $unidad, ')
          ..write('estado: $estado, ')
          ..write('fotoRuta: $fotoRuta, ')
          ..write('favorito: $favorito, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('estante: $estante, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Conteos extends Table with TableInfo<Conteos, Conteo> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Conteos(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) = 36 AND id NOT GLOB \'*[^0-9a-f-]*\' AND substr(id, 9, 1) = \'-\' AND substr(id, 14, 1) = \'-\' AND substr(id, 19, 1) = \'-\' AND substr(id, 24, 1) = \'-\')',
  );
  static const VerificationMeta _productoIdMeta = const VerificationMeta(
    'productoId',
  );
  late final GeneratedColumn<String> productoId = GeneratedColumn<String>(
    'producto_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES productos(id)',
  );
  static const VerificationMeta _cantidadMeta = const VerificationMeta(
    'cantidad',
  );
  late final GeneratedColumn<int> cantidad = GeneratedColumn<int>(
    'cantidad',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (cantidad >= 0)',
  );
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  late final GeneratedColumn<int> fecha = GeneratedColumn<int>(
    'fecha',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _usuarioMeta = const VerificationMeta(
    'usuario',
  );
  late final GeneratedColumn<String> usuario = GeneratedColumn<String>(
    'usuario',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (usuario IN (\'abuela\', \'importacion\'))',
  );
  static const VerificationMeta _notaMeta = const VerificationMeta('nota');
  late final GeneratedColumn<String> nota = GeneratedColumn<String>(
    'nota',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  late final GeneratedColumn<int> creadoEn = GeneratedColumn<int>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    productoId,
    cantidad,
    fecha,
    usuario,
    nota,
    creadoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'conteos';
  @override
  VerificationContext validateIntegrity(
    Insertable<Conteo> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('producto_id')) {
      context.handle(
        _productoIdMeta,
        productoId.isAcceptableOrUnknown(data['producto_id']!, _productoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productoIdMeta);
    }
    if (data.containsKey('cantidad')) {
      context.handle(
        _cantidadMeta,
        cantidad.isAcceptableOrUnknown(data['cantidad']!, _cantidadMeta),
      );
    } else if (isInserting) {
      context.missing(_cantidadMeta);
    }
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    } else if (isInserting) {
      context.missing(_fechaMeta);
    }
    if (data.containsKey('usuario')) {
      context.handle(
        _usuarioMeta,
        usuario.isAcceptableOrUnknown(data['usuario']!, _usuarioMeta),
      );
    } else if (isInserting) {
      context.missing(_usuarioMeta);
    }
    if (data.containsKey('nota')) {
      context.handle(
        _notaMeta,
        nota.isAcceptableOrUnknown(data['nota']!, _notaMeta),
      );
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Conteo map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Conteo(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      productoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}producto_id'],
      )!,
      cantidad: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cantidad'],
      )!,
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fecha'],
      )!,
      usuario: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usuario'],
      )!,
      nota: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nota'],
      ),
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}creado_en'],
      )!,
    );
  }

  @override
  Conteos createAlias(String alias) {
    return Conteos(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class Conteo extends DataClass implements Insertable<Conteo> {
  final String id;
  final String productoId;
  final int cantidad;
  final int fecha;
  final String usuario;
  final String? nota;
  final int creadoEn;
  const Conteo({
    required this.id,
    required this.productoId,
    required this.cantidad,
    required this.fecha,
    required this.usuario,
    this.nota,
    required this.creadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['producto_id'] = Variable<String>(productoId);
    map['cantidad'] = Variable<int>(cantidad);
    map['fecha'] = Variable<int>(fecha);
    map['usuario'] = Variable<String>(usuario);
    if (!nullToAbsent || nota != null) {
      map['nota'] = Variable<String>(nota);
    }
    map['creado_en'] = Variable<int>(creadoEn);
    return map;
  }

  ConteosCompanion toCompanion(bool nullToAbsent) {
    return ConteosCompanion(
      id: Value(id),
      productoId: Value(productoId),
      cantidad: Value(cantidad),
      fecha: Value(fecha),
      usuario: Value(usuario),
      nota: nota == null && nullToAbsent ? const Value.absent() : Value(nota),
      creadoEn: Value(creadoEn),
    );
  }

  factory Conteo.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Conteo(
      id: serializer.fromJson<String>(json['id']),
      productoId: serializer.fromJson<String>(json['producto_id']),
      cantidad: serializer.fromJson<int>(json['cantidad']),
      fecha: serializer.fromJson<int>(json['fecha']),
      usuario: serializer.fromJson<String>(json['usuario']),
      nota: serializer.fromJson<String?>(json['nota']),
      creadoEn: serializer.fromJson<int>(json['creado_en']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'producto_id': serializer.toJson<String>(productoId),
      'cantidad': serializer.toJson<int>(cantidad),
      'fecha': serializer.toJson<int>(fecha),
      'usuario': serializer.toJson<String>(usuario),
      'nota': serializer.toJson<String?>(nota),
      'creado_en': serializer.toJson<int>(creadoEn),
    };
  }

  Conteo copyWith({
    String? id,
    String? productoId,
    int? cantidad,
    int? fecha,
    String? usuario,
    Value<String?> nota = const Value.absent(),
    int? creadoEn,
  }) => Conteo(
    id: id ?? this.id,
    productoId: productoId ?? this.productoId,
    cantidad: cantidad ?? this.cantidad,
    fecha: fecha ?? this.fecha,
    usuario: usuario ?? this.usuario,
    nota: nota.present ? nota.value : this.nota,
    creadoEn: creadoEn ?? this.creadoEn,
  );
  Conteo copyWithCompanion(ConteosCompanion data) {
    return Conteo(
      id: data.id.present ? data.id.value : this.id,
      productoId: data.productoId.present
          ? data.productoId.value
          : this.productoId,
      cantidad: data.cantidad.present ? data.cantidad.value : this.cantidad,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
      usuario: data.usuario.present ? data.usuario.value : this.usuario,
      nota: data.nota.present ? data.nota.value : this.nota,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Conteo(')
          ..write('id: $id, ')
          ..write('productoId: $productoId, ')
          ..write('cantidad: $cantidad, ')
          ..write('fecha: $fecha, ')
          ..write('usuario: $usuario, ')
          ..write('nota: $nota, ')
          ..write('creadoEn: $creadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, productoId, cantidad, fecha, usuario, nota, creadoEn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Conteo &&
          other.id == this.id &&
          other.productoId == this.productoId &&
          other.cantidad == this.cantidad &&
          other.fecha == this.fecha &&
          other.usuario == this.usuario &&
          other.nota == this.nota &&
          other.creadoEn == this.creadoEn);
}

class ConteosCompanion extends UpdateCompanion<Conteo> {
  final Value<String> id;
  final Value<String> productoId;
  final Value<int> cantidad;
  final Value<int> fecha;
  final Value<String> usuario;
  final Value<String?> nota;
  final Value<int> creadoEn;
  final Value<int> rowid;
  const ConteosCompanion({
    this.id = const Value.absent(),
    this.productoId = const Value.absent(),
    this.cantidad = const Value.absent(),
    this.fecha = const Value.absent(),
    this.usuario = const Value.absent(),
    this.nota = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ConteosCompanion.insert({
    required String id,
    required String productoId,
    required int cantidad,
    required int fecha,
    required String usuario,
    this.nota = const Value.absent(),
    required int creadoEn,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       productoId = Value(productoId),
       cantidad = Value(cantidad),
       fecha = Value(fecha),
       usuario = Value(usuario),
       creadoEn = Value(creadoEn);
  static Insertable<Conteo> custom({
    Expression<String>? id,
    Expression<String>? productoId,
    Expression<int>? cantidad,
    Expression<int>? fecha,
    Expression<String>? usuario,
    Expression<String>? nota,
    Expression<int>? creadoEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (productoId != null) 'producto_id': productoId,
      if (cantidad != null) 'cantidad': cantidad,
      if (fecha != null) 'fecha': fecha,
      if (usuario != null) 'usuario': usuario,
      if (nota != null) 'nota': nota,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ConteosCompanion copyWith({
    Value<String>? id,
    Value<String>? productoId,
    Value<int>? cantidad,
    Value<int>? fecha,
    Value<String>? usuario,
    Value<String?>? nota,
    Value<int>? creadoEn,
    Value<int>? rowid,
  }) {
    return ConteosCompanion(
      id: id ?? this.id,
      productoId: productoId ?? this.productoId,
      cantidad: cantidad ?? this.cantidad,
      fecha: fecha ?? this.fecha,
      usuario: usuario ?? this.usuario,
      nota: nota ?? this.nota,
      creadoEn: creadoEn ?? this.creadoEn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (productoId.present) {
      map['producto_id'] = Variable<String>(productoId.value);
    }
    if (cantidad.present) {
      map['cantidad'] = Variable<int>(cantidad.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<int>(fecha.value);
    }
    if (usuario.present) {
      map['usuario'] = Variable<String>(usuario.value);
    }
    if (nota.present) {
      map['nota'] = Variable<String>(nota.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<int>(creadoEn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConteosCompanion(')
          ..write('id: $id, ')
          ..write('productoId: $productoId, ')
          ..write('cantidad: $cantidad, ')
          ..write('fecha: $fecha, ')
          ..write('usuario: $usuario, ')
          ..write('nota: $nota, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Cuentas extends Table with TableInfo<Cuentas, Cuenta> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Cuentas(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) = 36 AND id NOT GLOB \'*[^0-9a-f-]*\' AND substr(id, 9, 1) = \'-\' AND substr(id, 14, 1) = \'-\' AND substr(id, 19, 1) = \'-\' AND substr(id, 24, 1) = \'-\')',
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(nombre)) > 0)',
  );
  static const VerificationMeta _tipoMeta = const VerificationMeta('tipo');
  late final GeneratedColumn<String> tipo = GeneratedColumn<String>(
    'tipo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (tipo IN (\'cliente\', \'propia\'))',
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  late final GeneratedColumn<int> creadoEn = GeneratedColumn<int>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [id, nombre, tipo, creadoEn];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cuentas';
  @override
  VerificationContext validateIntegrity(
    Insertable<Cuenta> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('tipo')) {
      context.handle(
        _tipoMeta,
        tipo.isAcceptableOrUnknown(data['tipo']!, _tipoMeta),
      );
    } else if (isInserting) {
      context.missing(_tipoMeta);
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Cuenta map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Cuenta(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      tipo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo'],
      )!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}creado_en'],
      )!,
    );
  }

  @override
  Cuentas createAlias(String alias) {
    return Cuentas(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class Cuenta extends DataClass implements Insertable<Cuenta> {
  final String id;
  final String nombre;
  final String tipo;

  /// 'propia' = consumo de la abuela
  final int creadoEn;
  const Cuenta({
    required this.id,
    required this.nombre,
    required this.tipo,
    required this.creadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['nombre'] = Variable<String>(nombre);
    map['tipo'] = Variable<String>(tipo);
    map['creado_en'] = Variable<int>(creadoEn);
    return map;
  }

  CuentasCompanion toCompanion(bool nullToAbsent) {
    return CuentasCompanion(
      id: Value(id),
      nombre: Value(nombre),
      tipo: Value(tipo),
      creadoEn: Value(creadoEn),
    );
  }

  factory Cuenta.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Cuenta(
      id: serializer.fromJson<String>(json['id']),
      nombre: serializer.fromJson<String>(json['nombre']),
      tipo: serializer.fromJson<String>(json['tipo']),
      creadoEn: serializer.fromJson<int>(json['creado_en']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nombre': serializer.toJson<String>(nombre),
      'tipo': serializer.toJson<String>(tipo),
      'creado_en': serializer.toJson<int>(creadoEn),
    };
  }

  Cuenta copyWith({String? id, String? nombre, String? tipo, int? creadoEn}) =>
      Cuenta(
        id: id ?? this.id,
        nombre: nombre ?? this.nombre,
        tipo: tipo ?? this.tipo,
        creadoEn: creadoEn ?? this.creadoEn,
      );
  Cuenta copyWithCompanion(CuentasCompanion data) {
    return Cuenta(
      id: data.id.present ? data.id.value : this.id,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Cuenta(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('tipo: $tipo, ')
          ..write('creadoEn: $creadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nombre, tipo, creadoEn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Cuenta &&
          other.id == this.id &&
          other.nombre == this.nombre &&
          other.tipo == this.tipo &&
          other.creadoEn == this.creadoEn);
}

class CuentasCompanion extends UpdateCompanion<Cuenta> {
  final Value<String> id;
  final Value<String> nombre;
  final Value<String> tipo;
  final Value<int> creadoEn;
  final Value<int> rowid;
  const CuentasCompanion({
    this.id = const Value.absent(),
    this.nombre = const Value.absent(),
    this.tipo = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CuentasCompanion.insert({
    required String id,
    required String nombre,
    required String tipo,
    required int creadoEn,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       nombre = Value(nombre),
       tipo = Value(tipo),
       creadoEn = Value(creadoEn);
  static Insertable<Cuenta> custom({
    Expression<String>? id,
    Expression<String>? nombre,
    Expression<String>? tipo,
    Expression<int>? creadoEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nombre != null) 'nombre': nombre,
      if (tipo != null) 'tipo': tipo,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CuentasCompanion copyWith({
    Value<String>? id,
    Value<String>? nombre,
    Value<String>? tipo,
    Value<int>? creadoEn,
    Value<int>? rowid,
  }) {
    return CuentasCompanion(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      tipo: tipo ?? this.tipo,
      creadoEn: creadoEn ?? this.creadoEn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(tipo.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<int>(creadoEn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CuentasCompanion(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('tipo: $tipo, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Precios extends Table with TableInfo<Precios, Precio> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Precios(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) = 36 AND id NOT GLOB \'*[^0-9a-f-]*\' AND substr(id, 9, 1) = \'-\' AND substr(id, 14, 1) = \'-\' AND substr(id, 19, 1) = \'-\' AND substr(id, 24, 1) = \'-\')',
  );
  static const VerificationMeta _productoIdMeta = const VerificationMeta(
    'productoId',
  );
  late final GeneratedColumn<String> productoId = GeneratedColumn<String>(
    'producto_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES productos(id)',
  );
  static const VerificationMeta _tipoMeta = const VerificationMeta('tipo');
  late final GeneratedColumn<String> tipo = GeneratedColumn<String>(
    'tipo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (tipo IN (\'venta\', \'compra\'))',
  );
  static const VerificationMeta _centavosMeta = const VerificationMeta(
    'centavos',
  );
  late final GeneratedColumn<int> centavos = GeneratedColumn<int>(
    'centavos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (centavos >= 0)',
  );
  static const VerificationMeta _vigenteDesdeMeta = const VerificationMeta(
    'vigenteDesde',
  );
  late final GeneratedColumn<int> vigenteDesde = GeneratedColumn<int>(
    'vigente_desde',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _usuarioMeta = const VerificationMeta(
    'usuario',
  );
  late final GeneratedColumn<String> usuario = GeneratedColumn<String>(
    'usuario',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (usuario IN (\'abuela\', \'importacion\'))',
  );
  static const VerificationMeta _fuenteMeta = const VerificationMeta('fuente');
  late final GeneratedColumn<String> fuente = GeneratedColumn<String>(
    'fuente',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _confianzaMeta = const VerificationMeta(
    'confianza',
  );
  late final GeneratedColumn<String> confianza = GeneratedColumn<String>(
    'confianza',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (confianza IN (\'alta\', \'media\', \'baja\'))',
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  late final GeneratedColumn<int> creadoEn = GeneratedColumn<int>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    productoId,
    tipo,
    centavos,
    vigenteDesde,
    usuario,
    fuente,
    confianza,
    creadoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'precios';
  @override
  VerificationContext validateIntegrity(
    Insertable<Precio> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('producto_id')) {
      context.handle(
        _productoIdMeta,
        productoId.isAcceptableOrUnknown(data['producto_id']!, _productoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productoIdMeta);
    }
    if (data.containsKey('tipo')) {
      context.handle(
        _tipoMeta,
        tipo.isAcceptableOrUnknown(data['tipo']!, _tipoMeta),
      );
    } else if (isInserting) {
      context.missing(_tipoMeta);
    }
    if (data.containsKey('centavos')) {
      context.handle(
        _centavosMeta,
        centavos.isAcceptableOrUnknown(data['centavos']!, _centavosMeta),
      );
    } else if (isInserting) {
      context.missing(_centavosMeta);
    }
    if (data.containsKey('vigente_desde')) {
      context.handle(
        _vigenteDesdeMeta,
        vigenteDesde.isAcceptableOrUnknown(
          data['vigente_desde']!,
          _vigenteDesdeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_vigenteDesdeMeta);
    }
    if (data.containsKey('usuario')) {
      context.handle(
        _usuarioMeta,
        usuario.isAcceptableOrUnknown(data['usuario']!, _usuarioMeta),
      );
    } else if (isInserting) {
      context.missing(_usuarioMeta);
    }
    if (data.containsKey('fuente')) {
      context.handle(
        _fuenteMeta,
        fuente.isAcceptableOrUnknown(data['fuente']!, _fuenteMeta),
      );
    }
    if (data.containsKey('confianza')) {
      context.handle(
        _confianzaMeta,
        confianza.isAcceptableOrUnknown(data['confianza']!, _confianzaMeta),
      );
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Precio map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Precio(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      productoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}producto_id'],
      )!,
      tipo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo'],
      )!,
      centavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}centavos'],
      )!,
      vigenteDesde: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}vigente_desde'],
      )!,
      usuario: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usuario'],
      )!,
      fuente: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fuente'],
      ),
      confianza: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}confianza'],
      ),
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}creado_en'],
      )!,
    );
  }

  @override
  Precios createAlias(String alias) {
    return Precios(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class Precio extends DataClass implements Insertable<Precio> {
  final String id;
  final String productoId;
  final String tipo;
  final int centavos;
  final int vigenteDesde;
  final String usuario;
  final String? fuente;
  final String? confianza;
  final int creadoEn;
  const Precio({
    required this.id,
    required this.productoId,
    required this.tipo,
    required this.centavos,
    required this.vigenteDesde,
    required this.usuario,
    this.fuente,
    this.confianza,
    required this.creadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['producto_id'] = Variable<String>(productoId);
    map['tipo'] = Variable<String>(tipo);
    map['centavos'] = Variable<int>(centavos);
    map['vigente_desde'] = Variable<int>(vigenteDesde);
    map['usuario'] = Variable<String>(usuario);
    if (!nullToAbsent || fuente != null) {
      map['fuente'] = Variable<String>(fuente);
    }
    if (!nullToAbsent || confianza != null) {
      map['confianza'] = Variable<String>(confianza);
    }
    map['creado_en'] = Variable<int>(creadoEn);
    return map;
  }

  PreciosCompanion toCompanion(bool nullToAbsent) {
    return PreciosCompanion(
      id: Value(id),
      productoId: Value(productoId),
      tipo: Value(tipo),
      centavos: Value(centavos),
      vigenteDesde: Value(vigenteDesde),
      usuario: Value(usuario),
      fuente: fuente == null && nullToAbsent
          ? const Value.absent()
          : Value(fuente),
      confianza: confianza == null && nullToAbsent
          ? const Value.absent()
          : Value(confianza),
      creadoEn: Value(creadoEn),
    );
  }

  factory Precio.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Precio(
      id: serializer.fromJson<String>(json['id']),
      productoId: serializer.fromJson<String>(json['producto_id']),
      tipo: serializer.fromJson<String>(json['tipo']),
      centavos: serializer.fromJson<int>(json['centavos']),
      vigenteDesde: serializer.fromJson<int>(json['vigente_desde']),
      usuario: serializer.fromJson<String>(json['usuario']),
      fuente: serializer.fromJson<String?>(json['fuente']),
      confianza: serializer.fromJson<String?>(json['confianza']),
      creadoEn: serializer.fromJson<int>(json['creado_en']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'producto_id': serializer.toJson<String>(productoId),
      'tipo': serializer.toJson<String>(tipo),
      'centavos': serializer.toJson<int>(centavos),
      'vigente_desde': serializer.toJson<int>(vigenteDesde),
      'usuario': serializer.toJson<String>(usuario),
      'fuente': serializer.toJson<String?>(fuente),
      'confianza': serializer.toJson<String?>(confianza),
      'creado_en': serializer.toJson<int>(creadoEn),
    };
  }

  Precio copyWith({
    String? id,
    String? productoId,
    String? tipo,
    int? centavos,
    int? vigenteDesde,
    String? usuario,
    Value<String?> fuente = const Value.absent(),
    Value<String?> confianza = const Value.absent(),
    int? creadoEn,
  }) => Precio(
    id: id ?? this.id,
    productoId: productoId ?? this.productoId,
    tipo: tipo ?? this.tipo,
    centavos: centavos ?? this.centavos,
    vigenteDesde: vigenteDesde ?? this.vigenteDesde,
    usuario: usuario ?? this.usuario,
    fuente: fuente.present ? fuente.value : this.fuente,
    confianza: confianza.present ? confianza.value : this.confianza,
    creadoEn: creadoEn ?? this.creadoEn,
  );
  Precio copyWithCompanion(PreciosCompanion data) {
    return Precio(
      id: data.id.present ? data.id.value : this.id,
      productoId: data.productoId.present
          ? data.productoId.value
          : this.productoId,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      centavos: data.centavos.present ? data.centavos.value : this.centavos,
      vigenteDesde: data.vigenteDesde.present
          ? data.vigenteDesde.value
          : this.vigenteDesde,
      usuario: data.usuario.present ? data.usuario.value : this.usuario,
      fuente: data.fuente.present ? data.fuente.value : this.fuente,
      confianza: data.confianza.present ? data.confianza.value : this.confianza,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Precio(')
          ..write('id: $id, ')
          ..write('productoId: $productoId, ')
          ..write('tipo: $tipo, ')
          ..write('centavos: $centavos, ')
          ..write('vigenteDesde: $vigenteDesde, ')
          ..write('usuario: $usuario, ')
          ..write('fuente: $fuente, ')
          ..write('confianza: $confianza, ')
          ..write('creadoEn: $creadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    productoId,
    tipo,
    centavos,
    vigenteDesde,
    usuario,
    fuente,
    confianza,
    creadoEn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Precio &&
          other.id == this.id &&
          other.productoId == this.productoId &&
          other.tipo == this.tipo &&
          other.centavos == this.centavos &&
          other.vigenteDesde == this.vigenteDesde &&
          other.usuario == this.usuario &&
          other.fuente == this.fuente &&
          other.confianza == this.confianza &&
          other.creadoEn == this.creadoEn);
}

class PreciosCompanion extends UpdateCompanion<Precio> {
  final Value<String> id;
  final Value<String> productoId;
  final Value<String> tipo;
  final Value<int> centavos;
  final Value<int> vigenteDesde;
  final Value<String> usuario;
  final Value<String?> fuente;
  final Value<String?> confianza;
  final Value<int> creadoEn;
  final Value<int> rowid;
  const PreciosCompanion({
    this.id = const Value.absent(),
    this.productoId = const Value.absent(),
    this.tipo = const Value.absent(),
    this.centavos = const Value.absent(),
    this.vigenteDesde = const Value.absent(),
    this.usuario = const Value.absent(),
    this.fuente = const Value.absent(),
    this.confianza = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PreciosCompanion.insert({
    required String id,
    required String productoId,
    required String tipo,
    required int centavos,
    required int vigenteDesde,
    required String usuario,
    this.fuente = const Value.absent(),
    this.confianza = const Value.absent(),
    required int creadoEn,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       productoId = Value(productoId),
       tipo = Value(tipo),
       centavos = Value(centavos),
       vigenteDesde = Value(vigenteDesde),
       usuario = Value(usuario),
       creadoEn = Value(creadoEn);
  static Insertable<Precio> custom({
    Expression<String>? id,
    Expression<String>? productoId,
    Expression<String>? tipo,
    Expression<int>? centavos,
    Expression<int>? vigenteDesde,
    Expression<String>? usuario,
    Expression<String>? fuente,
    Expression<String>? confianza,
    Expression<int>? creadoEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (productoId != null) 'producto_id': productoId,
      if (tipo != null) 'tipo': tipo,
      if (centavos != null) 'centavos': centavos,
      if (vigenteDesde != null) 'vigente_desde': vigenteDesde,
      if (usuario != null) 'usuario': usuario,
      if (fuente != null) 'fuente': fuente,
      if (confianza != null) 'confianza': confianza,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PreciosCompanion copyWith({
    Value<String>? id,
    Value<String>? productoId,
    Value<String>? tipo,
    Value<int>? centavos,
    Value<int>? vigenteDesde,
    Value<String>? usuario,
    Value<String?>? fuente,
    Value<String?>? confianza,
    Value<int>? creadoEn,
    Value<int>? rowid,
  }) {
    return PreciosCompanion(
      id: id ?? this.id,
      productoId: productoId ?? this.productoId,
      tipo: tipo ?? this.tipo,
      centavos: centavos ?? this.centavos,
      vigenteDesde: vigenteDesde ?? this.vigenteDesde,
      usuario: usuario ?? this.usuario,
      fuente: fuente ?? this.fuente,
      confianza: confianza ?? this.confianza,
      creadoEn: creadoEn ?? this.creadoEn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (productoId.present) {
      map['producto_id'] = Variable<String>(productoId.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(tipo.value);
    }
    if (centavos.present) {
      map['centavos'] = Variable<int>(centavos.value);
    }
    if (vigenteDesde.present) {
      map['vigente_desde'] = Variable<int>(vigenteDesde.value);
    }
    if (usuario.present) {
      map['usuario'] = Variable<String>(usuario.value);
    }
    if (fuente.present) {
      map['fuente'] = Variable<String>(fuente.value);
    }
    if (confianza.present) {
      map['confianza'] = Variable<String>(confianza.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<int>(creadoEn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PreciosCompanion(')
          ..write('id: $id, ')
          ..write('productoId: $productoId, ')
          ..write('tipo: $tipo, ')
          ..write('centavos: $centavos, ')
          ..write('vigenteDesde: $vigenteDesde, ')
          ..write('usuario: $usuario, ')
          ..write('fuente: $fuente, ')
          ..write('confianza: $confianza, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Movimientos extends Table with TableInfo<Movimientos, Movimiento> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Movimientos(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) = 36 AND id NOT GLOB \'*[^0-9a-f-]*\' AND substr(id, 9, 1) = \'-\' AND substr(id, 14, 1) = \'-\' AND substr(id, 19, 1) = \'-\' AND substr(id, 24, 1) = \'-\')',
  );
  static const VerificationMeta _tipoMeta = const VerificationMeta('tipo');
  late final GeneratedColumn<String> tipo = GeneratedColumn<String>(
    'tipo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (tipo IN (\'venta\', \'fiado\', \'consumo_propio\', \'cobro\', \'compra\', \'gasto\', \'anulacion\'))',
  );
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  late final GeneratedColumn<int> fecha = GeneratedColumn<int>(
    'fecha',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _revisarFechaMeta = const VerificationMeta(
    'revisarFecha',
  );
  late final GeneratedColumn<int> revisarFecha = GeneratedColumn<int>(
    'revisar_fecha',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0 CHECK (revisar_fecha IN (0, 1))',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _usuarioMeta = const VerificationMeta(
    'usuario',
  );
  late final GeneratedColumn<String> usuario = GeneratedColumn<String>(
    'usuario',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (usuario IN (\'abuela\', \'importacion\'))',
  );
  static const VerificationMeta _grupoIdMeta = const VerificationMeta(
    'grupoId',
  );
  late final GeneratedColumn<String> grupoId = GeneratedColumn<String>(
    'grupo_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _productoIdMeta = const VerificationMeta(
    'productoId',
  );
  late final GeneratedColumn<String> productoId = GeneratedColumn<String>(
    'producto_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'REFERENCES productos(id)',
  );
  static const VerificationMeta _cuentaIdMeta = const VerificationMeta(
    'cuentaId',
  );
  late final GeneratedColumn<String> cuentaId = GeneratedColumn<String>(
    'cuenta_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'REFERENCES cuentas(id)',
  );
  static const VerificationMeta _cantidadMeta = const VerificationMeta(
    'cantidad',
  );
  late final GeneratedColumn<int> cantidad = GeneratedColumn<int>(
    'cantidad',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (cantidad > 0)',
  );
  static const VerificationMeta _precioUnitarioCentavosMeta =
      const VerificationMeta('precioUnitarioCentavos');
  late final GeneratedColumn<int> precioUnitarioCentavos = GeneratedColumn<int>(
    'precio_unitario_centavos',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (precio_unitario_centavos >= 0)',
  );
  static const VerificationMeta _costoUnitarioCentavosMeta =
      const VerificationMeta('costoUnitarioCentavos');
  late final GeneratedColumn<int> costoUnitarioCentavos = GeneratedColumn<int>(
    'costo_unitario_centavos',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (costo_unitario_centavos >= 0)',
  );
  static const VerificationMeta _montoCentavosMeta = const VerificationMeta(
    'montoCentavos',
  );
  late final GeneratedColumn<int> montoCentavos = GeneratedColumn<int>(
    'monto_centavos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (monto_centavos >= 0)',
  );
  static const VerificationMeta _anulaIdMeta = const VerificationMeta(
    'anulaId',
  );
  late final GeneratedColumn<String> anulaId = GeneratedColumn<String>(
    'anula_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'REFERENCES movimientos(id)',
  );
  static const VerificationMeta _motivoMeta = const VerificationMeta('motivo');
  late final GeneratedColumn<String> motivo = GeneratedColumn<String>(
    'motivo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _notaMeta = const VerificationMeta('nota');
  late final GeneratedColumn<String> nota = GeneratedColumn<String>(
    'nota',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  late final GeneratedColumn<int> creadoEn = GeneratedColumn<int>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tipo,
    fecha,
    revisarFecha,
    usuario,
    grupoId,
    productoId,
    cuentaId,
    cantidad,
    precioUnitarioCentavos,
    costoUnitarioCentavos,
    montoCentavos,
    anulaId,
    motivo,
    nota,
    creadoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'movimientos';
  @override
  VerificationContext validateIntegrity(
    Insertable<Movimiento> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('tipo')) {
      context.handle(
        _tipoMeta,
        tipo.isAcceptableOrUnknown(data['tipo']!, _tipoMeta),
      );
    } else if (isInserting) {
      context.missing(_tipoMeta);
    }
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    }
    if (data.containsKey('revisar_fecha')) {
      context.handle(
        _revisarFechaMeta,
        revisarFecha.isAcceptableOrUnknown(
          data['revisar_fecha']!,
          _revisarFechaMeta,
        ),
      );
    }
    if (data.containsKey('usuario')) {
      context.handle(
        _usuarioMeta,
        usuario.isAcceptableOrUnknown(data['usuario']!, _usuarioMeta),
      );
    } else if (isInserting) {
      context.missing(_usuarioMeta);
    }
    if (data.containsKey('grupo_id')) {
      context.handle(
        _grupoIdMeta,
        grupoId.isAcceptableOrUnknown(data['grupo_id']!, _grupoIdMeta),
      );
    }
    if (data.containsKey('producto_id')) {
      context.handle(
        _productoIdMeta,
        productoId.isAcceptableOrUnknown(data['producto_id']!, _productoIdMeta),
      );
    }
    if (data.containsKey('cuenta_id')) {
      context.handle(
        _cuentaIdMeta,
        cuentaId.isAcceptableOrUnknown(data['cuenta_id']!, _cuentaIdMeta),
      );
    }
    if (data.containsKey('cantidad')) {
      context.handle(
        _cantidadMeta,
        cantidad.isAcceptableOrUnknown(data['cantidad']!, _cantidadMeta),
      );
    }
    if (data.containsKey('precio_unitario_centavos')) {
      context.handle(
        _precioUnitarioCentavosMeta,
        precioUnitarioCentavos.isAcceptableOrUnknown(
          data['precio_unitario_centavos']!,
          _precioUnitarioCentavosMeta,
        ),
      );
    }
    if (data.containsKey('costo_unitario_centavos')) {
      context.handle(
        _costoUnitarioCentavosMeta,
        costoUnitarioCentavos.isAcceptableOrUnknown(
          data['costo_unitario_centavos']!,
          _costoUnitarioCentavosMeta,
        ),
      );
    }
    if (data.containsKey('monto_centavos')) {
      context.handle(
        _montoCentavosMeta,
        montoCentavos.isAcceptableOrUnknown(
          data['monto_centavos']!,
          _montoCentavosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_montoCentavosMeta);
    }
    if (data.containsKey('anula_id')) {
      context.handle(
        _anulaIdMeta,
        anulaId.isAcceptableOrUnknown(data['anula_id']!, _anulaIdMeta),
      );
    }
    if (data.containsKey('motivo')) {
      context.handle(
        _motivoMeta,
        motivo.isAcceptableOrUnknown(data['motivo']!, _motivoMeta),
      );
    }
    if (data.containsKey('nota')) {
      context.handle(
        _notaMeta,
        nota.isAcceptableOrUnknown(data['nota']!, _notaMeta),
      );
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Movimiento map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Movimiento(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      tipo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo'],
      )!,
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fecha'],
      ),
      revisarFecha: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revisar_fecha'],
      )!,
      usuario: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usuario'],
      )!,
      grupoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grupo_id'],
      ),
      productoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}producto_id'],
      ),
      cuentaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cuenta_id'],
      ),
      cantidad: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cantidad'],
      ),
      precioUnitarioCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}precio_unitario_centavos'],
      ),
      costoUnitarioCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}costo_unitario_centavos'],
      ),
      montoCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monto_centavos'],
      )!,
      anulaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}anula_id'],
      ),
      motivo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}motivo'],
      ),
      nota: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nota'],
      ),
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}creado_en'],
      )!,
    );
  }

  @override
  Movimientos createAlias(String alias) {
    return Movimientos(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const [
    'CHECK (fecha IS NOT NULL OR (usuario = \'importacion\' AND revisar_fecha = 1))',
    'CHECK (tipo NOT IN (\'cobro\', \'compra\', \'gasto\') OR monto_centavos > 0)',
    'CHECK ((tipo = \'anulacion\') = (anula_id IS NOT NULL))',
    'CHECK (tipo <> \'anulacion\' OR length(trim(coalesce(motivo, \'\'))) > 0)',
    'CHECK (tipo NOT IN (\'fiado\', \'consumo_propio\', \'cobro\') OR cuenta_id IS NOT NULL)',
    'CHECK (tipo NOT IN (\'venta\', \'fiado\', \'consumo_propio\') OR (producto_id IS NOT NULL AND cantidad IS NOT NULL AND precio_unitario_centavos IS NOT NULL))',
    'CHECK (cantidad IS NULL OR precio_unitario_centavos IS NULL OR monto_centavos = cantidad * precio_unitario_centavos)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class Movimiento extends DataClass implements Insertable<Movimiento> {
  final String id;
  final String tipo;
  final int? fecha;

  /// NULL solo si vino de importación con fecha dudosa (regla 8)
  final int revisarFecha;
  final String usuario;
  final String? grupoId;

  /// varios productos de una misma venta
  final String? productoId;
  final String? cuentaId;
  final int? cantidad;
  final int? precioUnitarioCentavos;
  final int? costoUnitarioCentavos;

  /// NULL = costo desconocido
  final int montoCentavos;
  final String? anulaId;
  final String? motivo;
  final String? nota;
  final int creadoEn;
  const Movimiento({
    required this.id,
    required this.tipo,
    this.fecha,
    required this.revisarFecha,
    required this.usuario,
    this.grupoId,
    this.productoId,
    this.cuentaId,
    this.cantidad,
    this.precioUnitarioCentavos,
    this.costoUnitarioCentavos,
    required this.montoCentavos,
    this.anulaId,
    this.motivo,
    this.nota,
    required this.creadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['tipo'] = Variable<String>(tipo);
    if (!nullToAbsent || fecha != null) {
      map['fecha'] = Variable<int>(fecha);
    }
    map['revisar_fecha'] = Variable<int>(revisarFecha);
    map['usuario'] = Variable<String>(usuario);
    if (!nullToAbsent || grupoId != null) {
      map['grupo_id'] = Variable<String>(grupoId);
    }
    if (!nullToAbsent || productoId != null) {
      map['producto_id'] = Variable<String>(productoId);
    }
    if (!nullToAbsent || cuentaId != null) {
      map['cuenta_id'] = Variable<String>(cuentaId);
    }
    if (!nullToAbsent || cantidad != null) {
      map['cantidad'] = Variable<int>(cantidad);
    }
    if (!nullToAbsent || precioUnitarioCentavos != null) {
      map['precio_unitario_centavos'] = Variable<int>(precioUnitarioCentavos);
    }
    if (!nullToAbsent || costoUnitarioCentavos != null) {
      map['costo_unitario_centavos'] = Variable<int>(costoUnitarioCentavos);
    }
    map['monto_centavos'] = Variable<int>(montoCentavos);
    if (!nullToAbsent || anulaId != null) {
      map['anula_id'] = Variable<String>(anulaId);
    }
    if (!nullToAbsent || motivo != null) {
      map['motivo'] = Variable<String>(motivo);
    }
    if (!nullToAbsent || nota != null) {
      map['nota'] = Variable<String>(nota);
    }
    map['creado_en'] = Variable<int>(creadoEn);
    return map;
  }

  MovimientosCompanion toCompanion(bool nullToAbsent) {
    return MovimientosCompanion(
      id: Value(id),
      tipo: Value(tipo),
      fecha: fecha == null && nullToAbsent
          ? const Value.absent()
          : Value(fecha),
      revisarFecha: Value(revisarFecha),
      usuario: Value(usuario),
      grupoId: grupoId == null && nullToAbsent
          ? const Value.absent()
          : Value(grupoId),
      productoId: productoId == null && nullToAbsent
          ? const Value.absent()
          : Value(productoId),
      cuentaId: cuentaId == null && nullToAbsent
          ? const Value.absent()
          : Value(cuentaId),
      cantidad: cantidad == null && nullToAbsent
          ? const Value.absent()
          : Value(cantidad),
      precioUnitarioCentavos: precioUnitarioCentavos == null && nullToAbsent
          ? const Value.absent()
          : Value(precioUnitarioCentavos),
      costoUnitarioCentavos: costoUnitarioCentavos == null && nullToAbsent
          ? const Value.absent()
          : Value(costoUnitarioCentavos),
      montoCentavos: Value(montoCentavos),
      anulaId: anulaId == null && nullToAbsent
          ? const Value.absent()
          : Value(anulaId),
      motivo: motivo == null && nullToAbsent
          ? const Value.absent()
          : Value(motivo),
      nota: nota == null && nullToAbsent ? const Value.absent() : Value(nota),
      creadoEn: Value(creadoEn),
    );
  }

  factory Movimiento.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Movimiento(
      id: serializer.fromJson<String>(json['id']),
      tipo: serializer.fromJson<String>(json['tipo']),
      fecha: serializer.fromJson<int?>(json['fecha']),
      revisarFecha: serializer.fromJson<int>(json['revisar_fecha']),
      usuario: serializer.fromJson<String>(json['usuario']),
      grupoId: serializer.fromJson<String?>(json['grupo_id']),
      productoId: serializer.fromJson<String?>(json['producto_id']),
      cuentaId: serializer.fromJson<String?>(json['cuenta_id']),
      cantidad: serializer.fromJson<int?>(json['cantidad']),
      precioUnitarioCentavos: serializer.fromJson<int?>(
        json['precio_unitario_centavos'],
      ),
      costoUnitarioCentavos: serializer.fromJson<int?>(
        json['costo_unitario_centavos'],
      ),
      montoCentavos: serializer.fromJson<int>(json['monto_centavos']),
      anulaId: serializer.fromJson<String?>(json['anula_id']),
      motivo: serializer.fromJson<String?>(json['motivo']),
      nota: serializer.fromJson<String?>(json['nota']),
      creadoEn: serializer.fromJson<int>(json['creado_en']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'tipo': serializer.toJson<String>(tipo),
      'fecha': serializer.toJson<int?>(fecha),
      'revisar_fecha': serializer.toJson<int>(revisarFecha),
      'usuario': serializer.toJson<String>(usuario),
      'grupo_id': serializer.toJson<String?>(grupoId),
      'producto_id': serializer.toJson<String?>(productoId),
      'cuenta_id': serializer.toJson<String?>(cuentaId),
      'cantidad': serializer.toJson<int?>(cantidad),
      'precio_unitario_centavos': serializer.toJson<int?>(
        precioUnitarioCentavos,
      ),
      'costo_unitario_centavos': serializer.toJson<int?>(costoUnitarioCentavos),
      'monto_centavos': serializer.toJson<int>(montoCentavos),
      'anula_id': serializer.toJson<String?>(anulaId),
      'motivo': serializer.toJson<String?>(motivo),
      'nota': serializer.toJson<String?>(nota),
      'creado_en': serializer.toJson<int>(creadoEn),
    };
  }

  Movimiento copyWith({
    String? id,
    String? tipo,
    Value<int?> fecha = const Value.absent(),
    int? revisarFecha,
    String? usuario,
    Value<String?> grupoId = const Value.absent(),
    Value<String?> productoId = const Value.absent(),
    Value<String?> cuentaId = const Value.absent(),
    Value<int?> cantidad = const Value.absent(),
    Value<int?> precioUnitarioCentavos = const Value.absent(),
    Value<int?> costoUnitarioCentavos = const Value.absent(),
    int? montoCentavos,
    Value<String?> anulaId = const Value.absent(),
    Value<String?> motivo = const Value.absent(),
    Value<String?> nota = const Value.absent(),
    int? creadoEn,
  }) => Movimiento(
    id: id ?? this.id,
    tipo: tipo ?? this.tipo,
    fecha: fecha.present ? fecha.value : this.fecha,
    revisarFecha: revisarFecha ?? this.revisarFecha,
    usuario: usuario ?? this.usuario,
    grupoId: grupoId.present ? grupoId.value : this.grupoId,
    productoId: productoId.present ? productoId.value : this.productoId,
    cuentaId: cuentaId.present ? cuentaId.value : this.cuentaId,
    cantidad: cantidad.present ? cantidad.value : this.cantidad,
    precioUnitarioCentavos: precioUnitarioCentavos.present
        ? precioUnitarioCentavos.value
        : this.precioUnitarioCentavos,
    costoUnitarioCentavos: costoUnitarioCentavos.present
        ? costoUnitarioCentavos.value
        : this.costoUnitarioCentavos,
    montoCentavos: montoCentavos ?? this.montoCentavos,
    anulaId: anulaId.present ? anulaId.value : this.anulaId,
    motivo: motivo.present ? motivo.value : this.motivo,
    nota: nota.present ? nota.value : this.nota,
    creadoEn: creadoEn ?? this.creadoEn,
  );
  Movimiento copyWithCompanion(MovimientosCompanion data) {
    return Movimiento(
      id: data.id.present ? data.id.value : this.id,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
      revisarFecha: data.revisarFecha.present
          ? data.revisarFecha.value
          : this.revisarFecha,
      usuario: data.usuario.present ? data.usuario.value : this.usuario,
      grupoId: data.grupoId.present ? data.grupoId.value : this.grupoId,
      productoId: data.productoId.present
          ? data.productoId.value
          : this.productoId,
      cuentaId: data.cuentaId.present ? data.cuentaId.value : this.cuentaId,
      cantidad: data.cantidad.present ? data.cantidad.value : this.cantidad,
      precioUnitarioCentavos: data.precioUnitarioCentavos.present
          ? data.precioUnitarioCentavos.value
          : this.precioUnitarioCentavos,
      costoUnitarioCentavos: data.costoUnitarioCentavos.present
          ? data.costoUnitarioCentavos.value
          : this.costoUnitarioCentavos,
      montoCentavos: data.montoCentavos.present
          ? data.montoCentavos.value
          : this.montoCentavos,
      anulaId: data.anulaId.present ? data.anulaId.value : this.anulaId,
      motivo: data.motivo.present ? data.motivo.value : this.motivo,
      nota: data.nota.present ? data.nota.value : this.nota,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Movimiento(')
          ..write('id: $id, ')
          ..write('tipo: $tipo, ')
          ..write('fecha: $fecha, ')
          ..write('revisarFecha: $revisarFecha, ')
          ..write('usuario: $usuario, ')
          ..write('grupoId: $grupoId, ')
          ..write('productoId: $productoId, ')
          ..write('cuentaId: $cuentaId, ')
          ..write('cantidad: $cantidad, ')
          ..write('precioUnitarioCentavos: $precioUnitarioCentavos, ')
          ..write('costoUnitarioCentavos: $costoUnitarioCentavos, ')
          ..write('montoCentavos: $montoCentavos, ')
          ..write('anulaId: $anulaId, ')
          ..write('motivo: $motivo, ')
          ..write('nota: $nota, ')
          ..write('creadoEn: $creadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    tipo,
    fecha,
    revisarFecha,
    usuario,
    grupoId,
    productoId,
    cuentaId,
    cantidad,
    precioUnitarioCentavos,
    costoUnitarioCentavos,
    montoCentavos,
    anulaId,
    motivo,
    nota,
    creadoEn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Movimiento &&
          other.id == this.id &&
          other.tipo == this.tipo &&
          other.fecha == this.fecha &&
          other.revisarFecha == this.revisarFecha &&
          other.usuario == this.usuario &&
          other.grupoId == this.grupoId &&
          other.productoId == this.productoId &&
          other.cuentaId == this.cuentaId &&
          other.cantidad == this.cantidad &&
          other.precioUnitarioCentavos == this.precioUnitarioCentavos &&
          other.costoUnitarioCentavos == this.costoUnitarioCentavos &&
          other.montoCentavos == this.montoCentavos &&
          other.anulaId == this.anulaId &&
          other.motivo == this.motivo &&
          other.nota == this.nota &&
          other.creadoEn == this.creadoEn);
}

class MovimientosCompanion extends UpdateCompanion<Movimiento> {
  final Value<String> id;
  final Value<String> tipo;
  final Value<int?> fecha;
  final Value<int> revisarFecha;
  final Value<String> usuario;
  final Value<String?> grupoId;
  final Value<String?> productoId;
  final Value<String?> cuentaId;
  final Value<int?> cantidad;
  final Value<int?> precioUnitarioCentavos;
  final Value<int?> costoUnitarioCentavos;
  final Value<int> montoCentavos;
  final Value<String?> anulaId;
  final Value<String?> motivo;
  final Value<String?> nota;
  final Value<int> creadoEn;
  final Value<int> rowid;
  const MovimientosCompanion({
    this.id = const Value.absent(),
    this.tipo = const Value.absent(),
    this.fecha = const Value.absent(),
    this.revisarFecha = const Value.absent(),
    this.usuario = const Value.absent(),
    this.grupoId = const Value.absent(),
    this.productoId = const Value.absent(),
    this.cuentaId = const Value.absent(),
    this.cantidad = const Value.absent(),
    this.precioUnitarioCentavos = const Value.absent(),
    this.costoUnitarioCentavos = const Value.absent(),
    this.montoCentavos = const Value.absent(),
    this.anulaId = const Value.absent(),
    this.motivo = const Value.absent(),
    this.nota = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MovimientosCompanion.insert({
    required String id,
    required String tipo,
    this.fecha = const Value.absent(),
    this.revisarFecha = const Value.absent(),
    required String usuario,
    this.grupoId = const Value.absent(),
    this.productoId = const Value.absent(),
    this.cuentaId = const Value.absent(),
    this.cantidad = const Value.absent(),
    this.precioUnitarioCentavos = const Value.absent(),
    this.costoUnitarioCentavos = const Value.absent(),
    required int montoCentavos,
    this.anulaId = const Value.absent(),
    this.motivo = const Value.absent(),
    this.nota = const Value.absent(),
    required int creadoEn,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       tipo = Value(tipo),
       usuario = Value(usuario),
       montoCentavos = Value(montoCentavos),
       creadoEn = Value(creadoEn);
  static Insertable<Movimiento> custom({
    Expression<String>? id,
    Expression<String>? tipo,
    Expression<int>? fecha,
    Expression<int>? revisarFecha,
    Expression<String>? usuario,
    Expression<String>? grupoId,
    Expression<String>? productoId,
    Expression<String>? cuentaId,
    Expression<int>? cantidad,
    Expression<int>? precioUnitarioCentavos,
    Expression<int>? costoUnitarioCentavos,
    Expression<int>? montoCentavos,
    Expression<String>? anulaId,
    Expression<String>? motivo,
    Expression<String>? nota,
    Expression<int>? creadoEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tipo != null) 'tipo': tipo,
      if (fecha != null) 'fecha': fecha,
      if (revisarFecha != null) 'revisar_fecha': revisarFecha,
      if (usuario != null) 'usuario': usuario,
      if (grupoId != null) 'grupo_id': grupoId,
      if (productoId != null) 'producto_id': productoId,
      if (cuentaId != null) 'cuenta_id': cuentaId,
      if (cantidad != null) 'cantidad': cantidad,
      if (precioUnitarioCentavos != null)
        'precio_unitario_centavos': precioUnitarioCentavos,
      if (costoUnitarioCentavos != null)
        'costo_unitario_centavos': costoUnitarioCentavos,
      if (montoCentavos != null) 'monto_centavos': montoCentavos,
      if (anulaId != null) 'anula_id': anulaId,
      if (motivo != null) 'motivo': motivo,
      if (nota != null) 'nota': nota,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MovimientosCompanion copyWith({
    Value<String>? id,
    Value<String>? tipo,
    Value<int?>? fecha,
    Value<int>? revisarFecha,
    Value<String>? usuario,
    Value<String?>? grupoId,
    Value<String?>? productoId,
    Value<String?>? cuentaId,
    Value<int?>? cantidad,
    Value<int?>? precioUnitarioCentavos,
    Value<int?>? costoUnitarioCentavos,
    Value<int>? montoCentavos,
    Value<String?>? anulaId,
    Value<String?>? motivo,
    Value<String?>? nota,
    Value<int>? creadoEn,
    Value<int>? rowid,
  }) {
    return MovimientosCompanion(
      id: id ?? this.id,
      tipo: tipo ?? this.tipo,
      fecha: fecha ?? this.fecha,
      revisarFecha: revisarFecha ?? this.revisarFecha,
      usuario: usuario ?? this.usuario,
      grupoId: grupoId ?? this.grupoId,
      productoId: productoId ?? this.productoId,
      cuentaId: cuentaId ?? this.cuentaId,
      cantidad: cantidad ?? this.cantidad,
      precioUnitarioCentavos:
          precioUnitarioCentavos ?? this.precioUnitarioCentavos,
      costoUnitarioCentavos:
          costoUnitarioCentavos ?? this.costoUnitarioCentavos,
      montoCentavos: montoCentavos ?? this.montoCentavos,
      anulaId: anulaId ?? this.anulaId,
      motivo: motivo ?? this.motivo,
      nota: nota ?? this.nota,
      creadoEn: creadoEn ?? this.creadoEn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(tipo.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<int>(fecha.value);
    }
    if (revisarFecha.present) {
      map['revisar_fecha'] = Variable<int>(revisarFecha.value);
    }
    if (usuario.present) {
      map['usuario'] = Variable<String>(usuario.value);
    }
    if (grupoId.present) {
      map['grupo_id'] = Variable<String>(grupoId.value);
    }
    if (productoId.present) {
      map['producto_id'] = Variable<String>(productoId.value);
    }
    if (cuentaId.present) {
      map['cuenta_id'] = Variable<String>(cuentaId.value);
    }
    if (cantidad.present) {
      map['cantidad'] = Variable<int>(cantidad.value);
    }
    if (precioUnitarioCentavos.present) {
      map['precio_unitario_centavos'] = Variable<int>(
        precioUnitarioCentavos.value,
      );
    }
    if (costoUnitarioCentavos.present) {
      map['costo_unitario_centavos'] = Variable<int>(
        costoUnitarioCentavos.value,
      );
    }
    if (montoCentavos.present) {
      map['monto_centavos'] = Variable<int>(montoCentavos.value);
    }
    if (anulaId.present) {
      map['anula_id'] = Variable<String>(anulaId.value);
    }
    if (motivo.present) {
      map['motivo'] = Variable<String>(motivo.value);
    }
    if (nota.present) {
      map['nota'] = Variable<String>(nota.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<int>(creadoEn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MovimientosCompanion(')
          ..write('id: $id, ')
          ..write('tipo: $tipo, ')
          ..write('fecha: $fecha, ')
          ..write('revisarFecha: $revisarFecha, ')
          ..write('usuario: $usuario, ')
          ..write('grupoId: $grupoId, ')
          ..write('productoId: $productoId, ')
          ..write('cuentaId: $cuentaId, ')
          ..write('cantidad: $cantidad, ')
          ..write('precioUnitarioCentavos: $precioUnitarioCentavos, ')
          ..write('costoUnitarioCentavos: $costoUnitarioCentavos, ')
          ..write('montoCentavos: $montoCentavos, ')
          ..write('anulaId: $anulaId, ')
          ..write('motivo: $motivo, ')
          ..write('nota: $nota, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class MediosPago extends Table with TableInfo<MediosPago, MediosPagoData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  MediosPago(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) = 36 AND id NOT GLOB \'*[^0-9a-f-]*\' AND substr(id, 9, 1) = \'-\' AND substr(id, 14, 1) = \'-\' AND substr(id, 19, 1) = \'-\' AND substr(id, 24, 1) = \'-\')',
  );
  static const VerificationMeta _movimientoIdMeta = const VerificationMeta(
    'movimientoId',
  );
  late final GeneratedColumn<String> movimientoId = GeneratedColumn<String>(
    'movimiento_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES movimientos(id)',
  );
  static const VerificationMeta _medioMeta = const VerificationMeta('medio');
  late final GeneratedColumn<String> medio = GeneratedColumn<String>(
    'medio',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (medio IN (\'billetes\', \'qr\'))',
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  late final GeneratedColumn<int> creadoEn = GeneratedColumn<int>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [id, movimientoId, medio, creadoEn];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'medios_pago';
  @override
  VerificationContext validateIntegrity(
    Insertable<MediosPagoData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('movimiento_id')) {
      context.handle(
        _movimientoIdMeta,
        movimientoId.isAcceptableOrUnknown(
          data['movimiento_id']!,
          _movimientoIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_movimientoIdMeta);
    }
    if (data.containsKey('medio')) {
      context.handle(
        _medioMeta,
        medio.isAcceptableOrUnknown(data['medio']!, _medioMeta),
      );
    } else if (isInserting) {
      context.missing(_medioMeta);
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MediosPagoData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MediosPagoData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      movimientoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}movimiento_id'],
      )!,
      medio: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}medio'],
      )!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}creado_en'],
      )!,
    );
  }

  @override
  MediosPago createAlias(String alias) {
    return MediosPago(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class MediosPagoData extends DataClass implements Insertable<MediosPagoData> {
  final String id;
  final String movimientoId;
  final String medio;
  final int creadoEn;
  const MediosPagoData({
    required this.id,
    required this.movimientoId,
    required this.medio,
    required this.creadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['movimiento_id'] = Variable<String>(movimientoId);
    map['medio'] = Variable<String>(medio);
    map['creado_en'] = Variable<int>(creadoEn);
    return map;
  }

  MediosPagoCompanion toCompanion(bool nullToAbsent) {
    return MediosPagoCompanion(
      id: Value(id),
      movimientoId: Value(movimientoId),
      medio: Value(medio),
      creadoEn: Value(creadoEn),
    );
  }

  factory MediosPagoData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MediosPagoData(
      id: serializer.fromJson<String>(json['id']),
      movimientoId: serializer.fromJson<String>(json['movimiento_id']),
      medio: serializer.fromJson<String>(json['medio']),
      creadoEn: serializer.fromJson<int>(json['creado_en']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'movimiento_id': serializer.toJson<String>(movimientoId),
      'medio': serializer.toJson<String>(medio),
      'creado_en': serializer.toJson<int>(creadoEn),
    };
  }

  MediosPagoData copyWith({
    String? id,
    String? movimientoId,
    String? medio,
    int? creadoEn,
  }) => MediosPagoData(
    id: id ?? this.id,
    movimientoId: movimientoId ?? this.movimientoId,
    medio: medio ?? this.medio,
    creadoEn: creadoEn ?? this.creadoEn,
  );
  MediosPagoData copyWithCompanion(MediosPagoCompanion data) {
    return MediosPagoData(
      id: data.id.present ? data.id.value : this.id,
      movimientoId: data.movimientoId.present
          ? data.movimientoId.value
          : this.movimientoId,
      medio: data.medio.present ? data.medio.value : this.medio,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MediosPagoData(')
          ..write('id: $id, ')
          ..write('movimientoId: $movimientoId, ')
          ..write('medio: $medio, ')
          ..write('creadoEn: $creadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, movimientoId, medio, creadoEn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MediosPagoData &&
          other.id == this.id &&
          other.movimientoId == this.movimientoId &&
          other.medio == this.medio &&
          other.creadoEn == this.creadoEn);
}

class MediosPagoCompanion extends UpdateCompanion<MediosPagoData> {
  final Value<String> id;
  final Value<String> movimientoId;
  final Value<String> medio;
  final Value<int> creadoEn;
  final Value<int> rowid;
  const MediosPagoCompanion({
    this.id = const Value.absent(),
    this.movimientoId = const Value.absent(),
    this.medio = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MediosPagoCompanion.insert({
    required String id,
    required String movimientoId,
    required String medio,
    required int creadoEn,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       movimientoId = Value(movimientoId),
       medio = Value(medio),
       creadoEn = Value(creadoEn);
  static Insertable<MediosPagoData> custom({
    Expression<String>? id,
    Expression<String>? movimientoId,
    Expression<String>? medio,
    Expression<int>? creadoEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (movimientoId != null) 'movimiento_id': movimientoId,
      if (medio != null) 'medio': medio,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MediosPagoCompanion copyWith({
    Value<String>? id,
    Value<String>? movimientoId,
    Value<String>? medio,
    Value<int>? creadoEn,
    Value<int>? rowid,
  }) {
    return MediosPagoCompanion(
      id: id ?? this.id,
      movimientoId: movimientoId ?? this.movimientoId,
      medio: medio ?? this.medio,
      creadoEn: creadoEn ?? this.creadoEn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (movimientoId.present) {
      map['movimiento_id'] = Variable<String>(movimientoId.value);
    }
    if (medio.present) {
      map['medio'] = Variable<String>(medio.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<int>(creadoEn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MediosPagoCompanion(')
          ..write('id: $id, ')
          ..write('movimientoId: $movimientoId, ')
          ..write('medio: $medio, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class CobroFiados extends Table with TableInfo<CobroFiados, CobroFiado> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  CobroFiados(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) = 36 AND id NOT GLOB \'*[^0-9a-f-]*\' AND substr(id, 9, 1) = \'-\' AND substr(id, 14, 1) = \'-\' AND substr(id, 19, 1) = \'-\' AND substr(id, 24, 1) = \'-\')',
  );
  static const VerificationMeta _cobroIdMeta = const VerificationMeta(
    'cobroId',
  );
  late final GeneratedColumn<String> cobroId = GeneratedColumn<String>(
    'cobro_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES movimientos(id)',
  );
  static const VerificationMeta _fiadoIdMeta = const VerificationMeta(
    'fiadoId',
  );
  late final GeneratedColumn<String> fiadoId = GeneratedColumn<String>(
    'fiado_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES movimientos(id)',
  );
  static const VerificationMeta _montoCentavosMeta = const VerificationMeta(
    'montoCentavos',
  );
  late final GeneratedColumn<int> montoCentavos = GeneratedColumn<int>(
    'monto_centavos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (monto_centavos > 0)',
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  late final GeneratedColumn<int> creadoEn = GeneratedColumn<int>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    cobroId,
    fiadoId,
    montoCentavos,
    creadoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cobro_fiados';
  @override
  VerificationContext validateIntegrity(
    Insertable<CobroFiado> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('cobro_id')) {
      context.handle(
        _cobroIdMeta,
        cobroId.isAcceptableOrUnknown(data['cobro_id']!, _cobroIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cobroIdMeta);
    }
    if (data.containsKey('fiado_id')) {
      context.handle(
        _fiadoIdMeta,
        fiadoId.isAcceptableOrUnknown(data['fiado_id']!, _fiadoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_fiadoIdMeta);
    }
    if (data.containsKey('monto_centavos')) {
      context.handle(
        _montoCentavosMeta,
        montoCentavos.isAcceptableOrUnknown(
          data['monto_centavos']!,
          _montoCentavosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_montoCentavosMeta);
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CobroFiado map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CobroFiado(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      cobroId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cobro_id'],
      )!,
      fiadoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fiado_id'],
      )!,
      montoCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monto_centavos'],
      )!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}creado_en'],
      )!,
    );
  }

  @override
  CobroFiados createAlias(String alias) {
    return CobroFiados(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class CobroFiado extends DataClass implements Insertable<CobroFiado> {
  final String id;
  final String cobroId;
  final String fiadoId;
  final int montoCentavos;
  final int creadoEn;
  const CobroFiado({
    required this.id,
    required this.cobroId,
    required this.fiadoId,
    required this.montoCentavos,
    required this.creadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['cobro_id'] = Variable<String>(cobroId);
    map['fiado_id'] = Variable<String>(fiadoId);
    map['monto_centavos'] = Variable<int>(montoCentavos);
    map['creado_en'] = Variable<int>(creadoEn);
    return map;
  }

  CobroFiadosCompanion toCompanion(bool nullToAbsent) {
    return CobroFiadosCompanion(
      id: Value(id),
      cobroId: Value(cobroId),
      fiadoId: Value(fiadoId),
      montoCentavos: Value(montoCentavos),
      creadoEn: Value(creadoEn),
    );
  }

  factory CobroFiado.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CobroFiado(
      id: serializer.fromJson<String>(json['id']),
      cobroId: serializer.fromJson<String>(json['cobro_id']),
      fiadoId: serializer.fromJson<String>(json['fiado_id']),
      montoCentavos: serializer.fromJson<int>(json['monto_centavos']),
      creadoEn: serializer.fromJson<int>(json['creado_en']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'cobro_id': serializer.toJson<String>(cobroId),
      'fiado_id': serializer.toJson<String>(fiadoId),
      'monto_centavos': serializer.toJson<int>(montoCentavos),
      'creado_en': serializer.toJson<int>(creadoEn),
    };
  }

  CobroFiado copyWith({
    String? id,
    String? cobroId,
    String? fiadoId,
    int? montoCentavos,
    int? creadoEn,
  }) => CobroFiado(
    id: id ?? this.id,
    cobroId: cobroId ?? this.cobroId,
    fiadoId: fiadoId ?? this.fiadoId,
    montoCentavos: montoCentavos ?? this.montoCentavos,
    creadoEn: creadoEn ?? this.creadoEn,
  );
  CobroFiado copyWithCompanion(CobroFiadosCompanion data) {
    return CobroFiado(
      id: data.id.present ? data.id.value : this.id,
      cobroId: data.cobroId.present ? data.cobroId.value : this.cobroId,
      fiadoId: data.fiadoId.present ? data.fiadoId.value : this.fiadoId,
      montoCentavos: data.montoCentavos.present
          ? data.montoCentavos.value
          : this.montoCentavos,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CobroFiado(')
          ..write('id: $id, ')
          ..write('cobroId: $cobroId, ')
          ..write('fiadoId: $fiadoId, ')
          ..write('montoCentavos: $montoCentavos, ')
          ..write('creadoEn: $creadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, cobroId, fiadoId, montoCentavos, creadoEn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CobroFiado &&
          other.id == this.id &&
          other.cobroId == this.cobroId &&
          other.fiadoId == this.fiadoId &&
          other.montoCentavos == this.montoCentavos &&
          other.creadoEn == this.creadoEn);
}

class CobroFiadosCompanion extends UpdateCompanion<CobroFiado> {
  final Value<String> id;
  final Value<String> cobroId;
  final Value<String> fiadoId;
  final Value<int> montoCentavos;
  final Value<int> creadoEn;
  final Value<int> rowid;
  const CobroFiadosCompanion({
    this.id = const Value.absent(),
    this.cobroId = const Value.absent(),
    this.fiadoId = const Value.absent(),
    this.montoCentavos = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CobroFiadosCompanion.insert({
    required String id,
    required String cobroId,
    required String fiadoId,
    required int montoCentavos,
    required int creadoEn,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       cobroId = Value(cobroId),
       fiadoId = Value(fiadoId),
       montoCentavos = Value(montoCentavos),
       creadoEn = Value(creadoEn);
  static Insertable<CobroFiado> custom({
    Expression<String>? id,
    Expression<String>? cobroId,
    Expression<String>? fiadoId,
    Expression<int>? montoCentavos,
    Expression<int>? creadoEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (cobroId != null) 'cobro_id': cobroId,
      if (fiadoId != null) 'fiado_id': fiadoId,
      if (montoCentavos != null) 'monto_centavos': montoCentavos,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CobroFiadosCompanion copyWith({
    Value<String>? id,
    Value<String>? cobroId,
    Value<String>? fiadoId,
    Value<int>? montoCentavos,
    Value<int>? creadoEn,
    Value<int>? rowid,
  }) {
    return CobroFiadosCompanion(
      id: id ?? this.id,
      cobroId: cobroId ?? this.cobroId,
      fiadoId: fiadoId ?? this.fiadoId,
      montoCentavos: montoCentavos ?? this.montoCentavos,
      creadoEn: creadoEn ?? this.creadoEn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (cobroId.present) {
      map['cobro_id'] = Variable<String>(cobroId.value);
    }
    if (fiadoId.present) {
      map['fiado_id'] = Variable<String>(fiadoId.value);
    }
    if (montoCentavos.present) {
      map['monto_centavos'] = Variable<int>(montoCentavos.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<int>(creadoEn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CobroFiadosCompanion(')
          ..write('id: $id, ')
          ..write('cobroId: $cobroId, ')
          ..write('fiadoId: $fiadoId, ')
          ..write('montoCentavos: $montoCentavos, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class MovimientosVigente extends DataClass {
  final String id;
  final String tipo;
  final int? fecha;
  final String usuario;
  final String? grupoId;
  final String? productoId;
  final String? cuentaId;
  final int? cantidad;
  final int? precioUnitarioCentavos;
  final int? costoUnitarioCentavos;
  final int montoCentavos;
  final int creadoEn;
  const MovimientosVigente({
    required this.id,
    required this.tipo,
    this.fecha,
    required this.usuario,
    this.grupoId,
    this.productoId,
    this.cuentaId,
    this.cantidad,
    this.precioUnitarioCentavos,
    this.costoUnitarioCentavos,
    required this.montoCentavos,
    required this.creadoEn,
  });
  factory MovimientosVigente.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MovimientosVigente(
      id: serializer.fromJson<String>(json['id']),
      tipo: serializer.fromJson<String>(json['tipo']),
      fecha: serializer.fromJson<int?>(json['fecha']),
      usuario: serializer.fromJson<String>(json['usuario']),
      grupoId: serializer.fromJson<String?>(json['grupo_id']),
      productoId: serializer.fromJson<String?>(json['producto_id']),
      cuentaId: serializer.fromJson<String?>(json['cuenta_id']),
      cantidad: serializer.fromJson<int?>(json['cantidad']),
      precioUnitarioCentavos: serializer.fromJson<int?>(
        json['precio_unitario_centavos'],
      ),
      costoUnitarioCentavos: serializer.fromJson<int?>(
        json['costo_unitario_centavos'],
      ),
      montoCentavos: serializer.fromJson<int>(json['monto_centavos']),
      creadoEn: serializer.fromJson<int>(json['creado_en']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'tipo': serializer.toJson<String>(tipo),
      'fecha': serializer.toJson<int?>(fecha),
      'usuario': serializer.toJson<String>(usuario),
      'grupo_id': serializer.toJson<String?>(grupoId),
      'producto_id': serializer.toJson<String?>(productoId),
      'cuenta_id': serializer.toJson<String?>(cuentaId),
      'cantidad': serializer.toJson<int?>(cantidad),
      'precio_unitario_centavos': serializer.toJson<int?>(
        precioUnitarioCentavos,
      ),
      'costo_unitario_centavos': serializer.toJson<int?>(costoUnitarioCentavos),
      'monto_centavos': serializer.toJson<int>(montoCentavos),
      'creado_en': serializer.toJson<int>(creadoEn),
    };
  }

  MovimientosVigente copyWith({
    String? id,
    String? tipo,
    Value<int?> fecha = const Value.absent(),
    String? usuario,
    Value<String?> grupoId = const Value.absent(),
    Value<String?> productoId = const Value.absent(),
    Value<String?> cuentaId = const Value.absent(),
    Value<int?> cantidad = const Value.absent(),
    Value<int?> precioUnitarioCentavos = const Value.absent(),
    Value<int?> costoUnitarioCentavos = const Value.absent(),
    int? montoCentavos,
    int? creadoEn,
  }) => MovimientosVigente(
    id: id ?? this.id,
    tipo: tipo ?? this.tipo,
    fecha: fecha.present ? fecha.value : this.fecha,
    usuario: usuario ?? this.usuario,
    grupoId: grupoId.present ? grupoId.value : this.grupoId,
    productoId: productoId.present ? productoId.value : this.productoId,
    cuentaId: cuentaId.present ? cuentaId.value : this.cuentaId,
    cantidad: cantidad.present ? cantidad.value : this.cantidad,
    precioUnitarioCentavos: precioUnitarioCentavos.present
        ? precioUnitarioCentavos.value
        : this.precioUnitarioCentavos,
    costoUnitarioCentavos: costoUnitarioCentavos.present
        ? costoUnitarioCentavos.value
        : this.costoUnitarioCentavos,
    montoCentavos: montoCentavos ?? this.montoCentavos,
    creadoEn: creadoEn ?? this.creadoEn,
  );
  @override
  String toString() {
    return (StringBuffer('MovimientosVigente(')
          ..write('id: $id, ')
          ..write('tipo: $tipo, ')
          ..write('fecha: $fecha, ')
          ..write('usuario: $usuario, ')
          ..write('grupoId: $grupoId, ')
          ..write('productoId: $productoId, ')
          ..write('cuentaId: $cuentaId, ')
          ..write('cantidad: $cantidad, ')
          ..write('precioUnitarioCentavos: $precioUnitarioCentavos, ')
          ..write('costoUnitarioCentavos: $costoUnitarioCentavos, ')
          ..write('montoCentavos: $montoCentavos, ')
          ..write('creadoEn: $creadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    tipo,
    fecha,
    usuario,
    grupoId,
    productoId,
    cuentaId,
    cantidad,
    precioUnitarioCentavos,
    costoUnitarioCentavos,
    montoCentavos,
    creadoEn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MovimientosVigente &&
          other.id == this.id &&
          other.tipo == this.tipo &&
          other.fecha == this.fecha &&
          other.usuario == this.usuario &&
          other.grupoId == this.grupoId &&
          other.productoId == this.productoId &&
          other.cuentaId == this.cuentaId &&
          other.cantidad == this.cantidad &&
          other.precioUnitarioCentavos == this.precioUnitarioCentavos &&
          other.costoUnitarioCentavos == this.costoUnitarioCentavos &&
          other.montoCentavos == this.montoCentavos &&
          other.creadoEn == this.creadoEn);
}

class MovimientosVigentes
    extends ViewInfo<MovimientosVigentes, MovimientosVigente>
    implements HasResultSet {
  final String? _alias;
  @override
  final _$BaseDatos attachedDatabase;
  MovimientosVigentes(this.attachedDatabase, [this._alias]);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tipo,
    fecha,
    usuario,
    grupoId,
    productoId,
    cuentaId,
    cantidad,
    precioUnitarioCentavos,
    costoUnitarioCentavos,
    montoCentavos,
    creadoEn,
  ];
  @override
  String get aliasedName => _alias ?? entityName;
  @override
  String get entityName => 'movimientos_vigentes';
  @override
  Map<SqlDialect, String> get createViewStatements => {
    SqlDialect.sqlite: 'CREATE VIEW movimientos_vigentes AS SELECT m.id, m.tipo, m.fecha, m.usuario, m.grupo_id, m.producto_id, m.cuenta_id, m.cantidad, m.precio_unitario_centavos, m.costo_unitario_centavos, m.monto_centavos, m.creado_en FROM movimientos AS m WHERE m.tipo <> \'anulacion\' AND NOT EXISTS (SELECT 1 FROM movimientos AS a WHERE a.anula_id = m.id)',
  };
  @override
  MovimientosVigentes get asDslTable => this;
  @override
  MovimientosVigente map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MovimientosVigente(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      tipo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo'],
      )!,
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fecha'],
      ),
      usuario: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usuario'],
      )!,
      grupoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grupo_id'],
      ),
      productoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}producto_id'],
      ),
      cuentaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cuenta_id'],
      ),
      cantidad: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cantidad'],
      ),
      precioUnitarioCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}precio_unitario_centavos'],
      ),
      costoUnitarioCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}costo_unitario_centavos'],
      ),
      montoCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monto_centavos'],
      )!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}creado_en'],
      )!,
    );
  }

  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<String> tipo = GeneratedColumn<String>(
    'tipo',
    aliasedName,
    false,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<int> fecha = GeneratedColumn<int>(
    'fecha',
    aliasedName,
    true,
    type: DriftSqlType.int,
  );
  late final GeneratedColumn<String> usuario = GeneratedColumn<String>(
    'usuario',
    aliasedName,
    false,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<String> grupoId = GeneratedColumn<String>(
    'grupo_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<String> productoId = GeneratedColumn<String>(
    'producto_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<String> cuentaId = GeneratedColumn<String>(
    'cuenta_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<int> cantidad = GeneratedColumn<int>(
    'cantidad',
    aliasedName,
    true,
    type: DriftSqlType.int,
  );
  late final GeneratedColumn<int> precioUnitarioCentavos = GeneratedColumn<int>(
    'precio_unitario_centavos',
    aliasedName,
    true,
    type: DriftSqlType.int,
  );
  late final GeneratedColumn<int> costoUnitarioCentavos = GeneratedColumn<int>(
    'costo_unitario_centavos',
    aliasedName,
    true,
    type: DriftSqlType.int,
  );
  late final GeneratedColumn<int> montoCentavos = GeneratedColumn<int>(
    'monto_centavos',
    aliasedName,
    false,
    type: DriftSqlType.int,
  );
  late final GeneratedColumn<int> creadoEn = GeneratedColumn<int>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
  );
  @override
  MovimientosVigentes createAlias(String alias) {
    return MovimientosVigentes(attachedDatabase, alias);
  }

  @override
  Query? get query => null;
  @override
  Set<String> get readTables => const {'movimientos', 'productos', 'cuentas'};
}

class Ajustes extends Table with TableInfo<Ajustes, Ajuste> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Ajustes(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _claveMeta = const VerificationMeta('clave');
  late final GeneratedColumn<String> clave = GeneratedColumn<String>(
    'clave',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(trim(clave)) > 0)',
  );
  static const VerificationMeta _valorMeta = const VerificationMeta('valor');
  late final GeneratedColumn<int> valor = GeneratedColumn<int>(
    'valor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [clave, valor];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ajustes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Ajuste> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('clave')) {
      context.handle(
        _claveMeta,
        clave.isAcceptableOrUnknown(data['clave']!, _claveMeta),
      );
    } else if (isInserting) {
      context.missing(_claveMeta);
    }
    if (data.containsKey('valor')) {
      context.handle(
        _valorMeta,
        valor.isAcceptableOrUnknown(data['valor']!, _valorMeta),
      );
    } else if (isInserting) {
      context.missing(_valorMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {clave};
  @override
  Ajuste map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Ajuste(
      clave: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}clave'],
      )!,
      valor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}valor'],
      )!,
    );
  }

  @override
  Ajustes createAlias(String alias) {
    return Ajustes(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class Ajuste extends DataClass implements Insertable<Ajuste> {
  final String clave;
  final int valor;
  const Ajuste({required this.clave, required this.valor});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['clave'] = Variable<String>(clave);
    map['valor'] = Variable<int>(valor);
    return map;
  }

  AjustesCompanion toCompanion(bool nullToAbsent) {
    return AjustesCompanion(clave: Value(clave), valor: Value(valor));
  }

  factory Ajuste.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Ajuste(
      clave: serializer.fromJson<String>(json['clave']),
      valor: serializer.fromJson<int>(json['valor']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'clave': serializer.toJson<String>(clave),
      'valor': serializer.toJson<int>(valor),
    };
  }

  Ajuste copyWith({String? clave, int? valor}) =>
      Ajuste(clave: clave ?? this.clave, valor: valor ?? this.valor);
  Ajuste copyWithCompanion(AjustesCompanion data) {
    return Ajuste(
      clave: data.clave.present ? data.clave.value : this.clave,
      valor: data.valor.present ? data.valor.value : this.valor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Ajuste(')
          ..write('clave: $clave, ')
          ..write('valor: $valor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(clave, valor);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Ajuste &&
          other.clave == this.clave &&
          other.valor == this.valor);
}

class AjustesCompanion extends UpdateCompanion<Ajuste> {
  final Value<String> clave;
  final Value<int> valor;
  final Value<int> rowid;
  const AjustesCompanion({
    this.clave = const Value.absent(),
    this.valor = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AjustesCompanion.insert({
    required String clave,
    required int valor,
    this.rowid = const Value.absent(),
  }) : clave = Value(clave),
       valor = Value(valor);
  static Insertable<Ajuste> custom({
    Expression<String>? clave,
    Expression<int>? valor,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (clave != null) 'clave': clave,
      if (valor != null) 'valor': valor,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AjustesCompanion copyWith({
    Value<String>? clave,
    Value<int>? valor,
    Value<int>? rowid,
  }) {
    return AjustesCompanion(
      clave: clave ?? this.clave,
      valor: valor ?? this.valor,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (clave.present) {
      map['clave'] = Variable<String>(clave.value);
    }
    if (valor.present) {
      map['valor'] = Variable<int>(valor.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AjustesCompanion(')
          ..write('clave: $clave, ')
          ..write('valor: $valor, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class ConteosCaja extends Table with TableInfo<ConteosCaja, ConteosCajaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  ConteosCaja(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) = 36 AND id NOT GLOB \'*[^0-9a-f-]*\' AND substr(id, 9, 1) = \'-\' AND substr(id, 14, 1) = \'-\' AND substr(id, 19, 1) = \'-\' AND substr(id, 24, 1) = \'-\')',
  );
  static const VerificationMeta _centavosMeta = const VerificationMeta(
    'centavos',
  );
  late final GeneratedColumn<int> centavos = GeneratedColumn<int>(
    'centavos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (centavos >= 0)',
  );
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  late final GeneratedColumn<int> fecha = GeneratedColumn<int>(
    'fecha',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _usuarioMeta = const VerificationMeta(
    'usuario',
  );
  late final GeneratedColumn<String> usuario = GeneratedColumn<String>(
    'usuario',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (usuario IN (\'abuela\'))',
  );
  static const VerificationMeta _notaMeta = const VerificationMeta('nota');
  late final GeneratedColumn<String> nota = GeneratedColumn<String>(
    'nota',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  late final GeneratedColumn<int> creadoEn = GeneratedColumn<int>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _momentoMeta = const VerificationMeta(
    'momento',
  );
  late final GeneratedColumn<String> momento = GeneratedColumn<String>(
    'momento',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (momento IS NULL OR momento IN (\'abrir\', \'cerrar\', \'otro\'))',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    centavos,
    fecha,
    usuario,
    nota,
    creadoEn,
    momento,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'conteos_caja';
  @override
  VerificationContext validateIntegrity(
    Insertable<ConteosCajaData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('centavos')) {
      context.handle(
        _centavosMeta,
        centavos.isAcceptableOrUnknown(data['centavos']!, _centavosMeta),
      );
    } else if (isInserting) {
      context.missing(_centavosMeta);
    }
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    } else if (isInserting) {
      context.missing(_fechaMeta);
    }
    if (data.containsKey('usuario')) {
      context.handle(
        _usuarioMeta,
        usuario.isAcceptableOrUnknown(data['usuario']!, _usuarioMeta),
      );
    } else if (isInserting) {
      context.missing(_usuarioMeta);
    }
    if (data.containsKey('nota')) {
      context.handle(
        _notaMeta,
        nota.isAcceptableOrUnknown(data['nota']!, _notaMeta),
      );
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    if (data.containsKey('momento')) {
      context.handle(
        _momentoMeta,
        momento.isAcceptableOrUnknown(data['momento']!, _momentoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ConteosCajaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConteosCajaData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      centavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}centavos'],
      )!,
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fecha'],
      )!,
      usuario: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usuario'],
      )!,
      nota: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nota'],
      ),
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}creado_en'],
      )!,
      momento: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}momento'],
      ),
    );
  }

  @override
  ConteosCaja createAlias(String alias) {
    return ConteosCaja(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class ConteosCajaData extends DataClass implements Insertable<ConteosCajaData> {
  final String id;
  final int centavos;
  final int fecha;
  final String usuario;
  final String? nota;
  final int creadoEn;

  /// v7: cuándo se contó. NULL = conteo viejo o suelto (los de la beta 2.3 quedan así).
  final String? momento;
  const ConteosCajaData({
    required this.id,
    required this.centavos,
    required this.fecha,
    required this.usuario,
    this.nota,
    required this.creadoEn,
    this.momento,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['centavos'] = Variable<int>(centavos);
    map['fecha'] = Variable<int>(fecha);
    map['usuario'] = Variable<String>(usuario);
    if (!nullToAbsent || nota != null) {
      map['nota'] = Variable<String>(nota);
    }
    map['creado_en'] = Variable<int>(creadoEn);
    if (!nullToAbsent || momento != null) {
      map['momento'] = Variable<String>(momento);
    }
    return map;
  }

  ConteosCajaCompanion toCompanion(bool nullToAbsent) {
    return ConteosCajaCompanion(
      id: Value(id),
      centavos: Value(centavos),
      fecha: Value(fecha),
      usuario: Value(usuario),
      nota: nota == null && nullToAbsent ? const Value.absent() : Value(nota),
      creadoEn: Value(creadoEn),
      momento: momento == null && nullToAbsent
          ? const Value.absent()
          : Value(momento),
    );
  }

  factory ConteosCajaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConteosCajaData(
      id: serializer.fromJson<String>(json['id']),
      centavos: serializer.fromJson<int>(json['centavos']),
      fecha: serializer.fromJson<int>(json['fecha']),
      usuario: serializer.fromJson<String>(json['usuario']),
      nota: serializer.fromJson<String?>(json['nota']),
      creadoEn: serializer.fromJson<int>(json['creado_en']),
      momento: serializer.fromJson<String?>(json['momento']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'centavos': serializer.toJson<int>(centavos),
      'fecha': serializer.toJson<int>(fecha),
      'usuario': serializer.toJson<String>(usuario),
      'nota': serializer.toJson<String?>(nota),
      'creado_en': serializer.toJson<int>(creadoEn),
      'momento': serializer.toJson<String?>(momento),
    };
  }

  ConteosCajaData copyWith({
    String? id,
    int? centavos,
    int? fecha,
    String? usuario,
    Value<String?> nota = const Value.absent(),
    int? creadoEn,
    Value<String?> momento = const Value.absent(),
  }) => ConteosCajaData(
    id: id ?? this.id,
    centavos: centavos ?? this.centavos,
    fecha: fecha ?? this.fecha,
    usuario: usuario ?? this.usuario,
    nota: nota.present ? nota.value : this.nota,
    creadoEn: creadoEn ?? this.creadoEn,
    momento: momento.present ? momento.value : this.momento,
  );
  ConteosCajaData copyWithCompanion(ConteosCajaCompanion data) {
    return ConteosCajaData(
      id: data.id.present ? data.id.value : this.id,
      centavos: data.centavos.present ? data.centavos.value : this.centavos,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
      usuario: data.usuario.present ? data.usuario.value : this.usuario,
      nota: data.nota.present ? data.nota.value : this.nota,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      momento: data.momento.present ? data.momento.value : this.momento,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConteosCajaData(')
          ..write('id: $id, ')
          ..write('centavos: $centavos, ')
          ..write('fecha: $fecha, ')
          ..write('usuario: $usuario, ')
          ..write('nota: $nota, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('momento: $momento')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, centavos, fecha, usuario, nota, creadoEn, momento);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConteosCajaData &&
          other.id == this.id &&
          other.centavos == this.centavos &&
          other.fecha == this.fecha &&
          other.usuario == this.usuario &&
          other.nota == this.nota &&
          other.creadoEn == this.creadoEn &&
          other.momento == this.momento);
}

class ConteosCajaCompanion extends UpdateCompanion<ConteosCajaData> {
  final Value<String> id;
  final Value<int> centavos;
  final Value<int> fecha;
  final Value<String> usuario;
  final Value<String?> nota;
  final Value<int> creadoEn;
  final Value<String?> momento;
  final Value<int> rowid;
  const ConteosCajaCompanion({
    this.id = const Value.absent(),
    this.centavos = const Value.absent(),
    this.fecha = const Value.absent(),
    this.usuario = const Value.absent(),
    this.nota = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.momento = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ConteosCajaCompanion.insert({
    required String id,
    required int centavos,
    required int fecha,
    required String usuario,
    this.nota = const Value.absent(),
    required int creadoEn,
    this.momento = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       centavos = Value(centavos),
       fecha = Value(fecha),
       usuario = Value(usuario),
       creadoEn = Value(creadoEn);
  static Insertable<ConteosCajaData> custom({
    Expression<String>? id,
    Expression<int>? centavos,
    Expression<int>? fecha,
    Expression<String>? usuario,
    Expression<String>? nota,
    Expression<int>? creadoEn,
    Expression<String>? momento,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (centavos != null) 'centavos': centavos,
      if (fecha != null) 'fecha': fecha,
      if (usuario != null) 'usuario': usuario,
      if (nota != null) 'nota': nota,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (momento != null) 'momento': momento,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ConteosCajaCompanion copyWith({
    Value<String>? id,
    Value<int>? centavos,
    Value<int>? fecha,
    Value<String>? usuario,
    Value<String?>? nota,
    Value<int>? creadoEn,
    Value<String?>? momento,
    Value<int>? rowid,
  }) {
    return ConteosCajaCompanion(
      id: id ?? this.id,
      centavos: centavos ?? this.centavos,
      fecha: fecha ?? this.fecha,
      usuario: usuario ?? this.usuario,
      nota: nota ?? this.nota,
      creadoEn: creadoEn ?? this.creadoEn,
      momento: momento ?? this.momento,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (centavos.present) {
      map['centavos'] = Variable<int>(centavos.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<int>(fecha.value);
    }
    if (usuario.present) {
      map['usuario'] = Variable<String>(usuario.value);
    }
    if (nota.present) {
      map['nota'] = Variable<String>(nota.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<int>(creadoEn.value);
    }
    if (momento.present) {
      map['momento'] = Variable<String>(momento.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConteosCajaCompanion(')
          ..write('id: $id, ')
          ..write('centavos: $centavos, ')
          ..write('fecha: $fecha, ')
          ..write('usuario: $usuario, ')
          ..write('nota: $nota, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('momento: $momento, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class ConteoBilletes extends Table
    with TableInfo<ConteoBilletes, ConteoBillete> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  ConteoBilletes(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) = 36 AND id NOT GLOB \'*[^0-9a-f-]*\' AND substr(id, 9, 1) = \'-\' AND substr(id, 14, 1) = \'-\' AND substr(id, 19, 1) = \'-\' AND substr(id, 24, 1) = \'-\')',
  );
  static const VerificationMeta _conteoIdMeta = const VerificationMeta(
    'conteoId',
  );
  late final GeneratedColumn<String> conteoId = GeneratedColumn<String>(
    'conteo_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES conteos_caja(id)',
  );
  static const VerificationMeta _denominacionCentavosMeta =
      const VerificationMeta('denominacionCentavos');
  late final GeneratedColumn<int> denominacionCentavos = GeneratedColumn<int>(
    'denominacion_centavos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (denominacion_centavos IN (20000, 10000, 5000, 2000, 1000, 500, 200, 100, 50, 20, 10))',
  );
  static const VerificationMeta _cantidadMeta = const VerificationMeta(
    'cantidad',
  );
  late final GeneratedColumn<int> cantidad = GeneratedColumn<int>(
    'cantidad',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (cantidad > 0)',
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  late final GeneratedColumn<int> creadoEn = GeneratedColumn<int>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    conteoId,
    denominacionCentavos,
    cantidad,
    creadoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'conteo_billetes';
  @override
  VerificationContext validateIntegrity(
    Insertable<ConteoBillete> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('conteo_id')) {
      context.handle(
        _conteoIdMeta,
        conteoId.isAcceptableOrUnknown(data['conteo_id']!, _conteoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_conteoIdMeta);
    }
    if (data.containsKey('denominacion_centavos')) {
      context.handle(
        _denominacionCentavosMeta,
        denominacionCentavos.isAcceptableOrUnknown(
          data['denominacion_centavos']!,
          _denominacionCentavosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_denominacionCentavosMeta);
    }
    if (data.containsKey('cantidad')) {
      context.handle(
        _cantidadMeta,
        cantidad.isAcceptableOrUnknown(data['cantidad']!, _cantidadMeta),
      );
    } else if (isInserting) {
      context.missing(_cantidadMeta);
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ConteoBillete map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConteoBillete(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      conteoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conteo_id'],
      )!,
      denominacionCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}denominacion_centavos'],
      )!,
      cantidad: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cantidad'],
      )!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}creado_en'],
      )!,
    );
  }

  @override
  ConteoBilletes createAlias(String alias) {
    return ConteoBilletes(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class ConteoBillete extends DataClass implements Insertable<ConteoBillete> {
  final String id;
  final String conteoId;
  final int denominacionCentavos;
  final int cantidad;
  final int creadoEn;
  const ConteoBillete({
    required this.id,
    required this.conteoId,
    required this.denominacionCentavos,
    required this.cantidad,
    required this.creadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['conteo_id'] = Variable<String>(conteoId);
    map['denominacion_centavos'] = Variable<int>(denominacionCentavos);
    map['cantidad'] = Variable<int>(cantidad);
    map['creado_en'] = Variable<int>(creadoEn);
    return map;
  }

  ConteoBilletesCompanion toCompanion(bool nullToAbsent) {
    return ConteoBilletesCompanion(
      id: Value(id),
      conteoId: Value(conteoId),
      denominacionCentavos: Value(denominacionCentavos),
      cantidad: Value(cantidad),
      creadoEn: Value(creadoEn),
    );
  }

  factory ConteoBillete.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConteoBillete(
      id: serializer.fromJson<String>(json['id']),
      conteoId: serializer.fromJson<String>(json['conteo_id']),
      denominacionCentavos: serializer.fromJson<int>(
        json['denominacion_centavos'],
      ),
      cantidad: serializer.fromJson<int>(json['cantidad']),
      creadoEn: serializer.fromJson<int>(json['creado_en']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'conteo_id': serializer.toJson<String>(conteoId),
      'denominacion_centavos': serializer.toJson<int>(denominacionCentavos),
      'cantidad': serializer.toJson<int>(cantidad),
      'creado_en': serializer.toJson<int>(creadoEn),
    };
  }

  ConteoBillete copyWith({
    String? id,
    String? conteoId,
    int? denominacionCentavos,
    int? cantidad,
    int? creadoEn,
  }) => ConteoBillete(
    id: id ?? this.id,
    conteoId: conteoId ?? this.conteoId,
    denominacionCentavos: denominacionCentavos ?? this.denominacionCentavos,
    cantidad: cantidad ?? this.cantidad,
    creadoEn: creadoEn ?? this.creadoEn,
  );
  ConteoBillete copyWithCompanion(ConteoBilletesCompanion data) {
    return ConteoBillete(
      id: data.id.present ? data.id.value : this.id,
      conteoId: data.conteoId.present ? data.conteoId.value : this.conteoId,
      denominacionCentavos: data.denominacionCentavos.present
          ? data.denominacionCentavos.value
          : this.denominacionCentavos,
      cantidad: data.cantidad.present ? data.cantidad.value : this.cantidad,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConteoBillete(')
          ..write('id: $id, ')
          ..write('conteoId: $conteoId, ')
          ..write('denominacionCentavos: $denominacionCentavos, ')
          ..write('cantidad: $cantidad, ')
          ..write('creadoEn: $creadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, conteoId, denominacionCentavos, cantidad, creadoEn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConteoBillete &&
          other.id == this.id &&
          other.conteoId == this.conteoId &&
          other.denominacionCentavos == this.denominacionCentavos &&
          other.cantidad == this.cantidad &&
          other.creadoEn == this.creadoEn);
}

class ConteoBilletesCompanion extends UpdateCompanion<ConteoBillete> {
  final Value<String> id;
  final Value<String> conteoId;
  final Value<int> denominacionCentavos;
  final Value<int> cantidad;
  final Value<int> creadoEn;
  final Value<int> rowid;
  const ConteoBilletesCompanion({
    this.id = const Value.absent(),
    this.conteoId = const Value.absent(),
    this.denominacionCentavos = const Value.absent(),
    this.cantidad = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ConteoBilletesCompanion.insert({
    required String id,
    required String conteoId,
    required int denominacionCentavos,
    required int cantidad,
    required int creadoEn,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       conteoId = Value(conteoId),
       denominacionCentavos = Value(denominacionCentavos),
       cantidad = Value(cantidad),
       creadoEn = Value(creadoEn);
  static Insertable<ConteoBillete> custom({
    Expression<String>? id,
    Expression<String>? conteoId,
    Expression<int>? denominacionCentavos,
    Expression<int>? cantidad,
    Expression<int>? creadoEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (conteoId != null) 'conteo_id': conteoId,
      if (denominacionCentavos != null)
        'denominacion_centavos': denominacionCentavos,
      if (cantidad != null) 'cantidad': cantidad,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ConteoBilletesCompanion copyWith({
    Value<String>? id,
    Value<String>? conteoId,
    Value<int>? denominacionCentavos,
    Value<int>? cantidad,
    Value<int>? creadoEn,
    Value<int>? rowid,
  }) {
    return ConteoBilletesCompanion(
      id: id ?? this.id,
      conteoId: conteoId ?? this.conteoId,
      denominacionCentavos: denominacionCentavos ?? this.denominacionCentavos,
      cantidad: cantidad ?? this.cantidad,
      creadoEn: creadoEn ?? this.creadoEn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (conteoId.present) {
      map['conteo_id'] = Variable<String>(conteoId.value);
    }
    if (denominacionCentavos.present) {
      map['denominacion_centavos'] = Variable<int>(denominacionCentavos.value);
    }
    if (cantidad.present) {
      map['cantidad'] = Variable<int>(cantidad.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<int>(creadoEn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConteoBilletesCompanion(')
          ..write('id: $id, ')
          ..write('conteoId: $conteoId, ')
          ..write('denominacionCentavos: $denominacionCentavos, ')
          ..write('cantidad: $cantidad, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class PagosVenta extends Table with TableInfo<PagosVenta, PagosVentaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  PagosVenta(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) = 36 AND id NOT GLOB \'*[^0-9a-f-]*\' AND substr(id, 9, 1) = \'-\' AND substr(id, 14, 1) = \'-\' AND substr(id, 19, 1) = \'-\' AND substr(id, 24, 1) = \'-\')',
  );
  static const VerificationMeta _grupoIdMeta = const VerificationMeta(
    'grupoId',
  );
  late final GeneratedColumn<String> grupoId = GeneratedColumn<String>(
    'grupo_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(grupo_id) = 36)',
  );
  static const VerificationMeta _recibidoCentavosMeta = const VerificationMeta(
    'recibidoCentavos',
  );
  late final GeneratedColumn<int> recibidoCentavos = GeneratedColumn<int>(
    'recibido_centavos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (recibido_centavos > 0)',
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  late final GeneratedColumn<int> creadoEn = GeneratedColumn<int>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    grupoId,
    recibidoCentavos,
    creadoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pagos_venta';
  @override
  VerificationContext validateIntegrity(
    Insertable<PagosVentaData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('grupo_id')) {
      context.handle(
        _grupoIdMeta,
        grupoId.isAcceptableOrUnknown(data['grupo_id']!, _grupoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_grupoIdMeta);
    }
    if (data.containsKey('recibido_centavos')) {
      context.handle(
        _recibidoCentavosMeta,
        recibidoCentavos.isAcceptableOrUnknown(
          data['recibido_centavos']!,
          _recibidoCentavosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recibidoCentavosMeta);
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PagosVentaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PagosVentaData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      grupoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grupo_id'],
      )!,
      recibidoCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recibido_centavos'],
      )!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}creado_en'],
      )!,
    );
  }

  @override
  PagosVenta createAlias(String alias) {
    return PagosVenta(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class PagosVentaData extends DataClass implements Insertable<PagosVentaData> {
  final String id;
  final String grupoId;
  final int recibidoCentavos;
  final int creadoEn;
  const PagosVentaData({
    required this.id,
    required this.grupoId,
    required this.recibidoCentavos,
    required this.creadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['grupo_id'] = Variable<String>(grupoId);
    map['recibido_centavos'] = Variable<int>(recibidoCentavos);
    map['creado_en'] = Variable<int>(creadoEn);
    return map;
  }

  PagosVentaCompanion toCompanion(bool nullToAbsent) {
    return PagosVentaCompanion(
      id: Value(id),
      grupoId: Value(grupoId),
      recibidoCentavos: Value(recibidoCentavos),
      creadoEn: Value(creadoEn),
    );
  }

  factory PagosVentaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PagosVentaData(
      id: serializer.fromJson<String>(json['id']),
      grupoId: serializer.fromJson<String>(json['grupo_id']),
      recibidoCentavos: serializer.fromJson<int>(json['recibido_centavos']),
      creadoEn: serializer.fromJson<int>(json['creado_en']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'grupo_id': serializer.toJson<String>(grupoId),
      'recibido_centavos': serializer.toJson<int>(recibidoCentavos),
      'creado_en': serializer.toJson<int>(creadoEn),
    };
  }

  PagosVentaData copyWith({
    String? id,
    String? grupoId,
    int? recibidoCentavos,
    int? creadoEn,
  }) => PagosVentaData(
    id: id ?? this.id,
    grupoId: grupoId ?? this.grupoId,
    recibidoCentavos: recibidoCentavos ?? this.recibidoCentavos,
    creadoEn: creadoEn ?? this.creadoEn,
  );
  PagosVentaData copyWithCompanion(PagosVentaCompanion data) {
    return PagosVentaData(
      id: data.id.present ? data.id.value : this.id,
      grupoId: data.grupoId.present ? data.grupoId.value : this.grupoId,
      recibidoCentavos: data.recibidoCentavos.present
          ? data.recibidoCentavos.value
          : this.recibidoCentavos,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PagosVentaData(')
          ..write('id: $id, ')
          ..write('grupoId: $grupoId, ')
          ..write('recibidoCentavos: $recibidoCentavos, ')
          ..write('creadoEn: $creadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, grupoId, recibidoCentavos, creadoEn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PagosVentaData &&
          other.id == this.id &&
          other.grupoId == this.grupoId &&
          other.recibidoCentavos == this.recibidoCentavos &&
          other.creadoEn == this.creadoEn);
}

class PagosVentaCompanion extends UpdateCompanion<PagosVentaData> {
  final Value<String> id;
  final Value<String> grupoId;
  final Value<int> recibidoCentavos;
  final Value<int> creadoEn;
  final Value<int> rowid;
  const PagosVentaCompanion({
    this.id = const Value.absent(),
    this.grupoId = const Value.absent(),
    this.recibidoCentavos = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PagosVentaCompanion.insert({
    required String id,
    required String grupoId,
    required int recibidoCentavos,
    required int creadoEn,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       grupoId = Value(grupoId),
       recibidoCentavos = Value(recibidoCentavos),
       creadoEn = Value(creadoEn);
  static Insertable<PagosVentaData> custom({
    Expression<String>? id,
    Expression<String>? grupoId,
    Expression<int>? recibidoCentavos,
    Expression<int>? creadoEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (grupoId != null) 'grupo_id': grupoId,
      if (recibidoCentavos != null) 'recibido_centavos': recibidoCentavos,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PagosVentaCompanion copyWith({
    Value<String>? id,
    Value<String>? grupoId,
    Value<int>? recibidoCentavos,
    Value<int>? creadoEn,
    Value<int>? rowid,
  }) {
    return PagosVentaCompanion(
      id: id ?? this.id,
      grupoId: grupoId ?? this.grupoId,
      recibidoCentavos: recibidoCentavos ?? this.recibidoCentavos,
      creadoEn: creadoEn ?? this.creadoEn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (grupoId.present) {
      map['grupo_id'] = Variable<String>(grupoId.value);
    }
    if (recibidoCentavos.present) {
      map['recibido_centavos'] = Variable<int>(recibidoCentavos.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<int>(creadoEn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PagosVentaCompanion(')
          ..write('id: $id, ')
          ..write('grupoId: $grupoId, ')
          ..write('recibidoCentavos: $recibidoCentavos, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class PreciosReferencia extends Table
    with TableInfo<PreciosReferencia, PreciosReferenciaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  PreciosReferencia(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) = 36 AND id NOT GLOB \'*[^0-9a-f-]*\' AND substr(id, 9, 1) = \'-\' AND substr(id, 14, 1) = \'-\' AND substr(id, 19, 1) = \'-\' AND substr(id, 24, 1) = \'-\')',
  );
  static const VerificationMeta _productoIdMeta = const VerificationMeta(
    'productoId',
  );
  late final GeneratedColumn<String> productoId = GeneratedColumn<String>(
    'producto_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES productos(id)',
  );
  static const VerificationMeta _centavosMeta = const VerificationMeta(
    'centavos',
  );
  late final GeneratedColumn<int> centavos = GeneratedColumn<int>(
    'centavos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (centavos > 0)',
  );
  static const VerificationMeta _lugarTipoMeta = const VerificationMeta(
    'lugarTipo',
  );
  late final GeneratedColumn<String> lugarTipo = GeneratedColumn<String>(
    'lugar_tipo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (lugar_tipo IN (\'barrio\', \'mercado\', \'supermercado\'))',
  );
  static const VerificationMeta _lugarMeta = const VerificationMeta('lugar');
  late final GeneratedColumn<String> lugar = GeneratedColumn<String>(
    'lugar',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _ciudadMeta = const VerificationMeta('ciudad');
  late final GeneratedColumn<String> ciudad = GeneratedColumn<String>(
    'ciudad',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  late final GeneratedColumn<int> fecha = GeneratedColumn<int>(
    'fecha',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _linkMeta = const VerificationMeta('link');
  late final GeneratedColumn<String> link = GeneratedColumn<String>(
    'link',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  late final GeneratedColumn<int> creadoEn = GeneratedColumn<int>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    productoId,
    centavos,
    lugarTipo,
    lugar,
    ciudad,
    fecha,
    link,
    creadoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'precios_referencia';
  @override
  VerificationContext validateIntegrity(
    Insertable<PreciosReferenciaData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('producto_id')) {
      context.handle(
        _productoIdMeta,
        productoId.isAcceptableOrUnknown(data['producto_id']!, _productoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productoIdMeta);
    }
    if (data.containsKey('centavos')) {
      context.handle(
        _centavosMeta,
        centavos.isAcceptableOrUnknown(data['centavos']!, _centavosMeta),
      );
    } else if (isInserting) {
      context.missing(_centavosMeta);
    }
    if (data.containsKey('lugar_tipo')) {
      context.handle(
        _lugarTipoMeta,
        lugarTipo.isAcceptableOrUnknown(data['lugar_tipo']!, _lugarTipoMeta),
      );
    } else if (isInserting) {
      context.missing(_lugarTipoMeta);
    }
    if (data.containsKey('lugar')) {
      context.handle(
        _lugarMeta,
        lugar.isAcceptableOrUnknown(data['lugar']!, _lugarMeta),
      );
    }
    if (data.containsKey('ciudad')) {
      context.handle(
        _ciudadMeta,
        ciudad.isAcceptableOrUnknown(data['ciudad']!, _ciudadMeta),
      );
    }
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    }
    if (data.containsKey('link')) {
      context.handle(
        _linkMeta,
        link.isAcceptableOrUnknown(data['link']!, _linkMeta),
      );
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PreciosReferenciaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PreciosReferenciaData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      productoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}producto_id'],
      )!,
      centavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}centavos'],
      )!,
      lugarTipo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lugar_tipo'],
      )!,
      lugar: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lugar'],
      ),
      ciudad: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ciudad'],
      ),
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fecha'],
      ),
      link: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}link'],
      ),
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}creado_en'],
      )!,
    );
  }

  @override
  PreciosReferencia createAlias(String alias) {
    return PreciosReferencia(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class PreciosReferenciaData extends DataClass
    implements Insertable<PreciosReferenciaData> {
  final String id;
  final String productoId;
  final int centavos;
  final String lugarTipo;
  final String? lugar;
  final String? ciudad;
  final int? fecha;

  /// NULL = la fuente no dice la fecha
  final String? link;
  final int creadoEn;
  const PreciosReferenciaData({
    required this.id,
    required this.productoId,
    required this.centavos,
    required this.lugarTipo,
    this.lugar,
    this.ciudad,
    this.fecha,
    this.link,
    required this.creadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['producto_id'] = Variable<String>(productoId);
    map['centavos'] = Variable<int>(centavos);
    map['lugar_tipo'] = Variable<String>(lugarTipo);
    if (!nullToAbsent || lugar != null) {
      map['lugar'] = Variable<String>(lugar);
    }
    if (!nullToAbsent || ciudad != null) {
      map['ciudad'] = Variable<String>(ciudad);
    }
    if (!nullToAbsent || fecha != null) {
      map['fecha'] = Variable<int>(fecha);
    }
    if (!nullToAbsent || link != null) {
      map['link'] = Variable<String>(link);
    }
    map['creado_en'] = Variable<int>(creadoEn);
    return map;
  }

  PreciosReferenciaCompanion toCompanion(bool nullToAbsent) {
    return PreciosReferenciaCompanion(
      id: Value(id),
      productoId: Value(productoId),
      centavos: Value(centavos),
      lugarTipo: Value(lugarTipo),
      lugar: lugar == null && nullToAbsent
          ? const Value.absent()
          : Value(lugar),
      ciudad: ciudad == null && nullToAbsent
          ? const Value.absent()
          : Value(ciudad),
      fecha: fecha == null && nullToAbsent
          ? const Value.absent()
          : Value(fecha),
      link: link == null && nullToAbsent ? const Value.absent() : Value(link),
      creadoEn: Value(creadoEn),
    );
  }

  factory PreciosReferenciaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PreciosReferenciaData(
      id: serializer.fromJson<String>(json['id']),
      productoId: serializer.fromJson<String>(json['producto_id']),
      centavos: serializer.fromJson<int>(json['centavos']),
      lugarTipo: serializer.fromJson<String>(json['lugar_tipo']),
      lugar: serializer.fromJson<String?>(json['lugar']),
      ciudad: serializer.fromJson<String?>(json['ciudad']),
      fecha: serializer.fromJson<int?>(json['fecha']),
      link: serializer.fromJson<String?>(json['link']),
      creadoEn: serializer.fromJson<int>(json['creado_en']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'producto_id': serializer.toJson<String>(productoId),
      'centavos': serializer.toJson<int>(centavos),
      'lugar_tipo': serializer.toJson<String>(lugarTipo),
      'lugar': serializer.toJson<String?>(lugar),
      'ciudad': serializer.toJson<String?>(ciudad),
      'fecha': serializer.toJson<int?>(fecha),
      'link': serializer.toJson<String?>(link),
      'creado_en': serializer.toJson<int>(creadoEn),
    };
  }

  PreciosReferenciaData copyWith({
    String? id,
    String? productoId,
    int? centavos,
    String? lugarTipo,
    Value<String?> lugar = const Value.absent(),
    Value<String?> ciudad = const Value.absent(),
    Value<int?> fecha = const Value.absent(),
    Value<String?> link = const Value.absent(),
    int? creadoEn,
  }) => PreciosReferenciaData(
    id: id ?? this.id,
    productoId: productoId ?? this.productoId,
    centavos: centavos ?? this.centavos,
    lugarTipo: lugarTipo ?? this.lugarTipo,
    lugar: lugar.present ? lugar.value : this.lugar,
    ciudad: ciudad.present ? ciudad.value : this.ciudad,
    fecha: fecha.present ? fecha.value : this.fecha,
    link: link.present ? link.value : this.link,
    creadoEn: creadoEn ?? this.creadoEn,
  );
  PreciosReferenciaData copyWithCompanion(PreciosReferenciaCompanion data) {
    return PreciosReferenciaData(
      id: data.id.present ? data.id.value : this.id,
      productoId: data.productoId.present
          ? data.productoId.value
          : this.productoId,
      centavos: data.centavos.present ? data.centavos.value : this.centavos,
      lugarTipo: data.lugarTipo.present ? data.lugarTipo.value : this.lugarTipo,
      lugar: data.lugar.present ? data.lugar.value : this.lugar,
      ciudad: data.ciudad.present ? data.ciudad.value : this.ciudad,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
      link: data.link.present ? data.link.value : this.link,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PreciosReferenciaData(')
          ..write('id: $id, ')
          ..write('productoId: $productoId, ')
          ..write('centavos: $centavos, ')
          ..write('lugarTipo: $lugarTipo, ')
          ..write('lugar: $lugar, ')
          ..write('ciudad: $ciudad, ')
          ..write('fecha: $fecha, ')
          ..write('link: $link, ')
          ..write('creadoEn: $creadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    productoId,
    centavos,
    lugarTipo,
    lugar,
    ciudad,
    fecha,
    link,
    creadoEn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PreciosReferenciaData &&
          other.id == this.id &&
          other.productoId == this.productoId &&
          other.centavos == this.centavos &&
          other.lugarTipo == this.lugarTipo &&
          other.lugar == this.lugar &&
          other.ciudad == this.ciudad &&
          other.fecha == this.fecha &&
          other.link == this.link &&
          other.creadoEn == this.creadoEn);
}

class PreciosReferenciaCompanion
    extends UpdateCompanion<PreciosReferenciaData> {
  final Value<String> id;
  final Value<String> productoId;
  final Value<int> centavos;
  final Value<String> lugarTipo;
  final Value<String?> lugar;
  final Value<String?> ciudad;
  final Value<int?> fecha;
  final Value<String?> link;
  final Value<int> creadoEn;
  final Value<int> rowid;
  const PreciosReferenciaCompanion({
    this.id = const Value.absent(),
    this.productoId = const Value.absent(),
    this.centavos = const Value.absent(),
    this.lugarTipo = const Value.absent(),
    this.lugar = const Value.absent(),
    this.ciudad = const Value.absent(),
    this.fecha = const Value.absent(),
    this.link = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PreciosReferenciaCompanion.insert({
    required String id,
    required String productoId,
    required int centavos,
    required String lugarTipo,
    this.lugar = const Value.absent(),
    this.ciudad = const Value.absent(),
    this.fecha = const Value.absent(),
    this.link = const Value.absent(),
    required int creadoEn,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       productoId = Value(productoId),
       centavos = Value(centavos),
       lugarTipo = Value(lugarTipo),
       creadoEn = Value(creadoEn);
  static Insertable<PreciosReferenciaData> custom({
    Expression<String>? id,
    Expression<String>? productoId,
    Expression<int>? centavos,
    Expression<String>? lugarTipo,
    Expression<String>? lugar,
    Expression<String>? ciudad,
    Expression<int>? fecha,
    Expression<String>? link,
    Expression<int>? creadoEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (productoId != null) 'producto_id': productoId,
      if (centavos != null) 'centavos': centavos,
      if (lugarTipo != null) 'lugar_tipo': lugarTipo,
      if (lugar != null) 'lugar': lugar,
      if (ciudad != null) 'ciudad': ciudad,
      if (fecha != null) 'fecha': fecha,
      if (link != null) 'link': link,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PreciosReferenciaCompanion copyWith({
    Value<String>? id,
    Value<String>? productoId,
    Value<int>? centavos,
    Value<String>? lugarTipo,
    Value<String?>? lugar,
    Value<String?>? ciudad,
    Value<int?>? fecha,
    Value<String?>? link,
    Value<int>? creadoEn,
    Value<int>? rowid,
  }) {
    return PreciosReferenciaCompanion(
      id: id ?? this.id,
      productoId: productoId ?? this.productoId,
      centavos: centavos ?? this.centavos,
      lugarTipo: lugarTipo ?? this.lugarTipo,
      lugar: lugar ?? this.lugar,
      ciudad: ciudad ?? this.ciudad,
      fecha: fecha ?? this.fecha,
      link: link ?? this.link,
      creadoEn: creadoEn ?? this.creadoEn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (productoId.present) {
      map['producto_id'] = Variable<String>(productoId.value);
    }
    if (centavos.present) {
      map['centavos'] = Variable<int>(centavos.value);
    }
    if (lugarTipo.present) {
      map['lugar_tipo'] = Variable<String>(lugarTipo.value);
    }
    if (lugar.present) {
      map['lugar'] = Variable<String>(lugar.value);
    }
    if (ciudad.present) {
      map['ciudad'] = Variable<String>(ciudad.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<int>(fecha.value);
    }
    if (link.present) {
      map['link'] = Variable<String>(link.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<int>(creadoEn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PreciosReferenciaCompanion(')
          ..write('id: $id, ')
          ..write('productoId: $productoId, ')
          ..write('centavos: $centavos, ')
          ..write('lugarTipo: $lugarTipo, ')
          ..write('lugar: $lugar, ')
          ..write('ciudad: $ciudad, ')
          ..write('fecha: $fecha, ')
          ..write('link: $link, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class PlataCajon extends Table with TableInfo<PlataCajon, PlataCajonData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  PlataCajon(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) = 36 AND id NOT GLOB \'*[^0-9a-f-]*\' AND substr(id, 9, 1) = \'-\' AND substr(id, 14, 1) = \'-\' AND substr(id, 19, 1) = \'-\' AND substr(id, 24, 1) = \'-\')',
  );
  static const VerificationMeta _queMeta = const VerificationMeta('que');
  late final GeneratedColumn<String> que = GeneratedColumn<String>(
    'que',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (que IN (\'puso\', \'saco\', \'presto\', \'devolvio\', \'anulacion\'))',
  );
  static const VerificationMeta _centavosMeta = const VerificationMeta(
    'centavos',
  );
  late final GeneratedColumn<int> centavos = GeneratedColumn<int>(
    'centavos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (centavos > 0)',
  );
  static const VerificationMeta _cuentaIdMeta = const VerificationMeta(
    'cuentaId',
  );
  late final GeneratedColumn<String> cuentaId = GeneratedColumn<String>(
    'cuenta_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'REFERENCES cuentas(id)',
  );
  static const VerificationMeta _anulaIdMeta = const VerificationMeta(
    'anulaId',
  );
  late final GeneratedColumn<String> anulaId = GeneratedColumn<String>(
    'anula_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'REFERENCES plata_cajon(id)',
  );
  static const VerificationMeta _motivoMeta = const VerificationMeta('motivo');
  late final GeneratedColumn<String> motivo = GeneratedColumn<String>(
    'motivo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _notaMeta = const VerificationMeta('nota');
  late final GeneratedColumn<String> nota = GeneratedColumn<String>(
    'nota',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  late final GeneratedColumn<int> fecha = GeneratedColumn<int>(
    'fecha',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _usuarioMeta = const VerificationMeta(
    'usuario',
  );
  late final GeneratedColumn<String> usuario = GeneratedColumn<String>(
    'usuario',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (usuario IN (\'abuela\'))',
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  late final GeneratedColumn<int> creadoEn = GeneratedColumn<int>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    que,
    centavos,
    cuentaId,
    anulaId,
    motivo,
    nota,
    fecha,
    usuario,
    creadoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plata_cajon';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlataCajonData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('que')) {
      context.handle(
        _queMeta,
        que.isAcceptableOrUnknown(data['que']!, _queMeta),
      );
    } else if (isInserting) {
      context.missing(_queMeta);
    }
    if (data.containsKey('centavos')) {
      context.handle(
        _centavosMeta,
        centavos.isAcceptableOrUnknown(data['centavos']!, _centavosMeta),
      );
    } else if (isInserting) {
      context.missing(_centavosMeta);
    }
    if (data.containsKey('cuenta_id')) {
      context.handle(
        _cuentaIdMeta,
        cuentaId.isAcceptableOrUnknown(data['cuenta_id']!, _cuentaIdMeta),
      );
    }
    if (data.containsKey('anula_id')) {
      context.handle(
        _anulaIdMeta,
        anulaId.isAcceptableOrUnknown(data['anula_id']!, _anulaIdMeta),
      );
    }
    if (data.containsKey('motivo')) {
      context.handle(
        _motivoMeta,
        motivo.isAcceptableOrUnknown(data['motivo']!, _motivoMeta),
      );
    }
    if (data.containsKey('nota')) {
      context.handle(
        _notaMeta,
        nota.isAcceptableOrUnknown(data['nota']!, _notaMeta),
      );
    }
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    } else if (isInserting) {
      context.missing(_fechaMeta);
    }
    if (data.containsKey('usuario')) {
      context.handle(
        _usuarioMeta,
        usuario.isAcceptableOrUnknown(data['usuario']!, _usuarioMeta),
      );
    } else if (isInserting) {
      context.missing(_usuarioMeta);
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlataCajonData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlataCajonData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      que: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}que'],
      )!,
      centavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}centavos'],
      )!,
      cuentaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cuenta_id'],
      ),
      anulaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}anula_id'],
      ),
      motivo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}motivo'],
      ),
      nota: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nota'],
      ),
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fecha'],
      )!,
      usuario: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usuario'],
      )!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}creado_en'],
      )!,
    );
  }

  @override
  PlataCajon createAlias(String alias) {
    return PlataCajon(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  List<String> get customConstraints => const [
    'CHECK ((que IN (\'presto\', \'devolvio\')) = (cuenta_id IS NOT NULL))',
    'CHECK ((que = \'anulacion\') = (anula_id IS NOT NULL))',
    'CHECK (que <> \'anulacion\' OR length(trim(coalesce(motivo, \'\'))) > 0)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class PlataCajonData extends DataClass implements Insertable<PlataCajonData> {
  final String id;
  final String que;
  final int centavos;
  final String? cuentaId;
  final String? anulaId;
  final String? motivo;
  final String? nota;
  final int fecha;
  final String usuario;
  final int creadoEn;
  const PlataCajonData({
    required this.id,
    required this.que,
    required this.centavos,
    this.cuentaId,
    this.anulaId,
    this.motivo,
    this.nota,
    required this.fecha,
    required this.usuario,
    required this.creadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['que'] = Variable<String>(que);
    map['centavos'] = Variable<int>(centavos);
    if (!nullToAbsent || cuentaId != null) {
      map['cuenta_id'] = Variable<String>(cuentaId);
    }
    if (!nullToAbsent || anulaId != null) {
      map['anula_id'] = Variable<String>(anulaId);
    }
    if (!nullToAbsent || motivo != null) {
      map['motivo'] = Variable<String>(motivo);
    }
    if (!nullToAbsent || nota != null) {
      map['nota'] = Variable<String>(nota);
    }
    map['fecha'] = Variable<int>(fecha);
    map['usuario'] = Variable<String>(usuario);
    map['creado_en'] = Variable<int>(creadoEn);
    return map;
  }

  PlataCajonCompanion toCompanion(bool nullToAbsent) {
    return PlataCajonCompanion(
      id: Value(id),
      que: Value(que),
      centavos: Value(centavos),
      cuentaId: cuentaId == null && nullToAbsent
          ? const Value.absent()
          : Value(cuentaId),
      anulaId: anulaId == null && nullToAbsent
          ? const Value.absent()
          : Value(anulaId),
      motivo: motivo == null && nullToAbsent
          ? const Value.absent()
          : Value(motivo),
      nota: nota == null && nullToAbsent ? const Value.absent() : Value(nota),
      fecha: Value(fecha),
      usuario: Value(usuario),
      creadoEn: Value(creadoEn),
    );
  }

  factory PlataCajonData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlataCajonData(
      id: serializer.fromJson<String>(json['id']),
      que: serializer.fromJson<String>(json['que']),
      centavos: serializer.fromJson<int>(json['centavos']),
      cuentaId: serializer.fromJson<String?>(json['cuenta_id']),
      anulaId: serializer.fromJson<String?>(json['anula_id']),
      motivo: serializer.fromJson<String?>(json['motivo']),
      nota: serializer.fromJson<String?>(json['nota']),
      fecha: serializer.fromJson<int>(json['fecha']),
      usuario: serializer.fromJson<String>(json['usuario']),
      creadoEn: serializer.fromJson<int>(json['creado_en']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'que': serializer.toJson<String>(que),
      'centavos': serializer.toJson<int>(centavos),
      'cuenta_id': serializer.toJson<String?>(cuentaId),
      'anula_id': serializer.toJson<String?>(anulaId),
      'motivo': serializer.toJson<String?>(motivo),
      'nota': serializer.toJson<String?>(nota),
      'fecha': serializer.toJson<int>(fecha),
      'usuario': serializer.toJson<String>(usuario),
      'creado_en': serializer.toJson<int>(creadoEn),
    };
  }

  PlataCajonData copyWith({
    String? id,
    String? que,
    int? centavos,
    Value<String?> cuentaId = const Value.absent(),
    Value<String?> anulaId = const Value.absent(),
    Value<String?> motivo = const Value.absent(),
    Value<String?> nota = const Value.absent(),
    int? fecha,
    String? usuario,
    int? creadoEn,
  }) => PlataCajonData(
    id: id ?? this.id,
    que: que ?? this.que,
    centavos: centavos ?? this.centavos,
    cuentaId: cuentaId.present ? cuentaId.value : this.cuentaId,
    anulaId: anulaId.present ? anulaId.value : this.anulaId,
    motivo: motivo.present ? motivo.value : this.motivo,
    nota: nota.present ? nota.value : this.nota,
    fecha: fecha ?? this.fecha,
    usuario: usuario ?? this.usuario,
    creadoEn: creadoEn ?? this.creadoEn,
  );
  PlataCajonData copyWithCompanion(PlataCajonCompanion data) {
    return PlataCajonData(
      id: data.id.present ? data.id.value : this.id,
      que: data.que.present ? data.que.value : this.que,
      centavos: data.centavos.present ? data.centavos.value : this.centavos,
      cuentaId: data.cuentaId.present ? data.cuentaId.value : this.cuentaId,
      anulaId: data.anulaId.present ? data.anulaId.value : this.anulaId,
      motivo: data.motivo.present ? data.motivo.value : this.motivo,
      nota: data.nota.present ? data.nota.value : this.nota,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
      usuario: data.usuario.present ? data.usuario.value : this.usuario,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlataCajonData(')
          ..write('id: $id, ')
          ..write('que: $que, ')
          ..write('centavos: $centavos, ')
          ..write('cuentaId: $cuentaId, ')
          ..write('anulaId: $anulaId, ')
          ..write('motivo: $motivo, ')
          ..write('nota: $nota, ')
          ..write('fecha: $fecha, ')
          ..write('usuario: $usuario, ')
          ..write('creadoEn: $creadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    que,
    centavos,
    cuentaId,
    anulaId,
    motivo,
    nota,
    fecha,
    usuario,
    creadoEn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlataCajonData &&
          other.id == this.id &&
          other.que == this.que &&
          other.centavos == this.centavos &&
          other.cuentaId == this.cuentaId &&
          other.anulaId == this.anulaId &&
          other.motivo == this.motivo &&
          other.nota == this.nota &&
          other.fecha == this.fecha &&
          other.usuario == this.usuario &&
          other.creadoEn == this.creadoEn);
}

class PlataCajonCompanion extends UpdateCompanion<PlataCajonData> {
  final Value<String> id;
  final Value<String> que;
  final Value<int> centavos;
  final Value<String?> cuentaId;
  final Value<String?> anulaId;
  final Value<String?> motivo;
  final Value<String?> nota;
  final Value<int> fecha;
  final Value<String> usuario;
  final Value<int> creadoEn;
  final Value<int> rowid;
  const PlataCajonCompanion({
    this.id = const Value.absent(),
    this.que = const Value.absent(),
    this.centavos = const Value.absent(),
    this.cuentaId = const Value.absent(),
    this.anulaId = const Value.absent(),
    this.motivo = const Value.absent(),
    this.nota = const Value.absent(),
    this.fecha = const Value.absent(),
    this.usuario = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlataCajonCompanion.insert({
    required String id,
    required String que,
    required int centavos,
    this.cuentaId = const Value.absent(),
    this.anulaId = const Value.absent(),
    this.motivo = const Value.absent(),
    this.nota = const Value.absent(),
    required int fecha,
    required String usuario,
    required int creadoEn,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       que = Value(que),
       centavos = Value(centavos),
       fecha = Value(fecha),
       usuario = Value(usuario),
       creadoEn = Value(creadoEn);
  static Insertable<PlataCajonData> custom({
    Expression<String>? id,
    Expression<String>? que,
    Expression<int>? centavos,
    Expression<String>? cuentaId,
    Expression<String>? anulaId,
    Expression<String>? motivo,
    Expression<String>? nota,
    Expression<int>? fecha,
    Expression<String>? usuario,
    Expression<int>? creadoEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (que != null) 'que': que,
      if (centavos != null) 'centavos': centavos,
      if (cuentaId != null) 'cuenta_id': cuentaId,
      if (anulaId != null) 'anula_id': anulaId,
      if (motivo != null) 'motivo': motivo,
      if (nota != null) 'nota': nota,
      if (fecha != null) 'fecha': fecha,
      if (usuario != null) 'usuario': usuario,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlataCajonCompanion copyWith({
    Value<String>? id,
    Value<String>? que,
    Value<int>? centavos,
    Value<String?>? cuentaId,
    Value<String?>? anulaId,
    Value<String?>? motivo,
    Value<String?>? nota,
    Value<int>? fecha,
    Value<String>? usuario,
    Value<int>? creadoEn,
    Value<int>? rowid,
  }) {
    return PlataCajonCompanion(
      id: id ?? this.id,
      que: que ?? this.que,
      centavos: centavos ?? this.centavos,
      cuentaId: cuentaId ?? this.cuentaId,
      anulaId: anulaId ?? this.anulaId,
      motivo: motivo ?? this.motivo,
      nota: nota ?? this.nota,
      fecha: fecha ?? this.fecha,
      usuario: usuario ?? this.usuario,
      creadoEn: creadoEn ?? this.creadoEn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (que.present) {
      map['que'] = Variable<String>(que.value);
    }
    if (centavos.present) {
      map['centavos'] = Variable<int>(centavos.value);
    }
    if (cuentaId.present) {
      map['cuenta_id'] = Variable<String>(cuentaId.value);
    }
    if (anulaId.present) {
      map['anula_id'] = Variable<String>(anulaId.value);
    }
    if (motivo.present) {
      map['motivo'] = Variable<String>(motivo.value);
    }
    if (nota.present) {
      map['nota'] = Variable<String>(nota.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<int>(fecha.value);
    }
    if (usuario.present) {
      map['usuario'] = Variable<String>(usuario.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<int>(creadoEn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlataCajonCompanion(')
          ..write('id: $id, ')
          ..write('que: $que, ')
          ..write('centavos: $centavos, ')
          ..write('cuentaId: $cuentaId, ')
          ..write('anulaId: $anulaId, ')
          ..write('motivo: $motivo, ')
          ..write('nota: $nota, ')
          ..write('fecha: $fecha, ')
          ..write('usuario: $usuario, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class PlataCajonVigenteData extends DataClass {
  final String id;
  final String que;
  final int centavos;
  final String? cuentaId;
  final String? nota;
  final int fecha;
  final int creadoEn;
  const PlataCajonVigenteData({
    required this.id,
    required this.que,
    required this.centavos,
    this.cuentaId,
    this.nota,
    required this.fecha,
    required this.creadoEn,
  });
  factory PlataCajonVigenteData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlataCajonVigenteData(
      id: serializer.fromJson<String>(json['id']),
      que: serializer.fromJson<String>(json['que']),
      centavos: serializer.fromJson<int>(json['centavos']),
      cuentaId: serializer.fromJson<String?>(json['cuenta_id']),
      nota: serializer.fromJson<String?>(json['nota']),
      fecha: serializer.fromJson<int>(json['fecha']),
      creadoEn: serializer.fromJson<int>(json['creado_en']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'que': serializer.toJson<String>(que),
      'centavos': serializer.toJson<int>(centavos),
      'cuenta_id': serializer.toJson<String?>(cuentaId),
      'nota': serializer.toJson<String?>(nota),
      'fecha': serializer.toJson<int>(fecha),
      'creado_en': serializer.toJson<int>(creadoEn),
    };
  }

  PlataCajonVigenteData copyWith({
    String? id,
    String? que,
    int? centavos,
    Value<String?> cuentaId = const Value.absent(),
    Value<String?> nota = const Value.absent(),
    int? fecha,
    int? creadoEn,
  }) => PlataCajonVigenteData(
    id: id ?? this.id,
    que: que ?? this.que,
    centavos: centavos ?? this.centavos,
    cuentaId: cuentaId.present ? cuentaId.value : this.cuentaId,
    nota: nota.present ? nota.value : this.nota,
    fecha: fecha ?? this.fecha,
    creadoEn: creadoEn ?? this.creadoEn,
  );
  @override
  String toString() {
    return (StringBuffer('PlataCajonVigenteData(')
          ..write('id: $id, ')
          ..write('que: $que, ')
          ..write('centavos: $centavos, ')
          ..write('cuentaId: $cuentaId, ')
          ..write('nota: $nota, ')
          ..write('fecha: $fecha, ')
          ..write('creadoEn: $creadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, que, centavos, cuentaId, nota, fecha, creadoEn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlataCajonVigenteData &&
          other.id == this.id &&
          other.que == this.que &&
          other.centavos == this.centavos &&
          other.cuentaId == this.cuentaId &&
          other.nota == this.nota &&
          other.fecha == this.fecha &&
          other.creadoEn == this.creadoEn);
}

class PlataCajonVigente
    extends ViewInfo<PlataCajonVigente, PlataCajonVigenteData>
    implements HasResultSet {
  final String? _alias;
  @override
  final _$BaseDatos attachedDatabase;
  PlataCajonVigente(this.attachedDatabase, [this._alias]);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    que,
    centavos,
    cuentaId,
    nota,
    fecha,
    creadoEn,
  ];
  @override
  String get aliasedName => _alias ?? entityName;
  @override
  String get entityName => 'plata_cajon_vigente';
  @override
  Map<SqlDialect, String> get createViewStatements => {
    SqlDialect.sqlite: 'CREATE VIEW plata_cajon_vigente AS SELECT c.id, c.que, c.centavos, c.cuenta_id, c.nota, c.fecha, c.creado_en FROM plata_cajon AS c WHERE c.que <> \'anulacion\' AND NOT EXISTS (SELECT 1 FROM plata_cajon AS a WHERE a.anula_id = c.id)',
  };
  @override
  PlataCajonVigente get asDslTable => this;
  @override
  PlataCajonVigenteData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlataCajonVigenteData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      que: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}que'],
      )!,
      centavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}centavos'],
      )!,
      cuentaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cuenta_id'],
      ),
      nota: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nota'],
      ),
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fecha'],
      )!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}creado_en'],
      )!,
    );
  }

  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<String> que = GeneratedColumn<String>(
    'que',
    aliasedName,
    false,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<int> centavos = GeneratedColumn<int>(
    'centavos',
    aliasedName,
    false,
    type: DriftSqlType.int,
  );
  late final GeneratedColumn<String> cuentaId = GeneratedColumn<String>(
    'cuenta_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<String> nota = GeneratedColumn<String>(
    'nota',
    aliasedName,
    true,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<int> fecha = GeneratedColumn<int>(
    'fecha',
    aliasedName,
    false,
    type: DriftSqlType.int,
  );
  late final GeneratedColumn<int> creadoEn = GeneratedColumn<int>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
  );
  @override
  PlataCajonVigente createAlias(String alias) {
    return PlataCajonVigente(attachedDatabase, alias);
  }

  @override
  Query? get query => null;
  @override
  Set<String> get readTables => const {'plata_cajon', 'cuentas'};
}

class PlataCajonBilletes extends Table
    with TableInfo<PlataCajonBilletes, PlataCajonBillete> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  PlataCajonBilletes(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) = 36 AND id NOT GLOB \'*[^0-9a-f-]*\' AND substr(id, 9, 1) = \'-\' AND substr(id, 14, 1) = \'-\' AND substr(id, 19, 1) = \'-\' AND substr(id, 24, 1) = \'-\')',
  );
  static const VerificationMeta _plataIdMeta = const VerificationMeta(
    'plataId',
  );
  late final GeneratedColumn<String> plataId = GeneratedColumn<String>(
    'plata_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES plata_cajon(id)',
  );
  static const VerificationMeta _denominacionCentavosMeta =
      const VerificationMeta('denominacionCentavos');
  late final GeneratedColumn<int> denominacionCentavos = GeneratedColumn<int>(
    'denominacion_centavos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (denominacion_centavos IN (20000, 10000, 5000, 2000, 1000, 500, 200, 100, 50, 20, 10))',
  );
  static const VerificationMeta _cantidadMeta = const VerificationMeta(
    'cantidad',
  );
  late final GeneratedColumn<int> cantidad = GeneratedColumn<int>(
    'cantidad',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (cantidad > 0)',
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  late final GeneratedColumn<int> creadoEn = GeneratedColumn<int>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    plataId,
    denominacionCentavos,
    cantidad,
    creadoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plata_cajon_billetes';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlataCajonBillete> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('plata_id')) {
      context.handle(
        _plataIdMeta,
        plataId.isAcceptableOrUnknown(data['plata_id']!, _plataIdMeta),
      );
    } else if (isInserting) {
      context.missing(_plataIdMeta);
    }
    if (data.containsKey('denominacion_centavos')) {
      context.handle(
        _denominacionCentavosMeta,
        denominacionCentavos.isAcceptableOrUnknown(
          data['denominacion_centavos']!,
          _denominacionCentavosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_denominacionCentavosMeta);
    }
    if (data.containsKey('cantidad')) {
      context.handle(
        _cantidadMeta,
        cantidad.isAcceptableOrUnknown(data['cantidad']!, _cantidadMeta),
      );
    } else if (isInserting) {
      context.missing(_cantidadMeta);
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlataCajonBillete map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlataCajonBillete(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      plataId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plata_id'],
      )!,
      denominacionCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}denominacion_centavos'],
      )!,
      cantidad: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cantidad'],
      )!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}creado_en'],
      )!,
    );
  }

  @override
  PlataCajonBilletes createAlias(String alias) {
    return PlataCajonBilletes(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class PlataCajonBillete extends DataClass
    implements Insertable<PlataCajonBillete> {
  final String id;
  final String plataId;
  final int denominacionCentavos;
  final int cantidad;
  final int creadoEn;
  const PlataCajonBillete({
    required this.id,
    required this.plataId,
    required this.denominacionCentavos,
    required this.cantidad,
    required this.creadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['plata_id'] = Variable<String>(plataId);
    map['denominacion_centavos'] = Variable<int>(denominacionCentavos);
    map['cantidad'] = Variable<int>(cantidad);
    map['creado_en'] = Variable<int>(creadoEn);
    return map;
  }

  PlataCajonBilletesCompanion toCompanion(bool nullToAbsent) {
    return PlataCajonBilletesCompanion(
      id: Value(id),
      plataId: Value(plataId),
      denominacionCentavos: Value(denominacionCentavos),
      cantidad: Value(cantidad),
      creadoEn: Value(creadoEn),
    );
  }

  factory PlataCajonBillete.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlataCajonBillete(
      id: serializer.fromJson<String>(json['id']),
      plataId: serializer.fromJson<String>(json['plata_id']),
      denominacionCentavos: serializer.fromJson<int>(
        json['denominacion_centavos'],
      ),
      cantidad: serializer.fromJson<int>(json['cantidad']),
      creadoEn: serializer.fromJson<int>(json['creado_en']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'plata_id': serializer.toJson<String>(plataId),
      'denominacion_centavos': serializer.toJson<int>(denominacionCentavos),
      'cantidad': serializer.toJson<int>(cantidad),
      'creado_en': serializer.toJson<int>(creadoEn),
    };
  }

  PlataCajonBillete copyWith({
    String? id,
    String? plataId,
    int? denominacionCentavos,
    int? cantidad,
    int? creadoEn,
  }) => PlataCajonBillete(
    id: id ?? this.id,
    plataId: plataId ?? this.plataId,
    denominacionCentavos: denominacionCentavos ?? this.denominacionCentavos,
    cantidad: cantidad ?? this.cantidad,
    creadoEn: creadoEn ?? this.creadoEn,
  );
  PlataCajonBillete copyWithCompanion(PlataCajonBilletesCompanion data) {
    return PlataCajonBillete(
      id: data.id.present ? data.id.value : this.id,
      plataId: data.plataId.present ? data.plataId.value : this.plataId,
      denominacionCentavos: data.denominacionCentavos.present
          ? data.denominacionCentavos.value
          : this.denominacionCentavos,
      cantidad: data.cantidad.present ? data.cantidad.value : this.cantidad,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlataCajonBillete(')
          ..write('id: $id, ')
          ..write('plataId: $plataId, ')
          ..write('denominacionCentavos: $denominacionCentavos, ')
          ..write('cantidad: $cantidad, ')
          ..write('creadoEn: $creadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, plataId, denominacionCentavos, cantidad, creadoEn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlataCajonBillete &&
          other.id == this.id &&
          other.plataId == this.plataId &&
          other.denominacionCentavos == this.denominacionCentavos &&
          other.cantidad == this.cantidad &&
          other.creadoEn == this.creadoEn);
}

class PlataCajonBilletesCompanion extends UpdateCompanion<PlataCajonBillete> {
  final Value<String> id;
  final Value<String> plataId;
  final Value<int> denominacionCentavos;
  final Value<int> cantidad;
  final Value<int> creadoEn;
  final Value<int> rowid;
  const PlataCajonBilletesCompanion({
    this.id = const Value.absent(),
    this.plataId = const Value.absent(),
    this.denominacionCentavos = const Value.absent(),
    this.cantidad = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlataCajonBilletesCompanion.insert({
    required String id,
    required String plataId,
    required int denominacionCentavos,
    required int cantidad,
    required int creadoEn,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       plataId = Value(plataId),
       denominacionCentavos = Value(denominacionCentavos),
       cantidad = Value(cantidad),
       creadoEn = Value(creadoEn);
  static Insertable<PlataCajonBillete> custom({
    Expression<String>? id,
    Expression<String>? plataId,
    Expression<int>? denominacionCentavos,
    Expression<int>? cantidad,
    Expression<int>? creadoEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (plataId != null) 'plata_id': plataId,
      if (denominacionCentavos != null)
        'denominacion_centavos': denominacionCentavos,
      if (cantidad != null) 'cantidad': cantidad,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlataCajonBilletesCompanion copyWith({
    Value<String>? id,
    Value<String>? plataId,
    Value<int>? denominacionCentavos,
    Value<int>? cantidad,
    Value<int>? creadoEn,
    Value<int>? rowid,
  }) {
    return PlataCajonBilletesCompanion(
      id: id ?? this.id,
      plataId: plataId ?? this.plataId,
      denominacionCentavos: denominacionCentavos ?? this.denominacionCentavos,
      cantidad: cantidad ?? this.cantidad,
      creadoEn: creadoEn ?? this.creadoEn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (plataId.present) {
      map['plata_id'] = Variable<String>(plataId.value);
    }
    if (denominacionCentavos.present) {
      map['denominacion_centavos'] = Variable<int>(denominacionCentavos.value);
    }
    if (cantidad.present) {
      map['cantidad'] = Variable<int>(cantidad.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<int>(creadoEn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlataCajonBilletesCompanion(')
          ..write('id: $id, ')
          ..write('plataId: $plataId, ')
          ..write('denominacionCentavos: $denominacionCentavos, ')
          ..write('cantidad: $cantidad, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Pausas extends Table with TableInfo<Pausas, Pausa> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Pausas(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) = 36 AND id NOT GLOB \'*[^0-9a-f-]*\' AND substr(id, 9, 1) = \'-\' AND substr(id, 14, 1) = \'-\' AND substr(id, 19, 1) = \'-\' AND substr(id, 24, 1) = \'-\')',
  );
  static const VerificationMeta _queMeta = const VerificationMeta('que');
  late final GeneratedColumn<String> que = GeneratedColumn<String>(
    'que',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (que IN (\'salio\', \'volvio\'))',
  );
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  late final GeneratedColumn<int> fecha = GeneratedColumn<int>(
    'fecha',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  late final GeneratedColumn<int> creadoEn = GeneratedColumn<int>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [id, que, fecha, creadoEn];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pausas';
  @override
  VerificationContext validateIntegrity(
    Insertable<Pausa> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('que')) {
      context.handle(
        _queMeta,
        que.isAcceptableOrUnknown(data['que']!, _queMeta),
      );
    } else if (isInserting) {
      context.missing(_queMeta);
    }
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    } else if (isInserting) {
      context.missing(_fechaMeta);
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Pausa map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Pausa(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      que: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}que'],
      )!,
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fecha'],
      )!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}creado_en'],
      )!,
    );
  }

  @override
  Pausas createAlias(String alias) {
    return Pausas(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class Pausa extends DataClass implements Insertable<Pausa> {
  final String id;
  final String que;
  final int fecha;
  final int creadoEn;
  const Pausa({
    required this.id,
    required this.que,
    required this.fecha,
    required this.creadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['que'] = Variable<String>(que);
    map['fecha'] = Variable<int>(fecha);
    map['creado_en'] = Variable<int>(creadoEn);
    return map;
  }

  PausasCompanion toCompanion(bool nullToAbsent) {
    return PausasCompanion(
      id: Value(id),
      que: Value(que),
      fecha: Value(fecha),
      creadoEn: Value(creadoEn),
    );
  }

  factory Pausa.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Pausa(
      id: serializer.fromJson<String>(json['id']),
      que: serializer.fromJson<String>(json['que']),
      fecha: serializer.fromJson<int>(json['fecha']),
      creadoEn: serializer.fromJson<int>(json['creado_en']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'que': serializer.toJson<String>(que),
      'fecha': serializer.toJson<int>(fecha),
      'creado_en': serializer.toJson<int>(creadoEn),
    };
  }

  Pausa copyWith({String? id, String? que, int? fecha, int? creadoEn}) => Pausa(
    id: id ?? this.id,
    que: que ?? this.que,
    fecha: fecha ?? this.fecha,
    creadoEn: creadoEn ?? this.creadoEn,
  );
  Pausa copyWithCompanion(PausasCompanion data) {
    return Pausa(
      id: data.id.present ? data.id.value : this.id,
      que: data.que.present ? data.que.value : this.que,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Pausa(')
          ..write('id: $id, ')
          ..write('que: $que, ')
          ..write('fecha: $fecha, ')
          ..write('creadoEn: $creadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, que, fecha, creadoEn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Pausa &&
          other.id == this.id &&
          other.que == this.que &&
          other.fecha == this.fecha &&
          other.creadoEn == this.creadoEn);
}

class PausasCompanion extends UpdateCompanion<Pausa> {
  final Value<String> id;
  final Value<String> que;
  final Value<int> fecha;
  final Value<int> creadoEn;
  final Value<int> rowid;
  const PausasCompanion({
    this.id = const Value.absent(),
    this.que = const Value.absent(),
    this.fecha = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PausasCompanion.insert({
    required String id,
    required String que,
    required int fecha,
    required int creadoEn,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       que = Value(que),
       fecha = Value(fecha),
       creadoEn = Value(creadoEn);
  static Insertable<Pausa> custom({
    Expression<String>? id,
    Expression<String>? que,
    Expression<int>? fecha,
    Expression<int>? creadoEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (que != null) 'que': que,
      if (fecha != null) 'fecha': fecha,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PausasCompanion copyWith({
    Value<String>? id,
    Value<String>? que,
    Value<int>? fecha,
    Value<int>? creadoEn,
    Value<int>? rowid,
  }) {
    return PausasCompanion(
      id: id ?? this.id,
      que: que ?? this.que,
      fecha: fecha ?? this.fecha,
      creadoEn: creadoEn ?? this.creadoEn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (que.present) {
      map['que'] = Variable<String>(que.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<int>(fecha.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<int>(creadoEn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PausasCompanion(')
          ..write('id: $id, ')
          ..write('que: $que, ')
          ..write('fecha: $fecha, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Pedidos extends Table with TableInfo<Pedidos, Pedido> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Pedidos(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) = 36 AND id NOT GLOB \'*[^0-9a-f-]*\' AND substr(id, 9, 1) = \'-\' AND substr(id, 14, 1) = \'-\' AND substr(id, 19, 1) = \'-\' AND substr(id, 24, 1) = \'-\')',
  );
  static const VerificationMeta _proveedorMeta = const VerificationMeta(
    'proveedor',
  );
  late final GeneratedColumn<String> proveedor = GeneratedColumn<String>(
    'proveedor',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  late final GeneratedColumn<int> fecha = GeneratedColumn<int>(
    'fecha',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _paraCuandoMeta = const VerificationMeta(
    'paraCuando',
  );
  late final GeneratedColumn<int> paraCuando = GeneratedColumn<int>(
    'para_cuando',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _notaMeta = const VerificationMeta('nota');
  late final GeneratedColumn<String> nota = GeneratedColumn<String>(
    'nota',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  late final GeneratedColumn<int> creadoEn = GeneratedColumn<int>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    proveedor,
    fecha,
    paraCuando,
    nota,
    creadoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pedidos';
  @override
  VerificationContext validateIntegrity(
    Insertable<Pedido> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('proveedor')) {
      context.handle(
        _proveedorMeta,
        proveedor.isAcceptableOrUnknown(data['proveedor']!, _proveedorMeta),
      );
    }
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    } else if (isInserting) {
      context.missing(_fechaMeta);
    }
    if (data.containsKey('para_cuando')) {
      context.handle(
        _paraCuandoMeta,
        paraCuando.isAcceptableOrUnknown(data['para_cuando']!, _paraCuandoMeta),
      );
    }
    if (data.containsKey('nota')) {
      context.handle(
        _notaMeta,
        nota.isAcceptableOrUnknown(data['nota']!, _notaMeta),
      );
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Pedido map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Pedido(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      proveedor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}proveedor'],
      ),
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fecha'],
      )!,
      paraCuando: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}para_cuando'],
      ),
      nota: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nota'],
      ),
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}creado_en'],
      )!,
    );
  }

  @override
  Pedidos createAlias(String alias) {
    return Pedidos(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class Pedido extends DataClass implements Insertable<Pedido> {
  final String id;
  final String? proveedor;
  final int fecha;
  final int? paraCuando;

  /// NULL = no se sabe
  final String? nota;
  final int creadoEn;
  const Pedido({
    required this.id,
    this.proveedor,
    required this.fecha,
    this.paraCuando,
    this.nota,
    required this.creadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || proveedor != null) {
      map['proveedor'] = Variable<String>(proveedor);
    }
    map['fecha'] = Variable<int>(fecha);
    if (!nullToAbsent || paraCuando != null) {
      map['para_cuando'] = Variable<int>(paraCuando);
    }
    if (!nullToAbsent || nota != null) {
      map['nota'] = Variable<String>(nota);
    }
    map['creado_en'] = Variable<int>(creadoEn);
    return map;
  }

  PedidosCompanion toCompanion(bool nullToAbsent) {
    return PedidosCompanion(
      id: Value(id),
      proveedor: proveedor == null && nullToAbsent
          ? const Value.absent()
          : Value(proveedor),
      fecha: Value(fecha),
      paraCuando: paraCuando == null && nullToAbsent
          ? const Value.absent()
          : Value(paraCuando),
      nota: nota == null && nullToAbsent ? const Value.absent() : Value(nota),
      creadoEn: Value(creadoEn),
    );
  }

  factory Pedido.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Pedido(
      id: serializer.fromJson<String>(json['id']),
      proveedor: serializer.fromJson<String?>(json['proveedor']),
      fecha: serializer.fromJson<int>(json['fecha']),
      paraCuando: serializer.fromJson<int?>(json['para_cuando']),
      nota: serializer.fromJson<String?>(json['nota']),
      creadoEn: serializer.fromJson<int>(json['creado_en']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'proveedor': serializer.toJson<String?>(proveedor),
      'fecha': serializer.toJson<int>(fecha),
      'para_cuando': serializer.toJson<int?>(paraCuando),
      'nota': serializer.toJson<String?>(nota),
      'creado_en': serializer.toJson<int>(creadoEn),
    };
  }

  Pedido copyWith({
    String? id,
    Value<String?> proveedor = const Value.absent(),
    int? fecha,
    Value<int?> paraCuando = const Value.absent(),
    Value<String?> nota = const Value.absent(),
    int? creadoEn,
  }) => Pedido(
    id: id ?? this.id,
    proveedor: proveedor.present ? proveedor.value : this.proveedor,
    fecha: fecha ?? this.fecha,
    paraCuando: paraCuando.present ? paraCuando.value : this.paraCuando,
    nota: nota.present ? nota.value : this.nota,
    creadoEn: creadoEn ?? this.creadoEn,
  );
  Pedido copyWithCompanion(PedidosCompanion data) {
    return Pedido(
      id: data.id.present ? data.id.value : this.id,
      proveedor: data.proveedor.present ? data.proveedor.value : this.proveedor,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
      paraCuando: data.paraCuando.present
          ? data.paraCuando.value
          : this.paraCuando,
      nota: data.nota.present ? data.nota.value : this.nota,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Pedido(')
          ..write('id: $id, ')
          ..write('proveedor: $proveedor, ')
          ..write('fecha: $fecha, ')
          ..write('paraCuando: $paraCuando, ')
          ..write('nota: $nota, ')
          ..write('creadoEn: $creadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, proveedor, fecha, paraCuando, nota, creadoEn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Pedido &&
          other.id == this.id &&
          other.proveedor == this.proveedor &&
          other.fecha == this.fecha &&
          other.paraCuando == this.paraCuando &&
          other.nota == this.nota &&
          other.creadoEn == this.creadoEn);
}

class PedidosCompanion extends UpdateCompanion<Pedido> {
  final Value<String> id;
  final Value<String?> proveedor;
  final Value<int> fecha;
  final Value<int?> paraCuando;
  final Value<String?> nota;
  final Value<int> creadoEn;
  final Value<int> rowid;
  const PedidosCompanion({
    this.id = const Value.absent(),
    this.proveedor = const Value.absent(),
    this.fecha = const Value.absent(),
    this.paraCuando = const Value.absent(),
    this.nota = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PedidosCompanion.insert({
    required String id,
    this.proveedor = const Value.absent(),
    required int fecha,
    this.paraCuando = const Value.absent(),
    this.nota = const Value.absent(),
    required int creadoEn,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       fecha = Value(fecha),
       creadoEn = Value(creadoEn);
  static Insertable<Pedido> custom({
    Expression<String>? id,
    Expression<String>? proveedor,
    Expression<int>? fecha,
    Expression<int>? paraCuando,
    Expression<String>? nota,
    Expression<int>? creadoEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (proveedor != null) 'proveedor': proveedor,
      if (fecha != null) 'fecha': fecha,
      if (paraCuando != null) 'para_cuando': paraCuando,
      if (nota != null) 'nota': nota,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PedidosCompanion copyWith({
    Value<String>? id,
    Value<String?>? proveedor,
    Value<int>? fecha,
    Value<int?>? paraCuando,
    Value<String?>? nota,
    Value<int>? creadoEn,
    Value<int>? rowid,
  }) {
    return PedidosCompanion(
      id: id ?? this.id,
      proveedor: proveedor ?? this.proveedor,
      fecha: fecha ?? this.fecha,
      paraCuando: paraCuando ?? this.paraCuando,
      nota: nota ?? this.nota,
      creadoEn: creadoEn ?? this.creadoEn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (proveedor.present) {
      map['proveedor'] = Variable<String>(proveedor.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<int>(fecha.value);
    }
    if (paraCuando.present) {
      map['para_cuando'] = Variable<int>(paraCuando.value);
    }
    if (nota.present) {
      map['nota'] = Variable<String>(nota.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<int>(creadoEn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PedidosCompanion(')
          ..write('id: $id, ')
          ..write('proveedor: $proveedor, ')
          ..write('fecha: $fecha, ')
          ..write('paraCuando: $paraCuando, ')
          ..write('nota: $nota, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class PedidoLineas extends Table with TableInfo<PedidoLineas, PedidoLinea> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  PedidoLineas(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) = 36 AND id NOT GLOB \'*[^0-9a-f-]*\' AND substr(id, 9, 1) = \'-\' AND substr(id, 14, 1) = \'-\' AND substr(id, 19, 1) = \'-\' AND substr(id, 24, 1) = \'-\')',
  );
  static const VerificationMeta _pedidoIdMeta = const VerificationMeta(
    'pedidoId',
  );
  late final GeneratedColumn<String> pedidoId = GeneratedColumn<String>(
    'pedido_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES pedidos(id)',
  );
  static const VerificationMeta _productoIdMeta = const VerificationMeta(
    'productoId',
  );
  late final GeneratedColumn<String> productoId = GeneratedColumn<String>(
    'producto_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES productos(id)',
  );
  static const VerificationMeta _cantidadMeta = const VerificationMeta(
    'cantidad',
  );
  late final GeneratedColumn<int> cantidad = GeneratedColumn<int>(
    'cantidad',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (cantidad > 0)',
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  late final GeneratedColumn<int> creadoEn = GeneratedColumn<int>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    pedidoId,
    productoId,
    cantidad,
    creadoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pedido_lineas';
  @override
  VerificationContext validateIntegrity(
    Insertable<PedidoLinea> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('pedido_id')) {
      context.handle(
        _pedidoIdMeta,
        pedidoId.isAcceptableOrUnknown(data['pedido_id']!, _pedidoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_pedidoIdMeta);
    }
    if (data.containsKey('producto_id')) {
      context.handle(
        _productoIdMeta,
        productoId.isAcceptableOrUnknown(data['producto_id']!, _productoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productoIdMeta);
    }
    if (data.containsKey('cantidad')) {
      context.handle(
        _cantidadMeta,
        cantidad.isAcceptableOrUnknown(data['cantidad']!, _cantidadMeta),
      );
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PedidoLinea map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PedidoLinea(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      pedidoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pedido_id'],
      )!,
      productoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}producto_id'],
      )!,
      cantidad: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cantidad'],
      ),
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}creado_en'],
      )!,
    );
  }

  @override
  PedidoLineas createAlias(String alias) {
    return PedidoLineas(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class PedidoLinea extends DataClass implements Insertable<PedidoLinea> {
  final String id;
  final String pedidoId;
  final String productoId;
  final int? cantidad;

  /// NULL = lo pidió, no dijo cuántos
  final int creadoEn;
  const PedidoLinea({
    required this.id,
    required this.pedidoId,
    required this.productoId,
    this.cantidad,
    required this.creadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['pedido_id'] = Variable<String>(pedidoId);
    map['producto_id'] = Variable<String>(productoId);
    if (!nullToAbsent || cantidad != null) {
      map['cantidad'] = Variable<int>(cantidad);
    }
    map['creado_en'] = Variable<int>(creadoEn);
    return map;
  }

  PedidoLineasCompanion toCompanion(bool nullToAbsent) {
    return PedidoLineasCompanion(
      id: Value(id),
      pedidoId: Value(pedidoId),
      productoId: Value(productoId),
      cantidad: cantidad == null && nullToAbsent
          ? const Value.absent()
          : Value(cantidad),
      creadoEn: Value(creadoEn),
    );
  }

  factory PedidoLinea.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PedidoLinea(
      id: serializer.fromJson<String>(json['id']),
      pedidoId: serializer.fromJson<String>(json['pedido_id']),
      productoId: serializer.fromJson<String>(json['producto_id']),
      cantidad: serializer.fromJson<int?>(json['cantidad']),
      creadoEn: serializer.fromJson<int>(json['creado_en']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'pedido_id': serializer.toJson<String>(pedidoId),
      'producto_id': serializer.toJson<String>(productoId),
      'cantidad': serializer.toJson<int?>(cantidad),
      'creado_en': serializer.toJson<int>(creadoEn),
    };
  }

  PedidoLinea copyWith({
    String? id,
    String? pedidoId,
    String? productoId,
    Value<int?> cantidad = const Value.absent(),
    int? creadoEn,
  }) => PedidoLinea(
    id: id ?? this.id,
    pedidoId: pedidoId ?? this.pedidoId,
    productoId: productoId ?? this.productoId,
    cantidad: cantidad.present ? cantidad.value : this.cantidad,
    creadoEn: creadoEn ?? this.creadoEn,
  );
  PedidoLinea copyWithCompanion(PedidoLineasCompanion data) {
    return PedidoLinea(
      id: data.id.present ? data.id.value : this.id,
      pedidoId: data.pedidoId.present ? data.pedidoId.value : this.pedidoId,
      productoId: data.productoId.present
          ? data.productoId.value
          : this.productoId,
      cantidad: data.cantidad.present ? data.cantidad.value : this.cantidad,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PedidoLinea(')
          ..write('id: $id, ')
          ..write('pedidoId: $pedidoId, ')
          ..write('productoId: $productoId, ')
          ..write('cantidad: $cantidad, ')
          ..write('creadoEn: $creadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, pedidoId, productoId, cantidad, creadoEn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PedidoLinea &&
          other.id == this.id &&
          other.pedidoId == this.pedidoId &&
          other.productoId == this.productoId &&
          other.cantidad == this.cantidad &&
          other.creadoEn == this.creadoEn);
}

class PedidoLineasCompanion extends UpdateCompanion<PedidoLinea> {
  final Value<String> id;
  final Value<String> pedidoId;
  final Value<String> productoId;
  final Value<int?> cantidad;
  final Value<int> creadoEn;
  final Value<int> rowid;
  const PedidoLineasCompanion({
    this.id = const Value.absent(),
    this.pedidoId = const Value.absent(),
    this.productoId = const Value.absent(),
    this.cantidad = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PedidoLineasCompanion.insert({
    required String id,
    required String pedidoId,
    required String productoId,
    this.cantidad = const Value.absent(),
    required int creadoEn,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       pedidoId = Value(pedidoId),
       productoId = Value(productoId),
       creadoEn = Value(creadoEn);
  static Insertable<PedidoLinea> custom({
    Expression<String>? id,
    Expression<String>? pedidoId,
    Expression<String>? productoId,
    Expression<int>? cantidad,
    Expression<int>? creadoEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (pedidoId != null) 'pedido_id': pedidoId,
      if (productoId != null) 'producto_id': productoId,
      if (cantidad != null) 'cantidad': cantidad,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PedidoLineasCompanion copyWith({
    Value<String>? id,
    Value<String>? pedidoId,
    Value<String>? productoId,
    Value<int?>? cantidad,
    Value<int>? creadoEn,
    Value<int>? rowid,
  }) {
    return PedidoLineasCompanion(
      id: id ?? this.id,
      pedidoId: pedidoId ?? this.pedidoId,
      productoId: productoId ?? this.productoId,
      cantidad: cantidad ?? this.cantidad,
      creadoEn: creadoEn ?? this.creadoEn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (pedidoId.present) {
      map['pedido_id'] = Variable<String>(pedidoId.value);
    }
    if (productoId.present) {
      map['producto_id'] = Variable<String>(productoId.value);
    }
    if (cantidad.present) {
      map['cantidad'] = Variable<int>(cantidad.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<int>(creadoEn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PedidoLineasCompanion(')
          ..write('id: $id, ')
          ..write('pedidoId: $pedidoId, ')
          ..write('productoId: $productoId, ')
          ..write('cantidad: $cantidad, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class PedidoCancelaciones extends Table
    with TableInfo<PedidoCancelaciones, PedidoCancelacione> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  PedidoCancelaciones(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) = 36 AND id NOT GLOB \'*[^0-9a-f-]*\' AND substr(id, 9, 1) = \'-\' AND substr(id, 14, 1) = \'-\' AND substr(id, 19, 1) = \'-\' AND substr(id, 24, 1) = \'-\')',
  );
  static const VerificationMeta _pedidoIdMeta = const VerificationMeta(
    'pedidoId',
  );
  late final GeneratedColumn<String> pedidoId = GeneratedColumn<String>(
    'pedido_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL UNIQUE REFERENCES pedidos(id)',
  );
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  late final GeneratedColumn<int> fecha = GeneratedColumn<int>(
    'fecha',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  late final GeneratedColumn<int> creadoEn = GeneratedColumn<int>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [id, pedidoId, fecha, creadoEn];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pedido_cancelaciones';
  @override
  VerificationContext validateIntegrity(
    Insertable<PedidoCancelacione> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('pedido_id')) {
      context.handle(
        _pedidoIdMeta,
        pedidoId.isAcceptableOrUnknown(data['pedido_id']!, _pedidoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_pedidoIdMeta);
    }
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    } else if (isInserting) {
      context.missing(_fechaMeta);
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PedidoCancelacione map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PedidoCancelacione(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      pedidoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pedido_id'],
      )!,
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fecha'],
      )!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}creado_en'],
      )!,
    );
  }

  @override
  PedidoCancelaciones createAlias(String alias) {
    return PedidoCancelaciones(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class PedidoCancelacione extends DataClass
    implements Insertable<PedidoCancelacione> {
  final String id;
  final String pedidoId;
  final int fecha;
  final int creadoEn;
  const PedidoCancelacione({
    required this.id,
    required this.pedidoId,
    required this.fecha,
    required this.creadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['pedido_id'] = Variable<String>(pedidoId);
    map['fecha'] = Variable<int>(fecha);
    map['creado_en'] = Variable<int>(creadoEn);
    return map;
  }

  PedidoCancelacionesCompanion toCompanion(bool nullToAbsent) {
    return PedidoCancelacionesCompanion(
      id: Value(id),
      pedidoId: Value(pedidoId),
      fecha: Value(fecha),
      creadoEn: Value(creadoEn),
    );
  }

  factory PedidoCancelacione.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PedidoCancelacione(
      id: serializer.fromJson<String>(json['id']),
      pedidoId: serializer.fromJson<String>(json['pedido_id']),
      fecha: serializer.fromJson<int>(json['fecha']),
      creadoEn: serializer.fromJson<int>(json['creado_en']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'pedido_id': serializer.toJson<String>(pedidoId),
      'fecha': serializer.toJson<int>(fecha),
      'creado_en': serializer.toJson<int>(creadoEn),
    };
  }

  PedidoCancelacione copyWith({
    String? id,
    String? pedidoId,
    int? fecha,
    int? creadoEn,
  }) => PedidoCancelacione(
    id: id ?? this.id,
    pedidoId: pedidoId ?? this.pedidoId,
    fecha: fecha ?? this.fecha,
    creadoEn: creadoEn ?? this.creadoEn,
  );
  PedidoCancelacione copyWithCompanion(PedidoCancelacionesCompanion data) {
    return PedidoCancelacione(
      id: data.id.present ? data.id.value : this.id,
      pedidoId: data.pedidoId.present ? data.pedidoId.value : this.pedidoId,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PedidoCancelacione(')
          ..write('id: $id, ')
          ..write('pedidoId: $pedidoId, ')
          ..write('fecha: $fecha, ')
          ..write('creadoEn: $creadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, pedidoId, fecha, creadoEn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PedidoCancelacione &&
          other.id == this.id &&
          other.pedidoId == this.pedidoId &&
          other.fecha == this.fecha &&
          other.creadoEn == this.creadoEn);
}

class PedidoCancelacionesCompanion extends UpdateCompanion<PedidoCancelacione> {
  final Value<String> id;
  final Value<String> pedidoId;
  final Value<int> fecha;
  final Value<int> creadoEn;
  final Value<int> rowid;
  const PedidoCancelacionesCompanion({
    this.id = const Value.absent(),
    this.pedidoId = const Value.absent(),
    this.fecha = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PedidoCancelacionesCompanion.insert({
    required String id,
    required String pedidoId,
    required int fecha,
    required int creadoEn,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       pedidoId = Value(pedidoId),
       fecha = Value(fecha),
       creadoEn = Value(creadoEn);
  static Insertable<PedidoCancelacione> custom({
    Expression<String>? id,
    Expression<String>? pedidoId,
    Expression<int>? fecha,
    Expression<int>? creadoEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (pedidoId != null) 'pedido_id': pedidoId,
      if (fecha != null) 'fecha': fecha,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PedidoCancelacionesCompanion copyWith({
    Value<String>? id,
    Value<String>? pedidoId,
    Value<int>? fecha,
    Value<int>? creadoEn,
    Value<int>? rowid,
  }) {
    return PedidoCancelacionesCompanion(
      id: id ?? this.id,
      pedidoId: pedidoId ?? this.pedidoId,
      fecha: fecha ?? this.fecha,
      creadoEn: creadoEn ?? this.creadoEn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (pedidoId.present) {
      map['pedido_id'] = Variable<String>(pedidoId.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<int>(fecha.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<int>(creadoEn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PedidoCancelacionesCompanion(')
          ..write('id: $id, ')
          ..write('pedidoId: $pedidoId, ')
          ..write('fecha: $fecha, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Llegadas extends Table with TableInfo<Llegadas, Llegada> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Llegadas(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) = 36 AND id NOT GLOB \'*[^0-9a-f-]*\' AND substr(id, 9, 1) = \'-\' AND substr(id, 14, 1) = \'-\' AND substr(id, 19, 1) = \'-\' AND substr(id, 24, 1) = \'-\')',
  );
  static const VerificationMeta _pedidoIdMeta = const VerificationMeta(
    'pedidoId',
  );
  late final GeneratedColumn<String> pedidoId = GeneratedColumn<String>(
    'pedido_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'REFERENCES pedidos(id)',
  );
  static const VerificationMeta _proveedorMeta = const VerificationMeta(
    'proveedor',
  );
  late final GeneratedColumn<String> proveedor = GeneratedColumn<String>(
    'proveedor',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  late final GeneratedColumn<int> fecha = GeneratedColumn<int>(
    'fecha',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _notaMeta = const VerificationMeta('nota');
  late final GeneratedColumn<String> nota = GeneratedColumn<String>(
    'nota',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  late final GeneratedColumn<int> creadoEn = GeneratedColumn<int>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    pedidoId,
    proveedor,
    fecha,
    nota,
    creadoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'llegadas';
  @override
  VerificationContext validateIntegrity(
    Insertable<Llegada> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('pedido_id')) {
      context.handle(
        _pedidoIdMeta,
        pedidoId.isAcceptableOrUnknown(data['pedido_id']!, _pedidoIdMeta),
      );
    }
    if (data.containsKey('proveedor')) {
      context.handle(
        _proveedorMeta,
        proveedor.isAcceptableOrUnknown(data['proveedor']!, _proveedorMeta),
      );
    }
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    } else if (isInserting) {
      context.missing(_fechaMeta);
    }
    if (data.containsKey('nota')) {
      context.handle(
        _notaMeta,
        nota.isAcceptableOrUnknown(data['nota']!, _notaMeta),
      );
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Llegada map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Llegada(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      pedidoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pedido_id'],
      ),
      proveedor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}proveedor'],
      ),
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fecha'],
      )!,
      nota: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nota'],
      ),
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}creado_en'],
      )!,
    );
  }

  @override
  Llegadas createAlias(String alias) {
    return Llegadas(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class Llegada extends DataClass implements Insertable<Llegada> {
  final String id;
  final String? pedidoId;
  final String? proveedor;
  final int fecha;
  final String? nota;
  final int creadoEn;
  const Llegada({
    required this.id,
    this.pedidoId,
    this.proveedor,
    required this.fecha,
    this.nota,
    required this.creadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || pedidoId != null) {
      map['pedido_id'] = Variable<String>(pedidoId);
    }
    if (!nullToAbsent || proveedor != null) {
      map['proveedor'] = Variable<String>(proveedor);
    }
    map['fecha'] = Variable<int>(fecha);
    if (!nullToAbsent || nota != null) {
      map['nota'] = Variable<String>(nota);
    }
    map['creado_en'] = Variable<int>(creadoEn);
    return map;
  }

  LlegadasCompanion toCompanion(bool nullToAbsent) {
    return LlegadasCompanion(
      id: Value(id),
      pedidoId: pedidoId == null && nullToAbsent
          ? const Value.absent()
          : Value(pedidoId),
      proveedor: proveedor == null && nullToAbsent
          ? const Value.absent()
          : Value(proveedor),
      fecha: Value(fecha),
      nota: nota == null && nullToAbsent ? const Value.absent() : Value(nota),
      creadoEn: Value(creadoEn),
    );
  }

  factory Llegada.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Llegada(
      id: serializer.fromJson<String>(json['id']),
      pedidoId: serializer.fromJson<String?>(json['pedido_id']),
      proveedor: serializer.fromJson<String?>(json['proveedor']),
      fecha: serializer.fromJson<int>(json['fecha']),
      nota: serializer.fromJson<String?>(json['nota']),
      creadoEn: serializer.fromJson<int>(json['creado_en']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'pedido_id': serializer.toJson<String?>(pedidoId),
      'proveedor': serializer.toJson<String?>(proveedor),
      'fecha': serializer.toJson<int>(fecha),
      'nota': serializer.toJson<String?>(nota),
      'creado_en': serializer.toJson<int>(creadoEn),
    };
  }

  Llegada copyWith({
    String? id,
    Value<String?> pedidoId = const Value.absent(),
    Value<String?> proveedor = const Value.absent(),
    int? fecha,
    Value<String?> nota = const Value.absent(),
    int? creadoEn,
  }) => Llegada(
    id: id ?? this.id,
    pedidoId: pedidoId.present ? pedidoId.value : this.pedidoId,
    proveedor: proveedor.present ? proveedor.value : this.proveedor,
    fecha: fecha ?? this.fecha,
    nota: nota.present ? nota.value : this.nota,
    creadoEn: creadoEn ?? this.creadoEn,
  );
  Llegada copyWithCompanion(LlegadasCompanion data) {
    return Llegada(
      id: data.id.present ? data.id.value : this.id,
      pedidoId: data.pedidoId.present ? data.pedidoId.value : this.pedidoId,
      proveedor: data.proveedor.present ? data.proveedor.value : this.proveedor,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
      nota: data.nota.present ? data.nota.value : this.nota,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Llegada(')
          ..write('id: $id, ')
          ..write('pedidoId: $pedidoId, ')
          ..write('proveedor: $proveedor, ')
          ..write('fecha: $fecha, ')
          ..write('nota: $nota, ')
          ..write('creadoEn: $creadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, pedidoId, proveedor, fecha, nota, creadoEn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Llegada &&
          other.id == this.id &&
          other.pedidoId == this.pedidoId &&
          other.proveedor == this.proveedor &&
          other.fecha == this.fecha &&
          other.nota == this.nota &&
          other.creadoEn == this.creadoEn);
}

class LlegadasCompanion extends UpdateCompanion<Llegada> {
  final Value<String> id;
  final Value<String?> pedidoId;
  final Value<String?> proveedor;
  final Value<int> fecha;
  final Value<String?> nota;
  final Value<int> creadoEn;
  final Value<int> rowid;
  const LlegadasCompanion({
    this.id = const Value.absent(),
    this.pedidoId = const Value.absent(),
    this.proveedor = const Value.absent(),
    this.fecha = const Value.absent(),
    this.nota = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LlegadasCompanion.insert({
    required String id,
    this.pedidoId = const Value.absent(),
    this.proveedor = const Value.absent(),
    required int fecha,
    this.nota = const Value.absent(),
    required int creadoEn,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       fecha = Value(fecha),
       creadoEn = Value(creadoEn);
  static Insertable<Llegada> custom({
    Expression<String>? id,
    Expression<String>? pedidoId,
    Expression<String>? proveedor,
    Expression<int>? fecha,
    Expression<String>? nota,
    Expression<int>? creadoEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (pedidoId != null) 'pedido_id': pedidoId,
      if (proveedor != null) 'proveedor': proveedor,
      if (fecha != null) 'fecha': fecha,
      if (nota != null) 'nota': nota,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LlegadasCompanion copyWith({
    Value<String>? id,
    Value<String?>? pedidoId,
    Value<String?>? proveedor,
    Value<int>? fecha,
    Value<String?>? nota,
    Value<int>? creadoEn,
    Value<int>? rowid,
  }) {
    return LlegadasCompanion(
      id: id ?? this.id,
      pedidoId: pedidoId ?? this.pedidoId,
      proveedor: proveedor ?? this.proveedor,
      fecha: fecha ?? this.fecha,
      nota: nota ?? this.nota,
      creadoEn: creadoEn ?? this.creadoEn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (pedidoId.present) {
      map['pedido_id'] = Variable<String>(pedidoId.value);
    }
    if (proveedor.present) {
      map['proveedor'] = Variable<String>(proveedor.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<int>(fecha.value);
    }
    if (nota.present) {
      map['nota'] = Variable<String>(nota.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<int>(creadoEn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LlegadasCompanion(')
          ..write('id: $id, ')
          ..write('pedidoId: $pedidoId, ')
          ..write('proveedor: $proveedor, ')
          ..write('fecha: $fecha, ')
          ..write('nota: $nota, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class LlegadaLineas extends Table with TableInfo<LlegadaLineas, LlegadaLinea> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  LlegadaLineas(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) = 36 AND id NOT GLOB \'*[^0-9a-f-]*\' AND substr(id, 9, 1) = \'-\' AND substr(id, 14, 1) = \'-\' AND substr(id, 19, 1) = \'-\' AND substr(id, 24, 1) = \'-\')',
  );
  static const VerificationMeta _llegadaIdMeta = const VerificationMeta(
    'llegadaId',
  );
  late final GeneratedColumn<String> llegadaId = GeneratedColumn<String>(
    'llegada_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES llegadas(id)',
  );
  static const VerificationMeta _productoIdMeta = const VerificationMeta(
    'productoId',
  );
  late final GeneratedColumn<String> productoId = GeneratedColumn<String>(
    'producto_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES productos(id)',
  );
  static const VerificationMeta _cantidadMeta = const VerificationMeta(
    'cantidad',
  );
  late final GeneratedColumn<int> cantidad = GeneratedColumn<int>(
    'cantidad',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (cantidad > 0)',
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  late final GeneratedColumn<int> creadoEn = GeneratedColumn<int>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    llegadaId,
    productoId,
    cantidad,
    creadoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'llegada_lineas';
  @override
  VerificationContext validateIntegrity(
    Insertable<LlegadaLinea> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('llegada_id')) {
      context.handle(
        _llegadaIdMeta,
        llegadaId.isAcceptableOrUnknown(data['llegada_id']!, _llegadaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_llegadaIdMeta);
    }
    if (data.containsKey('producto_id')) {
      context.handle(
        _productoIdMeta,
        productoId.isAcceptableOrUnknown(data['producto_id']!, _productoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productoIdMeta);
    }
    if (data.containsKey('cantidad')) {
      context.handle(
        _cantidadMeta,
        cantidad.isAcceptableOrUnknown(data['cantidad']!, _cantidadMeta),
      );
    } else if (isInserting) {
      context.missing(_cantidadMeta);
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LlegadaLinea map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LlegadaLinea(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      llegadaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}llegada_id'],
      )!,
      productoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}producto_id'],
      )!,
      cantidad: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cantidad'],
      )!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}creado_en'],
      )!,
    );
  }

  @override
  LlegadaLineas createAlias(String alias) {
    return LlegadaLineas(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class LlegadaLinea extends DataClass implements Insertable<LlegadaLinea> {
  final String id;
  final String llegadaId;
  final String productoId;
  final int cantidad;
  final int creadoEn;
  const LlegadaLinea({
    required this.id,
    required this.llegadaId,
    required this.productoId,
    required this.cantidad,
    required this.creadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['llegada_id'] = Variable<String>(llegadaId);
    map['producto_id'] = Variable<String>(productoId);
    map['cantidad'] = Variable<int>(cantidad);
    map['creado_en'] = Variable<int>(creadoEn);
    return map;
  }

  LlegadaLineasCompanion toCompanion(bool nullToAbsent) {
    return LlegadaLineasCompanion(
      id: Value(id),
      llegadaId: Value(llegadaId),
      productoId: Value(productoId),
      cantidad: Value(cantidad),
      creadoEn: Value(creadoEn),
    );
  }

  factory LlegadaLinea.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LlegadaLinea(
      id: serializer.fromJson<String>(json['id']),
      llegadaId: serializer.fromJson<String>(json['llegada_id']),
      productoId: serializer.fromJson<String>(json['producto_id']),
      cantidad: serializer.fromJson<int>(json['cantidad']),
      creadoEn: serializer.fromJson<int>(json['creado_en']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'llegada_id': serializer.toJson<String>(llegadaId),
      'producto_id': serializer.toJson<String>(productoId),
      'cantidad': serializer.toJson<int>(cantidad),
      'creado_en': serializer.toJson<int>(creadoEn),
    };
  }

  LlegadaLinea copyWith({
    String? id,
    String? llegadaId,
    String? productoId,
    int? cantidad,
    int? creadoEn,
  }) => LlegadaLinea(
    id: id ?? this.id,
    llegadaId: llegadaId ?? this.llegadaId,
    productoId: productoId ?? this.productoId,
    cantidad: cantidad ?? this.cantidad,
    creadoEn: creadoEn ?? this.creadoEn,
  );
  LlegadaLinea copyWithCompanion(LlegadaLineasCompanion data) {
    return LlegadaLinea(
      id: data.id.present ? data.id.value : this.id,
      llegadaId: data.llegadaId.present ? data.llegadaId.value : this.llegadaId,
      productoId: data.productoId.present
          ? data.productoId.value
          : this.productoId,
      cantidad: data.cantidad.present ? data.cantidad.value : this.cantidad,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LlegadaLinea(')
          ..write('id: $id, ')
          ..write('llegadaId: $llegadaId, ')
          ..write('productoId: $productoId, ')
          ..write('cantidad: $cantidad, ')
          ..write('creadoEn: $creadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, llegadaId, productoId, cantidad, creadoEn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LlegadaLinea &&
          other.id == this.id &&
          other.llegadaId == this.llegadaId &&
          other.productoId == this.productoId &&
          other.cantidad == this.cantidad &&
          other.creadoEn == this.creadoEn);
}

class LlegadaLineasCompanion extends UpdateCompanion<LlegadaLinea> {
  final Value<String> id;
  final Value<String> llegadaId;
  final Value<String> productoId;
  final Value<int> cantidad;
  final Value<int> creadoEn;
  final Value<int> rowid;
  const LlegadaLineasCompanion({
    this.id = const Value.absent(),
    this.llegadaId = const Value.absent(),
    this.productoId = const Value.absent(),
    this.cantidad = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LlegadaLineasCompanion.insert({
    required String id,
    required String llegadaId,
    required String productoId,
    required int cantidad,
    required int creadoEn,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       llegadaId = Value(llegadaId),
       productoId = Value(productoId),
       cantidad = Value(cantidad),
       creadoEn = Value(creadoEn);
  static Insertable<LlegadaLinea> custom({
    Expression<String>? id,
    Expression<String>? llegadaId,
    Expression<String>? productoId,
    Expression<int>? cantidad,
    Expression<int>? creadoEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (llegadaId != null) 'llegada_id': llegadaId,
      if (productoId != null) 'producto_id': productoId,
      if (cantidad != null) 'cantidad': cantidad,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LlegadaLineasCompanion copyWith({
    Value<String>? id,
    Value<String>? llegadaId,
    Value<String>? productoId,
    Value<int>? cantidad,
    Value<int>? creadoEn,
    Value<int>? rowid,
  }) {
    return LlegadaLineasCompanion(
      id: id ?? this.id,
      llegadaId: llegadaId ?? this.llegadaId,
      productoId: productoId ?? this.productoId,
      cantidad: cantidad ?? this.cantidad,
      creadoEn: creadoEn ?? this.creadoEn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (llegadaId.present) {
      map['llegada_id'] = Variable<String>(llegadaId.value);
    }
    if (productoId.present) {
      map['producto_id'] = Variable<String>(productoId.value);
    }
    if (cantidad.present) {
      map['cantidad'] = Variable<int>(cantidad.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<int>(creadoEn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LlegadaLineasCompanion(')
          ..write('id: $id, ')
          ..write('llegadaId: $llegadaId, ')
          ..write('productoId: $productoId, ')
          ..write('cantidad: $cantidad, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class LlegadaAnulaciones extends Table
    with TableInfo<LlegadaAnulaciones, LlegadaAnulacione> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  LlegadaAnulaciones(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY CHECK (length(id) = 36 AND id NOT GLOB \'*[^0-9a-f-]*\' AND substr(id, 9, 1) = \'-\' AND substr(id, 14, 1) = \'-\' AND substr(id, 19, 1) = \'-\' AND substr(id, 24, 1) = \'-\')',
  );
  static const VerificationMeta _llegadaIdMeta = const VerificationMeta(
    'llegadaId',
  );
  late final GeneratedColumn<String> llegadaId = GeneratedColumn<String>(
    'llegada_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL UNIQUE REFERENCES llegadas(id)',
  );
  static const VerificationMeta _motivoMeta = const VerificationMeta('motivo');
  late final GeneratedColumn<String> motivo = GeneratedColumn<String>(
    'motivo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(motivo)) > 0)',
  );
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  late final GeneratedColumn<int> fecha = GeneratedColumn<int>(
    'fecha',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  late final GeneratedColumn<int> creadoEn = GeneratedColumn<int>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    llegadaId,
    motivo,
    fecha,
    creadoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'llegada_anulaciones';
  @override
  VerificationContext validateIntegrity(
    Insertable<LlegadaAnulacione> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('llegada_id')) {
      context.handle(
        _llegadaIdMeta,
        llegadaId.isAcceptableOrUnknown(data['llegada_id']!, _llegadaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_llegadaIdMeta);
    }
    if (data.containsKey('motivo')) {
      context.handle(
        _motivoMeta,
        motivo.isAcceptableOrUnknown(data['motivo']!, _motivoMeta),
      );
    } else if (isInserting) {
      context.missing(_motivoMeta);
    }
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    } else if (isInserting) {
      context.missing(_fechaMeta);
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LlegadaAnulacione map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LlegadaAnulacione(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      llegadaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}llegada_id'],
      )!,
      motivo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}motivo'],
      )!,
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fecha'],
      )!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}creado_en'],
      )!,
    );
  }

  @override
  LlegadaAnulaciones createAlias(String alias) {
    return LlegadaAnulaciones(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
  @override
  bool get dontWriteConstraints => true;
}

class LlegadaAnulacione extends DataClass
    implements Insertable<LlegadaAnulacione> {
  final String id;
  final String llegadaId;
  final String motivo;
  final int fecha;
  final int creadoEn;
  const LlegadaAnulacione({
    required this.id,
    required this.llegadaId,
    required this.motivo,
    required this.fecha,
    required this.creadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['llegada_id'] = Variable<String>(llegadaId);
    map['motivo'] = Variable<String>(motivo);
    map['fecha'] = Variable<int>(fecha);
    map['creado_en'] = Variable<int>(creadoEn);
    return map;
  }

  LlegadaAnulacionesCompanion toCompanion(bool nullToAbsent) {
    return LlegadaAnulacionesCompanion(
      id: Value(id),
      llegadaId: Value(llegadaId),
      motivo: Value(motivo),
      fecha: Value(fecha),
      creadoEn: Value(creadoEn),
    );
  }

  factory LlegadaAnulacione.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LlegadaAnulacione(
      id: serializer.fromJson<String>(json['id']),
      llegadaId: serializer.fromJson<String>(json['llegada_id']),
      motivo: serializer.fromJson<String>(json['motivo']),
      fecha: serializer.fromJson<int>(json['fecha']),
      creadoEn: serializer.fromJson<int>(json['creado_en']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'llegada_id': serializer.toJson<String>(llegadaId),
      'motivo': serializer.toJson<String>(motivo),
      'fecha': serializer.toJson<int>(fecha),
      'creado_en': serializer.toJson<int>(creadoEn),
    };
  }

  LlegadaAnulacione copyWith({
    String? id,
    String? llegadaId,
    String? motivo,
    int? fecha,
    int? creadoEn,
  }) => LlegadaAnulacione(
    id: id ?? this.id,
    llegadaId: llegadaId ?? this.llegadaId,
    motivo: motivo ?? this.motivo,
    fecha: fecha ?? this.fecha,
    creadoEn: creadoEn ?? this.creadoEn,
  );
  LlegadaAnulacione copyWithCompanion(LlegadaAnulacionesCompanion data) {
    return LlegadaAnulacione(
      id: data.id.present ? data.id.value : this.id,
      llegadaId: data.llegadaId.present ? data.llegadaId.value : this.llegadaId,
      motivo: data.motivo.present ? data.motivo.value : this.motivo,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LlegadaAnulacione(')
          ..write('id: $id, ')
          ..write('llegadaId: $llegadaId, ')
          ..write('motivo: $motivo, ')
          ..write('fecha: $fecha, ')
          ..write('creadoEn: $creadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, llegadaId, motivo, fecha, creadoEn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LlegadaAnulacione &&
          other.id == this.id &&
          other.llegadaId == this.llegadaId &&
          other.motivo == this.motivo &&
          other.fecha == this.fecha &&
          other.creadoEn == this.creadoEn);
}

class LlegadaAnulacionesCompanion extends UpdateCompanion<LlegadaAnulacione> {
  final Value<String> id;
  final Value<String> llegadaId;
  final Value<String> motivo;
  final Value<int> fecha;
  final Value<int> creadoEn;
  final Value<int> rowid;
  const LlegadaAnulacionesCompanion({
    this.id = const Value.absent(),
    this.llegadaId = const Value.absent(),
    this.motivo = const Value.absent(),
    this.fecha = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LlegadaAnulacionesCompanion.insert({
    required String id,
    required String llegadaId,
    required String motivo,
    required int fecha,
    required int creadoEn,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       llegadaId = Value(llegadaId),
       motivo = Value(motivo),
       fecha = Value(fecha),
       creadoEn = Value(creadoEn);
  static Insertable<LlegadaAnulacione> custom({
    Expression<String>? id,
    Expression<String>? llegadaId,
    Expression<String>? motivo,
    Expression<int>? fecha,
    Expression<int>? creadoEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (llegadaId != null) 'llegada_id': llegadaId,
      if (motivo != null) 'motivo': motivo,
      if (fecha != null) 'fecha': fecha,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LlegadaAnulacionesCompanion copyWith({
    Value<String>? id,
    Value<String>? llegadaId,
    Value<String>? motivo,
    Value<int>? fecha,
    Value<int>? creadoEn,
    Value<int>? rowid,
  }) {
    return LlegadaAnulacionesCompanion(
      id: id ?? this.id,
      llegadaId: llegadaId ?? this.llegadaId,
      motivo: motivo ?? this.motivo,
      fecha: fecha ?? this.fecha,
      creadoEn: creadoEn ?? this.creadoEn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (llegadaId.present) {
      map['llegada_id'] = Variable<String>(llegadaId.value);
    }
    if (motivo.present) {
      map['motivo'] = Variable<String>(motivo.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<int>(fecha.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<int>(creadoEn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LlegadaAnulacionesCompanion(')
          ..write('id: $id, ')
          ..write('llegadaId: $llegadaId, ')
          ..write('motivo: $motivo, ')
          ..write('fecha: $fecha, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class LlegadasVigente extends DataClass {
  final String id;
  final int fecha;
  final String productoId;
  final int cantidad;
  final int creadoEn;
  const LlegadasVigente({
    required this.id,
    required this.fecha,
    required this.productoId,
    required this.cantidad,
    required this.creadoEn,
  });
  factory LlegadasVigente.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LlegadasVigente(
      id: serializer.fromJson<String>(json['id']),
      fecha: serializer.fromJson<int>(json['fecha']),
      productoId: serializer.fromJson<String>(json['producto_id']),
      cantidad: serializer.fromJson<int>(json['cantidad']),
      creadoEn: serializer.fromJson<int>(json['creado_en']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'fecha': serializer.toJson<int>(fecha),
      'producto_id': serializer.toJson<String>(productoId),
      'cantidad': serializer.toJson<int>(cantidad),
      'creado_en': serializer.toJson<int>(creadoEn),
    };
  }

  LlegadasVigente copyWith({
    String? id,
    int? fecha,
    String? productoId,
    int? cantidad,
    int? creadoEn,
  }) => LlegadasVigente(
    id: id ?? this.id,
    fecha: fecha ?? this.fecha,
    productoId: productoId ?? this.productoId,
    cantidad: cantidad ?? this.cantidad,
    creadoEn: creadoEn ?? this.creadoEn,
  );
  @override
  String toString() {
    return (StringBuffer('LlegadasVigente(')
          ..write('id: $id, ')
          ..write('fecha: $fecha, ')
          ..write('productoId: $productoId, ')
          ..write('cantidad: $cantidad, ')
          ..write('creadoEn: $creadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, fecha, productoId, cantidad, creadoEn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LlegadasVigente &&
          other.id == this.id &&
          other.fecha == this.fecha &&
          other.productoId == this.productoId &&
          other.cantidad == this.cantidad &&
          other.creadoEn == this.creadoEn);
}

class LlegadasVigentes extends ViewInfo<LlegadasVigentes, LlegadasVigente>
    implements HasResultSet {
  final String? _alias;
  @override
  final _$BaseDatos attachedDatabase;
  LlegadasVigentes(this.attachedDatabase, [this._alias]);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    fecha,
    productoId,
    cantidad,
    creadoEn,
  ];
  @override
  String get aliasedName => _alias ?? entityName;
  @override
  String get entityName => 'llegadas_vigentes';
  @override
  Map<SqlDialect, String> get createViewStatements => {
    SqlDialect.sqlite: 'CREATE VIEW llegadas_vigentes AS SELECT l.id, l.fecha, ll.producto_id, ll.cantidad, l.creado_en FROM llegadas AS l JOIN llegada_lineas AS ll ON ll.llegada_id = l.id WHERE NOT EXISTS (SELECT 1 FROM llegada_anulaciones AS a WHERE a.llegada_id = l.id)',
  };
  @override
  LlegadasVigentes get asDslTable => this;
  @override
  LlegadasVigente map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LlegadasVigente(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fecha'],
      )!,
      productoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}producto_id'],
      )!,
      cantidad: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cantidad'],
      )!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}creado_en'],
      )!,
    );
  }

  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<int> fecha = GeneratedColumn<int>(
    'fecha',
    aliasedName,
    false,
    type: DriftSqlType.int,
  );
  late final GeneratedColumn<String> productoId = GeneratedColumn<String>(
    'producto_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<int> cantidad = GeneratedColumn<int>(
    'cantidad',
    aliasedName,
    false,
    type: DriftSqlType.int,
  );
  late final GeneratedColumn<int> creadoEn = GeneratedColumn<int>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
  );
  @override
  LlegadasVigentes createAlias(String alias) {
    return LlegadasVigentes(attachedDatabase, alias);
  }

  @override
  Query? get query => null;
  @override
  Set<String> get readTables => const {
    'llegadas',
    'llegada_lineas',
    'llegada_anulaciones',
    'productos',
    'pedidos',
  };
}

abstract class _$BaseDatos extends GeneratedDatabase {
  _$BaseDatos(QueryExecutor e) : super(e);
  $BaseDatosManager get managers => $BaseDatosManager(this);
  late final Productos productos = Productos(this);
  late final Index productosCodigoOrigen = Index(
    'productos_codigo_origen',
    'CREATE UNIQUE INDEX productos_codigo_origen ON productos (codigo_origen) WHERE codigo_origen IS NOT NULL',
  );
  late final Index productosPorNombre = Index(
    'productos_por_nombre',
    'CREATE INDEX productos_por_nombre ON productos (nombre)',
  );
  late final Conteos conteos = Conteos(this);
  late final Index conteosPorProducto = Index(
    'conteos_por_producto',
    'CREATE INDEX conteos_por_producto ON conteos (producto_id, fecha)',
  );
  late final Cuentas cuentas = Cuentas(this);
  late final Index unaSolaCuentaPropia = Index(
    'una_sola_cuenta_propia',
    'CREATE UNIQUE INDEX una_sola_cuenta_propia ON cuentas (tipo) WHERE tipo = \'propia\'',
  );
  late final Precios precios = Precios(this);
  late final Index preciosPorProducto = Index(
    'precios_por_producto',
    'CREATE INDEX precios_por_producto ON precios (producto_id, tipo, vigente_desde)',
  );
  late final Movimientos movimientos = Movimientos(this);
  late final MediosPago mediosPago = MediosPago(this);
  late final Index unMedioPorMovimiento = Index(
    'un_medio_por_movimiento',
    'CREATE UNIQUE INDEX un_medio_por_movimiento ON medios_pago (movimiento_id)',
  );
  late final Trigger mediosPagoSinUpdate = Trigger(
    'CREATE TRIGGER medios_pago_sin_update BEFORE UPDATE ON medios_pago BEGIN SELECT RAISE (ABORT, \'medios_pago es solo-agregar: no se cambia cómo se pagó\'); END',
    'medios_pago_sin_update',
  );
  late final Trigger mediosPagoSinDelete = Trigger(
    'CREATE TRIGGER medios_pago_sin_delete BEFORE DELETE ON medios_pago BEGIN SELECT RAISE (ABORT, \'medios_pago es solo-agregar: no se borra historial\'); END',
    'medios_pago_sin_delete',
  );
  late final Trigger mediosPagoSinReemplazo = Trigger(
    'CREATE TRIGGER medios_pago_sin_reemplazo BEFORE INSERT ON medios_pago WHEN EXISTS (SELECT 1 FROM medios_pago WHERE id = NEW.id OR movimiento_id = NEW.movimiento_id) BEGIN SELECT RAISE (ABORT, \'medios_pago es solo-agregar: ese id o ese movimiento ya tiene medio de pago\'); END',
    'medios_pago_sin_reemplazo',
  );
  late final CobroFiados cobroFiados = CobroFiados(this);
  late final Index cobroFiadosPorCobro = Index(
    'cobro_fiados_por_cobro',
    'CREATE INDEX cobro_fiados_por_cobro ON cobro_fiados (cobro_id)',
  );
  late final Index cobroFiadosPorFiado = Index(
    'cobro_fiados_por_fiado',
    'CREATE INDEX cobro_fiados_por_fiado ON cobro_fiados (fiado_id)',
  );
  late final Trigger cobroFiadosSinUpdate = Trigger(
    'CREATE TRIGGER cobro_fiados_sin_update BEFORE UPDATE ON cobro_fiados BEGIN SELECT RAISE (ABORT, \'cobro_fiados es solo-agregar: para corregir, anular el pago\'); END',
    'cobro_fiados_sin_update',
  );
  late final Trigger cobroFiadosSinDelete = Trigger(
    'CREATE TRIGGER cobro_fiados_sin_delete BEFORE DELETE ON cobro_fiados BEGIN SELECT RAISE (ABORT, \'cobro_fiados es solo-agregar: no se borra historial\'); END',
    'cobro_fiados_sin_delete',
  );
  late final Trigger cobroFiadosSinReemplazo = Trigger(
    'CREATE TRIGGER cobro_fiados_sin_reemplazo BEFORE INSERT ON cobro_fiados WHEN EXISTS (SELECT 1 FROM cobro_fiados WHERE id = NEW.id) BEGIN SELECT RAISE (ABORT, \'cobro_fiados es solo-agregar: ese id ya existe\'); END',
    'cobro_fiados_sin_reemplazo',
  );
  late final MovimientosVigentes movimientosVigentes = MovimientosVigentes(
    this,
  );
  late final Trigger cobroFiadosValido = Trigger(
    'CREATE TRIGGER cobro_fiados_valido BEFORE INSERT ON cobro_fiados BEGIN SELECT RAISE (ABORT, \'pago inválido: el cobro no existe, está anulado o no es un cobro\') WHERE NOT EXISTS (SELECT 1 FROM movimientos_vigentes AS c WHERE c.id = NEW.cobro_id AND c.tipo = \'cobro\'); SELECT RAISE (ABORT, \'pago inválido: el fiado no existe, está anulado o no es un fiado\') WHERE NOT EXISTS (SELECT 1 FROM movimientos_vigentes AS f WHERE f.id = NEW.fiado_id AND f.tipo IN (\'fiado\', \'consumo_propio\')); SELECT RAISE (ABORT, \'pago inválido: el pago y el fiado son de cuentas distintas\') WHERE (SELECT cuenta_id FROM movimientos WHERE id = NEW.cobro_id) IS NOT (SELECT cuenta_id FROM movimientos WHERE id = NEW.fiado_id); SELECT RAISE (ABORT, \'pago inválido: a ese fiado no le falta tanto\') WHERE NEW.monto_centavos + coalesce((SELECT sum(l.monto_centavos) FROM cobro_fiados AS l JOIN movimientos_vigentes AS c ON c.id = l.cobro_id WHERE l.fiado_id = NEW.fiado_id), 0) > (SELECT monto_centavos FROM movimientos WHERE id = NEW.fiado_id); SELECT RAISE (ABORT, \'pago inválido: se aplica más de lo que se pagó\') WHERE NEW.monto_centavos + coalesce((SELECT sum(l.monto_centavos) FROM cobro_fiados AS l WHERE l.cobro_id = NEW.cobro_id), 0) > (SELECT monto_centavos FROM movimientos WHERE id = NEW.cobro_id); END',
    'cobro_fiados_valido',
  );
  late final Ajustes ajustes = Ajustes(this);
  late final ConteosCaja conteosCaja = ConteosCaja(this);
  late final Index conteosCajaPorFecha = Index(
    'conteos_caja_por_fecha',
    'CREATE INDEX conteos_caja_por_fecha ON conteos_caja (fecha)',
  );
  late final Trigger conteosCajaSinUpdate = Trigger(
    'CREATE TRIGGER conteos_caja_sin_update BEFORE UPDATE ON conteos_caja BEGIN SELECT RAISE (ABORT, \'conteos_caja es solo-agregar: un conteo nuevo es una fila nueva\'); END',
    'conteos_caja_sin_update',
  );
  late final Trigger conteosCajaSinDelete = Trigger(
    'CREATE TRIGGER conteos_caja_sin_delete BEFORE DELETE ON conteos_caja BEGIN SELECT RAISE (ABORT, \'conteos_caja es solo-agregar: no se borra historial\'); END',
    'conteos_caja_sin_delete',
  );
  late final Trigger conteosCajaSinReemplazo = Trigger(
    'CREATE TRIGGER conteos_caja_sin_reemplazo BEFORE INSERT ON conteos_caja WHEN EXISTS (SELECT 1 FROM conteos_caja WHERE id = NEW.id) BEGIN SELECT RAISE (ABORT, \'conteos_caja es solo-agregar: ese id ya existe\'); END',
    'conteos_caja_sin_reemplazo',
  );
  late final ConteoBilletes conteoBilletes = ConteoBilletes(this);
  late final Index conteoBilletesUnico = Index(
    'conteo_billetes_unico',
    'CREATE UNIQUE INDEX conteo_billetes_unico ON conteo_billetes (conteo_id, denominacion_centavos)',
  );
  late final Trigger conteoBilletesSinUpdate = Trigger(
    'CREATE TRIGGER conteo_billetes_sin_update BEFORE UPDATE ON conteo_billetes BEGIN SELECT RAISE (ABORT, \'conteo_billetes es solo-agregar: un conteo nuevo es una fila nueva\'); END',
    'conteo_billetes_sin_update',
  );
  late final Trigger conteoBilletesSinDelete = Trigger(
    'CREATE TRIGGER conteo_billetes_sin_delete BEFORE DELETE ON conteo_billetes BEGIN SELECT RAISE (ABORT, \'conteo_billetes es solo-agregar: no se borra historial\'); END',
    'conteo_billetes_sin_delete',
  );
  late final Trigger conteoBilletesSinReemplazo = Trigger(
    'CREATE TRIGGER conteo_billetes_sin_reemplazo BEFORE INSERT ON conteo_billetes WHEN EXISTS (SELECT 1 FROM conteo_billetes WHERE id = NEW.id) BEGIN SELECT RAISE (ABORT, \'conteo_billetes es solo-agregar: ese id ya existe\'); END',
    'conteo_billetes_sin_reemplazo',
  );
  late final PagosVenta pagosVenta = PagosVenta(this);
  late final Index pagosVentaPorGrupo = Index(
    'pagos_venta_por_grupo',
    'CREATE INDEX pagos_venta_por_grupo ON pagos_venta (grupo_id)',
  );
  late final Trigger pagosVentaSinUpdate = Trigger(
    'CREATE TRIGGER pagos_venta_sin_update BEFORE UPDATE ON pagos_venta BEGIN SELECT RAISE (ABORT, \'pagos_venta es solo-agregar: si cambió, se agrega otra fila\'); END',
    'pagos_venta_sin_update',
  );
  late final Trigger pagosVentaSinDelete = Trigger(
    'CREATE TRIGGER pagos_venta_sin_delete BEFORE DELETE ON pagos_venta BEGIN SELECT RAISE (ABORT, \'pagos_venta es solo-agregar: no se borra historial\'); END',
    'pagos_venta_sin_delete',
  );
  late final Trigger pagosVentaSinReemplazo = Trigger(
    'CREATE TRIGGER pagos_venta_sin_reemplazo BEFORE INSERT ON pagos_venta WHEN EXISTS (SELECT 1 FROM pagos_venta WHERE id = NEW.id) BEGIN SELECT RAISE (ABORT, \'pagos_venta es solo-agregar: ese id ya existe\'); END',
    'pagos_venta_sin_reemplazo',
  );
  late final PreciosReferencia preciosReferencia = PreciosReferencia(this);
  late final Index preciosReferenciaPorProducto = Index(
    'precios_referencia_por_producto',
    'CREATE INDEX precios_referencia_por_producto ON precios_referencia (producto_id)',
  );
  late final Trigger preciosReferenciaSinUpdate = Trigger(
    'CREATE TRIGGER precios_referencia_sin_update BEFORE UPDATE ON precios_referencia BEGIN SELECT RAISE (ABORT, \'precios_referencia es solo-agregar: un dato nuevo es una fila nueva\'); END',
    'precios_referencia_sin_update',
  );
  late final Trigger preciosReferenciaSinDelete = Trigger(
    'CREATE TRIGGER precios_referencia_sin_delete BEFORE DELETE ON precios_referencia BEGIN SELECT RAISE (ABORT, \'precios_referencia es solo-agregar: no se borra historial\'); END',
    'precios_referencia_sin_delete',
  );
  late final Trigger preciosReferenciaSinReemplazo = Trigger(
    'CREATE TRIGGER precios_referencia_sin_reemplazo BEFORE INSERT ON precios_referencia WHEN EXISTS (SELECT 1 FROM precios_referencia WHERE id = NEW.id) BEGIN SELECT RAISE (ABORT, \'precios_referencia es solo-agregar: ese id ya existe\'); END',
    'precios_referencia_sin_reemplazo',
  );
  late final Index movimientosPorFecha = Index(
    'movimientos_por_fecha',
    'CREATE INDEX movimientos_por_fecha ON movimientos (fecha)',
  );
  late final Index movimientosPorCuenta = Index(
    'movimientos_por_cuenta',
    'CREATE INDEX movimientos_por_cuenta ON movimientos (cuenta_id)',
  );
  late final Index unaAnulacionPorMovimiento = Index(
    'una_anulacion_por_movimiento',
    'CREATE UNIQUE INDEX una_anulacion_por_movimiento ON movimientos (anula_id) WHERE anula_id IS NOT NULL',
  );
  late final Trigger movimientosSinUpdate = Trigger(
    'CREATE TRIGGER movimientos_sin_update BEFORE UPDATE ON movimientos BEGIN SELECT RAISE (ABORT, \'movimientos es solo-agregar: para corregir, anular con motivo\'); END',
    'movimientos_sin_update',
  );
  late final Trigger movimientosSinDelete = Trigger(
    'CREATE TRIGGER movimientos_sin_delete BEFORE DELETE ON movimientos BEGIN SELECT RAISE (ABORT, \'movimientos es solo-agregar: no se borra historial\'); END',
    'movimientos_sin_delete',
  );
  late final Trigger preciosSinUpdate = Trigger(
    'CREATE TRIGGER precios_sin_update BEFORE UPDATE ON precios BEGIN SELECT RAISE (ABORT, \'precios es solo-agregar: un precio nuevo es una fila nueva\'); END',
    'precios_sin_update',
  );
  late final Trigger preciosSinDelete = Trigger(
    'CREATE TRIGGER precios_sin_delete BEFORE DELETE ON precios BEGIN SELECT RAISE (ABORT, \'precios es solo-agregar: no se borra historial\'); END',
    'precios_sin_delete',
  );
  late final Trigger movimientosSinReemplazo = Trigger(
    'CREATE TRIGGER movimientos_sin_reemplazo BEFORE INSERT ON movimientos WHEN EXISTS (SELECT 1 FROM movimientos WHERE id = NEW.id) BEGIN SELECT RAISE (ABORT, \'movimientos es solo-agregar: ese id ya existe\'); END',
    'movimientos_sin_reemplazo',
  );
  late final Trigger preciosSinReemplazo = Trigger(
    'CREATE TRIGGER precios_sin_reemplazo BEFORE INSERT ON precios WHEN EXISTS (SELECT 1 FROM precios WHERE id = NEW.id) BEGIN SELECT RAISE (ABORT, \'precios es solo-agregar: ese id ya existe\'); END',
    'precios_sin_reemplazo',
  );
  late final Trigger conteosSinUpdate = Trigger(
    'CREATE TRIGGER conteos_sin_update BEFORE UPDATE ON conteos BEGIN SELECT RAISE (ABORT, \'conteos es solo-agregar: un conteo nuevo es una fila nueva\'); END',
    'conteos_sin_update',
  );
  late final Trigger conteosSinDelete = Trigger(
    'CREATE TRIGGER conteos_sin_delete BEFORE DELETE ON conteos BEGIN SELECT RAISE (ABORT, \'conteos es solo-agregar: no se borra historial\'); END',
    'conteos_sin_delete',
  );
  late final Trigger conteosSinReemplazo = Trigger(
    'CREATE TRIGGER conteos_sin_reemplazo BEFORE INSERT ON conteos WHEN EXISTS (SELECT 1 FROM conteos WHERE id = NEW.id) BEGIN SELECT RAISE (ABORT, \'conteos es solo-agregar: ese id ya existe\'); END',
    'conteos_sin_reemplazo',
  );
  late final Trigger productosSinDelete = Trigger(
    'CREATE TRIGGER productos_sin_delete BEFORE DELETE ON productos BEGIN SELECT RAISE (ABORT, \'productos no se borran: se marcan inactivo o descontinuado\'); END',
    'productos_sin_delete',
  );
  late final Trigger cuentasSinCambiarTipo = Trigger(
    'CREATE TRIGGER cuentas_sin_cambiar_tipo BEFORE UPDATE OF tipo ON cuentas WHEN NEW.tipo <> OLD.tipo BEGIN SELECT RAISE (ABORT, \'cuentas: el tipo no se cambia (cambiaría el sentido del historial)\'); END',
    'cuentas_sin_cambiar_tipo',
  );
  late final Trigger cuentasSinDelete = Trigger(
    'CREATE TRIGGER cuentas_sin_delete BEFORE DELETE ON cuentas BEGIN SELECT RAISE (ABORT, \'cuentas no se borran: tienen historial\'); END',
    'cuentas_sin_delete',
  );
  late final Trigger anulacionValida = Trigger(
    'CREATE TRIGGER anulacion_valida BEFORE INSERT ON movimientos WHEN NEW.tipo = \'anulacion\' BEGIN SELECT RAISE (ABORT, \'anulación inválida: el original no existe o es otra anulación\') WHERE NOT EXISTS (SELECT 1 FROM movimientos AS o WHERE o.id = NEW.anula_id AND o.tipo <> \'anulacion\'); SELECT RAISE (ABORT, \'anulación inválida: el monto debe ser igual al del original\') WHERE NEW.monto_centavos <> (SELECT o.monto_centavos FROM movimientos AS o WHERE o.id = NEW.anula_id); END',
    'anulacion_valida',
  );
  late final PlataCajon plataCajon = PlataCajon(this);
  late final Index plataCajonPorFecha = Index(
    'plata_cajon_por_fecha',
    'CREATE INDEX plata_cajon_por_fecha ON plata_cajon (fecha)',
  );
  late final Index plataCajonUnaAnulacion = Index(
    'plata_cajon_una_anulacion',
    'CREATE UNIQUE INDEX plata_cajon_una_anulacion ON plata_cajon (anula_id) WHERE anula_id IS NOT NULL',
  );
  late final Trigger plataCajonSinUpdate = Trigger(
    'CREATE TRIGGER plata_cajon_sin_update BEFORE UPDATE ON plata_cajon BEGIN SELECT RAISE (ABORT, \'plata_cajon es solo-agregar: para corregir, anular\'); END',
    'plata_cajon_sin_update',
  );
  late final Trigger plataCajonSinDelete = Trigger(
    'CREATE TRIGGER plata_cajon_sin_delete BEFORE DELETE ON plata_cajon BEGIN SELECT RAISE (ABORT, \'plata_cajon es solo-agregar: no se borra historial\'); END',
    'plata_cajon_sin_delete',
  );
  late final Trigger plataCajonSinReemplazo = Trigger(
    'CREATE TRIGGER plata_cajon_sin_reemplazo BEFORE INSERT ON plata_cajon WHEN EXISTS (SELECT 1 FROM plata_cajon WHERE id = NEW.id) BEGIN SELECT RAISE (ABORT, \'plata_cajon es solo-agregar: ese id ya existe\'); END',
    'plata_cajon_sin_reemplazo',
  );
  late final Trigger plataCajonAnulacionValida = Trigger(
    'CREATE TRIGGER plata_cajon_anulacion_valida BEFORE INSERT ON plata_cajon WHEN NEW.que = \'anulacion\' BEGIN SELECT RAISE (ABORT, \'anulación inválida: el original no existe o es otra anulación\') WHERE NOT EXISTS (SELECT 1 FROM plata_cajon AS o WHERE o.id = NEW.anula_id AND o.que <> \'anulacion\'); SELECT RAISE (ABORT, \'anulación inválida: el monto debe ser igual al del original\') WHERE NEW.centavos <> (SELECT o.centavos FROM plata_cajon AS o WHERE o.id = NEW.anula_id); END',
    'plata_cajon_anulacion_valida',
  );
  late final PlataCajonVigente plataCajonVigente = PlataCajonVigente(this);
  late final PlataCajonBilletes plataCajonBilletes = PlataCajonBilletes(this);
  late final Index plataCajonBilletesUnico = Index(
    'plata_cajon_billetes_unico',
    'CREATE UNIQUE INDEX plata_cajon_billetes_unico ON plata_cajon_billetes (plata_id, denominacion_centavos)',
  );
  late final Trigger plataCajonBilletesSinUpdate = Trigger(
    'CREATE TRIGGER plata_cajon_billetes_sin_update BEFORE UPDATE ON plata_cajon_billetes BEGIN SELECT RAISE (ABORT, \'plata_cajon_billetes es solo-agregar: para corregir, anular\'); END',
    'plata_cajon_billetes_sin_update',
  );
  late final Trigger plataCajonBilletesSinDelete = Trigger(
    'CREATE TRIGGER plata_cajon_billetes_sin_delete BEFORE DELETE ON plata_cajon_billetes BEGIN SELECT RAISE (ABORT, \'plata_cajon_billetes es solo-agregar: no se borra historial\'); END',
    'plata_cajon_billetes_sin_delete',
  );
  late final Trigger plataCajonBilletesSinReemplazo = Trigger(
    'CREATE TRIGGER plata_cajon_billetes_sin_reemplazo BEFORE INSERT ON plata_cajon_billetes WHEN EXISTS (SELECT 1 FROM plata_cajon_billetes WHERE id = NEW.id) BEGIN SELECT RAISE (ABORT, \'plata_cajon_billetes es solo-agregar: ese id ya existe\'); END',
    'plata_cajon_billetes_sin_reemplazo',
  );
  late final Pausas pausas = Pausas(this);
  late final Index pausasPorFecha = Index(
    'pausas_por_fecha',
    'CREATE INDEX pausas_por_fecha ON pausas (fecha)',
  );
  late final Trigger pausasSinUpdate = Trigger(
    'CREATE TRIGGER pausas_sin_update BEFORE UPDATE ON pausas BEGIN SELECT RAISE (ABORT, \'pausas es solo-agregar: para corregir, anular\'); END',
    'pausas_sin_update',
  );
  late final Trigger pausasSinDelete = Trigger(
    'CREATE TRIGGER pausas_sin_delete BEFORE DELETE ON pausas BEGIN SELECT RAISE (ABORT, \'pausas es solo-agregar: no se borra historial\'); END',
    'pausas_sin_delete',
  );
  late final Trigger pausasSinReemplazo = Trigger(
    'CREATE TRIGGER pausas_sin_reemplazo BEFORE INSERT ON pausas WHEN EXISTS (SELECT 1 FROM pausas WHERE id = NEW.id) BEGIN SELECT RAISE (ABORT, \'pausas es solo-agregar: ese id ya existe\'); END',
    'pausas_sin_reemplazo',
  );
  late final Pedidos pedidos = Pedidos(this);
  late final Trigger pedidosSinUpdate = Trigger(
    'CREATE TRIGGER pedidos_sin_update BEFORE UPDATE ON pedidos BEGIN SELECT RAISE (ABORT, \'pedidos es solo-agregar: para corregir, anular\'); END',
    'pedidos_sin_update',
  );
  late final Trigger pedidosSinDelete = Trigger(
    'CREATE TRIGGER pedidos_sin_delete BEFORE DELETE ON pedidos BEGIN SELECT RAISE (ABORT, \'pedidos es solo-agregar: no se borra historial\'); END',
    'pedidos_sin_delete',
  );
  late final Trigger pedidosSinReemplazo = Trigger(
    'CREATE TRIGGER pedidos_sin_reemplazo BEFORE INSERT ON pedidos WHEN EXISTS (SELECT 1 FROM pedidos WHERE id = NEW.id) BEGIN SELECT RAISE (ABORT, \'pedidos es solo-agregar: ese id ya existe\'); END',
    'pedidos_sin_reemplazo',
  );
  late final PedidoLineas pedidoLineas = PedidoLineas(this);
  late final Index pedidoLineasUnico = Index(
    'pedido_lineas_unico',
    'CREATE UNIQUE INDEX pedido_lineas_unico ON pedido_lineas (pedido_id, producto_id)',
  );
  late final Trigger pedidoLineasSinUpdate = Trigger(
    'CREATE TRIGGER pedido_lineas_sin_update BEFORE UPDATE ON pedido_lineas BEGIN SELECT RAISE (ABORT, \'pedido_lineas es solo-agregar: para corregir, anular\'); END',
    'pedido_lineas_sin_update',
  );
  late final Trigger pedidoLineasSinDelete = Trigger(
    'CREATE TRIGGER pedido_lineas_sin_delete BEFORE DELETE ON pedido_lineas BEGIN SELECT RAISE (ABORT, \'pedido_lineas es solo-agregar: no se borra historial\'); END',
    'pedido_lineas_sin_delete',
  );
  late final Trigger pedidoLineasSinReemplazo = Trigger(
    'CREATE TRIGGER pedido_lineas_sin_reemplazo BEFORE INSERT ON pedido_lineas WHEN EXISTS (SELECT 1 FROM pedido_lineas WHERE id = NEW.id) BEGIN SELECT RAISE (ABORT, \'pedido_lineas es solo-agregar: ese id ya existe\'); END',
    'pedido_lineas_sin_reemplazo',
  );
  late final PedidoCancelaciones pedidoCancelaciones = PedidoCancelaciones(
    this,
  );
  late final Trigger pedidoCancelacionesSinUpdate = Trigger(
    'CREATE TRIGGER pedido_cancelaciones_sin_update BEFORE UPDATE ON pedido_cancelaciones BEGIN SELECT RAISE (ABORT, \'pedido_cancelaciones es solo-agregar: para corregir, anular\'); END',
    'pedido_cancelaciones_sin_update',
  );
  late final Trigger pedidoCancelacionesSinDelete = Trigger(
    'CREATE TRIGGER pedido_cancelaciones_sin_delete BEFORE DELETE ON pedido_cancelaciones BEGIN SELECT RAISE (ABORT, \'pedido_cancelaciones es solo-agregar: no se borra historial\'); END',
    'pedido_cancelaciones_sin_delete',
  );
  late final Trigger pedidoCancelacionesSinReemplazo = Trigger(
    'CREATE TRIGGER pedido_cancelaciones_sin_reemplazo BEFORE INSERT ON pedido_cancelaciones WHEN EXISTS (SELECT 1 FROM pedido_cancelaciones WHERE id = NEW.id) BEGIN SELECT RAISE (ABORT, \'pedido_cancelaciones es solo-agregar: ese id ya existe\'); END',
    'pedido_cancelaciones_sin_reemplazo',
  );
  late final Llegadas llegadas = Llegadas(this);
  late final Index llegadasPorFecha = Index(
    'llegadas_por_fecha',
    'CREATE INDEX llegadas_por_fecha ON llegadas (fecha)',
  );
  late final Trigger llegadasSinUpdate = Trigger(
    'CREATE TRIGGER llegadas_sin_update BEFORE UPDATE ON llegadas BEGIN SELECT RAISE (ABORT, \'llegadas es solo-agregar: para corregir, anular\'); END',
    'llegadas_sin_update',
  );
  late final Trigger llegadasSinDelete = Trigger(
    'CREATE TRIGGER llegadas_sin_delete BEFORE DELETE ON llegadas BEGIN SELECT RAISE (ABORT, \'llegadas es solo-agregar: no se borra historial\'); END',
    'llegadas_sin_delete',
  );
  late final Trigger llegadasSinReemplazo = Trigger(
    'CREATE TRIGGER llegadas_sin_reemplazo BEFORE INSERT ON llegadas WHEN EXISTS (SELECT 1 FROM llegadas WHERE id = NEW.id) BEGIN SELECT RAISE (ABORT, \'llegadas es solo-agregar: ese id ya existe\'); END',
    'llegadas_sin_reemplazo',
  );
  late final LlegadaLineas llegadaLineas = LlegadaLineas(this);
  late final Index llegadaLineasUnico = Index(
    'llegada_lineas_unico',
    'CREATE UNIQUE INDEX llegada_lineas_unico ON llegada_lineas (llegada_id, producto_id)',
  );
  late final Index llegadaLineasPorProducto = Index(
    'llegada_lineas_por_producto',
    'CREATE INDEX llegada_lineas_por_producto ON llegada_lineas (producto_id)',
  );
  late final Trigger llegadaLineasSinUpdate = Trigger(
    'CREATE TRIGGER llegada_lineas_sin_update BEFORE UPDATE ON llegada_lineas BEGIN SELECT RAISE (ABORT, \'llegada_lineas es solo-agregar: para corregir, anular\'); END',
    'llegada_lineas_sin_update',
  );
  late final Trigger llegadaLineasSinDelete = Trigger(
    'CREATE TRIGGER llegada_lineas_sin_delete BEFORE DELETE ON llegada_lineas BEGIN SELECT RAISE (ABORT, \'llegada_lineas es solo-agregar: no se borra historial\'); END',
    'llegada_lineas_sin_delete',
  );
  late final Trigger llegadaLineasSinReemplazo = Trigger(
    'CREATE TRIGGER llegada_lineas_sin_reemplazo BEFORE INSERT ON llegada_lineas WHEN EXISTS (SELECT 1 FROM llegada_lineas WHERE id = NEW.id) BEGIN SELECT RAISE (ABORT, \'llegada_lineas es solo-agregar: ese id ya existe\'); END',
    'llegada_lineas_sin_reemplazo',
  );
  late final LlegadaAnulaciones llegadaAnulaciones = LlegadaAnulaciones(this);
  late final Trigger llegadaAnulacionesSinUpdate = Trigger(
    'CREATE TRIGGER llegada_anulaciones_sin_update BEFORE UPDATE ON llegada_anulaciones BEGIN SELECT RAISE (ABORT, \'llegada_anulaciones es solo-agregar: para corregir, anular\'); END',
    'llegada_anulaciones_sin_update',
  );
  late final Trigger llegadaAnulacionesSinDelete = Trigger(
    'CREATE TRIGGER llegada_anulaciones_sin_delete BEFORE DELETE ON llegada_anulaciones BEGIN SELECT RAISE (ABORT, \'llegada_anulaciones es solo-agregar: no se borra historial\'); END',
    'llegada_anulaciones_sin_delete',
  );
  late final Trigger llegadaAnulacionesSinReemplazo = Trigger(
    'CREATE TRIGGER llegada_anulaciones_sin_reemplazo BEFORE INSERT ON llegada_anulaciones WHEN EXISTS (SELECT 1 FROM llegada_anulaciones WHERE id = NEW.id) BEGIN SELECT RAISE (ABORT, \'llegada_anulaciones es solo-agregar: ese id ya existe\'); END',
    'llegada_anulaciones_sin_reemplazo',
  );
  late final LlegadasVigentes llegadasVigentes = LlegadasVigentes(this);
  Selectable<int> saldoCuenta(String? cuenta) {
    return customSelect(
      'SELECT coalesce(sum(CASE WHEN tipo IN (\'fiado\', \'consumo_propio\') THEN monto_centavos WHEN tipo = \'cobro\' THEN -monto_centavos ELSE 0 END), 0) AS saldo FROM movimientos_vigentes WHERE cuenta_id = ?1',
      variables: [Variable<String>(cuenta)],
      readsFrom: {this.movimientos, this.productos, this.cuentas},
    ).map((QueryRow row) => row.read<int>('saldo'));
  }

  Selectable<int> precioActual(String producto, String tipo, int ahora) {
    return customSelect(
      'SELECT centavos FROM precios WHERE producto_id = ?1 AND tipo = ?2 AND vigente_desde <= ?3 ORDER BY vigente_desde DESC, creado_en DESC, "rowid" DESC LIMIT 1',
      variables: [
        Variable<String>(producto),
        Variable<String>(tipo),
        Variable<int>(ahora),
      ],
      readsFrom: {this.precios},
    ).map((QueryRow row) => row.read<int>('centavos'));
  }

  Selectable<int> cajaEntre(int desde, int hasta) {
    return customSelect(
      'SELECT coalesce(sum(CASE WHEN v.tipo IN (\'venta\', \'cobro\') THEN v.monto_centavos WHEN v.tipo IN (\'compra\', \'gasto\') THEN -v.monto_centavos ELSE 0 END), 0) + coalesce((SELECT sum(CASE WHEN c.que IN (\'puso\', \'devolvio\') THEN c.centavos ELSE -c.centavos END) FROM plata_cajon_vigente AS c WHERE c.fecha >= ?1 AND c.fecha < ?2), 0) AS caja FROM movimientos_vigentes AS v JOIN movimientos AS m ON m.id = v.id WHERE m.revisar_fecha = 0 AND v.fecha >= ?1 AND v.fecha < ?2 AND NOT EXISTS (SELECT 1 AS _c0 FROM medios_pago AS mp WHERE mp.movimiento_id = v.id AND mp.medio = \'qr\')',
      variables: [Variable<int>(desde), Variable<int>(hasta)],
      readsFrom: {
        this.movimientos,
        this.mediosPago,
        this.plataCajon,
        this.cuentas,
        this.productos,
      },
    ).map((QueryRow row) => row.read<int>('caja'));
  }

  Selectable<int> porRevisarFecha() {
    return customSelect(
      'SELECT count(*) AS n FROM movimientos_vigentes AS v JOIN movimientos AS m ON m.id = v.id WHERE m.fecha IS NULL OR m.revisar_fecha = 1',
      variables: [],
      readsFrom: {this.movimientos, this.productos, this.cuentas},
    ).map((QueryRow row) => row.read<int>('n'));
  }

  Selectable<int?> stockProducto(String producto) {
    return customSelect(
      'SELECT CASE WHEN c.cantidad IS NULL THEN NULL ELSE c.cantidad + coalesce((SELECT sum(m.cantidad) FROM movimientos_vigentes AS m WHERE m.producto_id = ?1 AND m.tipo = \'compra\' AND m.cantidad IS NOT NULL AND m.fecha > c.fecha), 0) + coalesce((SELECT sum(l.cantidad) FROM llegadas_vigentes AS l WHERE l.producto_id = ?1 AND l.fecha > c.fecha), 0) - coalesce((SELECT sum(m.cantidad) FROM movimientos_vigentes AS m WHERE m.producto_id = ?1 AND m.tipo IN (\'venta\', \'fiado\', \'consumo_propio\') AND m.fecha > c.fecha AND NOT EXISTS (SELECT 1 FROM movimientos AS o WHERE o.id = m.id AND (o.revisar_fecha = 1 OR coalesce(o.nota, \'\') LIKE \'Del cuaderno%\'))), 0) END AS stock FROM (SELECT 1 AS _c0) AS uno LEFT JOIN (SELECT cantidad, fecha FROM conteos WHERE producto_id = ?1 ORDER BY fecha DESC, creado_en DESC, "rowid" DESC LIMIT 1) AS c ON 1 = 1',
      variables: [Variable<String>(producto)],
      readsFrom: {
        this.movimientos,
        this.conteos,
        this.productos,
        this.cuentas,
        this.llegadas,
        this.llegadaLineas,
        this.llegadaAnulaciones,
        this.pedidos,
      },
    ).map((QueryRow row) => row.readNullable<int>('stock'));
  }

  Selectable<HistorialPreciosResult> historialPrecios(
    String producto,
    String tipo,
  ) {
    return customSelect(
      'SELECT id, tipo, centavos, vigente_desde, usuario, fuente, confianza, creado_en FROM precios WHERE producto_id = ?1 AND tipo = ?2 ORDER BY vigente_desde DESC, creado_en DESC',
      variables: [Variable<String>(producto), Variable<String>(tipo)],
      readsFrom: {this.precios},
    ).map(
      (QueryRow row) => HistorialPreciosResult(
        id: row.read<String>('id'),
        tipo: row.read<String>('tipo'),
        centavos: row.read<int>('centavos'),
        vigenteDesde: row.read<int>('vigente_desde'),
        usuario: row.read<String>('usuario'),
        fuente: row.readNullable<String>('fuente'),
        confianza: row.readNullable<String>('confianza'),
        creadoEn: row.read<int>('creado_en'),
      ),
    );
  }

  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    productos,
    productosCodigoOrigen,
    productosPorNombre,
    conteos,
    conteosPorProducto,
    cuentas,
    unaSolaCuentaPropia,
    precios,
    preciosPorProducto,
    movimientos,
    mediosPago,
    unMedioPorMovimiento,
    mediosPagoSinUpdate,
    mediosPagoSinDelete,
    mediosPagoSinReemplazo,
    cobroFiados,
    cobroFiadosPorCobro,
    cobroFiadosPorFiado,
    cobroFiadosSinUpdate,
    cobroFiadosSinDelete,
    cobroFiadosSinReemplazo,
    movimientosVigentes,
    cobroFiadosValido,
    ajustes,
    conteosCaja,
    conteosCajaPorFecha,
    conteosCajaSinUpdate,
    conteosCajaSinDelete,
    conteosCajaSinReemplazo,
    conteoBilletes,
    conteoBilletesUnico,
    conteoBilletesSinUpdate,
    conteoBilletesSinDelete,
    conteoBilletesSinReemplazo,
    pagosVenta,
    pagosVentaPorGrupo,
    pagosVentaSinUpdate,
    pagosVentaSinDelete,
    pagosVentaSinReemplazo,
    preciosReferencia,
    preciosReferenciaPorProducto,
    preciosReferenciaSinUpdate,
    preciosReferenciaSinDelete,
    preciosReferenciaSinReemplazo,
    movimientosPorFecha,
    movimientosPorCuenta,
    unaAnulacionPorMovimiento,
    movimientosSinUpdate,
    movimientosSinDelete,
    preciosSinUpdate,
    preciosSinDelete,
    movimientosSinReemplazo,
    preciosSinReemplazo,
    conteosSinUpdate,
    conteosSinDelete,
    conteosSinReemplazo,
    productosSinDelete,
    cuentasSinCambiarTipo,
    cuentasSinDelete,
    anulacionValida,
    plataCajon,
    plataCajonPorFecha,
    plataCajonUnaAnulacion,
    plataCajonSinUpdate,
    plataCajonSinDelete,
    plataCajonSinReemplazo,
    plataCajonAnulacionValida,
    plataCajonVigente,
    plataCajonBilletes,
    plataCajonBilletesUnico,
    plataCajonBilletesSinUpdate,
    plataCajonBilletesSinDelete,
    plataCajonBilletesSinReemplazo,
    pausas,
    pausasPorFecha,
    pausasSinUpdate,
    pausasSinDelete,
    pausasSinReemplazo,
    pedidos,
    pedidosSinUpdate,
    pedidosSinDelete,
    pedidosSinReemplazo,
    pedidoLineas,
    pedidoLineasUnico,
    pedidoLineasSinUpdate,
    pedidoLineasSinDelete,
    pedidoLineasSinReemplazo,
    pedidoCancelaciones,
    pedidoCancelacionesSinUpdate,
    pedidoCancelacionesSinDelete,
    pedidoCancelacionesSinReemplazo,
    llegadas,
    llegadasPorFecha,
    llegadasSinUpdate,
    llegadasSinDelete,
    llegadasSinReemplazo,
    llegadaLineas,
    llegadaLineasUnico,
    llegadaLineasPorProducto,
    llegadaLineasSinUpdate,
    llegadaLineasSinDelete,
    llegadaLineasSinReemplazo,
    llegadaAnulaciones,
    llegadaAnulacionesSinUpdate,
    llegadaAnulacionesSinDelete,
    llegadaAnulacionesSinReemplazo,
    llegadasVigentes,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'medios_pago',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'medios_pago',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'medios_pago',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cobro_fiados',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cobro_fiados',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cobro_fiados',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cobro_fiados',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'conteos_caja',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'conteos_caja',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'conteos_caja',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'conteo_billetes',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'conteo_billetes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'conteo_billetes',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pagos_venta',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pagos_venta',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pagos_venta',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'precios_referencia',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'precios_referencia',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'precios_referencia',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'movimientos',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'movimientos',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'precios',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'precios',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'movimientos',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'precios',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'conteos',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'conteos',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'conteos',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'productos',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cuentas',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cuentas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'movimientos',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'plata_cajon',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'plata_cajon',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'plata_cajon',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'plata_cajon',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'plata_cajon_billetes',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'plata_cajon_billetes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'plata_cajon_billetes',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pausas',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pausas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pausas',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pedidos',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pedidos',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pedidos',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pedido_lineas',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pedido_lineas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pedido_lineas',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pedido_cancelaciones',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pedido_cancelaciones',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'pedido_cancelaciones',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'llegadas',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'llegadas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'llegadas',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'llegada_lineas',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'llegada_lineas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'llegada_lineas',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'llegada_anulaciones',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'llegada_anulaciones',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'llegada_anulaciones',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
  ]);
}

typedef $ProductosCreateCompanionBuilder = ProductosCompanion Function({
  required String id,
  Value<String?> codigoOrigen,
  required String nombre,
  Value<String> unidad,
  Value<String> estado,
  Value<String?> fotoRuta,
  Value<int> favorito,
  required int creadoEn,
  Value<String?> estante,
  Value<int> rowid,
});
typedef $ProductosUpdateCompanionBuilder = ProductosCompanion Function({
  Value<String> id,
  Value<String?> codigoOrigen,
  Value<String> nombre,
  Value<String> unidad,
  Value<String> estado,
  Value<String?> fotoRuta,
  Value<int> favorito,
  Value<int> creadoEn,
  Value<String?> estante,
  Value<int> rowid,
});

final class $ProductosReferences
    extends BaseReferences<_$BaseDatos, Productos, Producto> {
  $ProductosReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<Conteos, List<Conteo>> _conteosRefsTable(
    _$BaseDatos db,
  ) => MultiTypedResultKey.fromTable(
    db.conteos,
    aliasName: 'productos__id__conteos__producto_id',
  );

  $ConteosProcessedTableManager get conteosRefs {
    final manager = $ConteosTableManager(
      $_db,
      $_db.conteos,
    ).filter((f) => f.productoId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_conteosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Precios, List<Precio>> _preciosRefsTable(
    _$BaseDatos db,
  ) => MultiTypedResultKey.fromTable(
    db.precios,
    aliasName: 'productos__id__precios__producto_id',
  );

  $PreciosProcessedTableManager get preciosRefs {
    final manager = $PreciosTableManager(
      $_db,
      $_db.precios,
    ).filter((f) => f.productoId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_preciosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Movimientos, List<Movimiento>>
  _movimientosRefsTable(_$BaseDatos db) => MultiTypedResultKey.fromTable(
    db.movimientos,
    aliasName: 'productos__id__movimientos__producto_id',
  );

  $MovimientosProcessedTableManager get movimientosRefs {
    final manager = $MovimientosTableManager(
      $_db,
      $_db.movimientos,
    ).filter((f) => f.productoId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_movimientosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<PreciosReferencia, List<PreciosReferenciaData>>
  _preciosReferenciaRefsTable(_$BaseDatos db) => MultiTypedResultKey.fromTable(
    db.preciosReferencia,
    aliasName: 'productos__id__precios_referencia__producto_id',
  );

  $PreciosReferenciaProcessedTableManager get preciosReferenciaRefs {
    final manager = $PreciosReferenciaTableManager(
      $_db,
      $_db.preciosReferencia,
    ).filter((f) => f.productoId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _preciosReferenciaRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<PedidoLineas, List<PedidoLinea>>
  _pedidoLineasRefsTable(_$BaseDatos db) => MultiTypedResultKey.fromTable(
    db.pedidoLineas,
    aliasName: 'productos__id__pedido_lineas__producto_id',
  );

  $PedidoLineasProcessedTableManager get pedidoLineasRefs {
    final manager = $PedidoLineasTableManager(
      $_db,
      $_db.pedidoLineas,
    ).filter((f) => f.productoId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_pedidoLineasRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<LlegadaLineas, List<LlegadaLinea>>
  _llegadaLineasRefsTable(_$BaseDatos db) => MultiTypedResultKey.fromTable(
    db.llegadaLineas,
    aliasName: 'productos__id__llegada_lineas__producto_id',
  );

  $LlegadaLineasProcessedTableManager get llegadaLineasRefs {
    final manager = $LlegadaLineasTableManager(
      $_db,
      $_db.llegadaLineas,
    ).filter((f) => f.productoId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_llegadaLineasRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $ProductosFilterComposer extends Composer<_$BaseDatos, Productos> {
  $ProductosFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get codigoOrigen => $composableBuilder(
    column: $table.codigoOrigen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unidad => $composableBuilder(
    column: $table.unidad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fotoRuta => $composableBuilder(
    column: $table.fotoRuta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get favorito => $composableBuilder(
    column: $table.favorito,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get estante => $composableBuilder(
    column: $table.estante,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> conteosRefs(
    Expression<bool> Function($ConteosFilterComposer f) f,
  ) {
    final $ConteosFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.conteos,
      getReferencedColumn: (t) => t.productoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ConteosFilterComposer(
            $db: $db,
            $table: $db.conteos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> preciosRefs(
    Expression<bool> Function($PreciosFilterComposer f) f,
  ) {
    final $PreciosFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.precios,
      getReferencedColumn: (t) => t.productoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PreciosFilterComposer(
            $db: $db,
            $table: $db.precios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> movimientosRefs(
    Expression<bool> Function($MovimientosFilterComposer f) f,
  ) {
    final $MovimientosFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.productoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MovimientosFilterComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> preciosReferenciaRefs(
    Expression<bool> Function($PreciosReferenciaFilterComposer f) f,
  ) {
    final $PreciosReferenciaFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.preciosReferencia,
      getReferencedColumn: (t) => t.productoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PreciosReferenciaFilterComposer(
            $db: $db,
            $table: $db.preciosReferencia,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> pedidoLineasRefs(
    Expression<bool> Function($PedidoLineasFilterComposer f) f,
  ) {
    final $PedidoLineasFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pedidoLineas,
      getReferencedColumn: (t) => t.productoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PedidoLineasFilterComposer(
            $db: $db,
            $table: $db.pedidoLineas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> llegadaLineasRefs(
    Expression<bool> Function($LlegadaLineasFilterComposer f) f,
  ) {
    final $LlegadaLineasFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.llegadaLineas,
      getReferencedColumn: (t) => t.productoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $LlegadaLineasFilterComposer(
            $db: $db,
            $table: $db.llegadaLineas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $ProductosOrderingComposer extends Composer<_$BaseDatos, Productos> {
  $ProductosOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get codigoOrigen => $composableBuilder(
    column: $table.codigoOrigen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unidad => $composableBuilder(
    column: $table.unidad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fotoRuta => $composableBuilder(
    column: $table.fotoRuta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get favorito => $composableBuilder(
    column: $table.favorito,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get estante => $composableBuilder(
    column: $table.estante,
    builder: (column) => ColumnOrderings(column),
  );
}

class $ProductosAnnotationComposer extends Composer<_$BaseDatos, Productos> {
  $ProductosAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get codigoOrigen => $composableBuilder(
    column: $table.codigoOrigen,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get unidad =>
      $composableBuilder(column: $table.unidad, builder: (column) => column);

  GeneratedColumn<String> get estado =>
      $composableBuilder(column: $table.estado, builder: (column) => column);

  GeneratedColumn<String> get fotoRuta =>
      $composableBuilder(column: $table.fotoRuta, builder: (column) => column);

  GeneratedColumn<int> get favorito =>
      $composableBuilder(column: $table.favorito, builder: (column) => column);

  GeneratedColumn<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<String> get estante =>
      $composableBuilder(column: $table.estante, builder: (column) => column);

  Expression<T> conteosRefs<T extends Object>(
    Expression<T> Function($ConteosAnnotationComposer a) f,
  ) {
    final $ConteosAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.conteos,
      getReferencedColumn: (t) => t.productoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ConteosAnnotationComposer(
            $db: $db,
            $table: $db.conteos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> preciosRefs<T extends Object>(
    Expression<T> Function($PreciosAnnotationComposer a) f,
  ) {
    final $PreciosAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.precios,
      getReferencedColumn: (t) => t.productoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PreciosAnnotationComposer(
            $db: $db,
            $table: $db.precios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> movimientosRefs<T extends Object>(
    Expression<T> Function($MovimientosAnnotationComposer a) f,
  ) {
    final $MovimientosAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.productoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MovimientosAnnotationComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> preciosReferenciaRefs<T extends Object>(
    Expression<T> Function($PreciosReferenciaAnnotationComposer a) f,
  ) {
    final $PreciosReferenciaAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.preciosReferencia,
      getReferencedColumn: (t) => t.productoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PreciosReferenciaAnnotationComposer(
            $db: $db,
            $table: $db.preciosReferencia,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> pedidoLineasRefs<T extends Object>(
    Expression<T> Function($PedidoLineasAnnotationComposer a) f,
  ) {
    final $PedidoLineasAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pedidoLineas,
      getReferencedColumn: (t) => t.productoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PedidoLineasAnnotationComposer(
            $db: $db,
            $table: $db.pedidoLineas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> llegadaLineasRefs<T extends Object>(
    Expression<T> Function($LlegadaLineasAnnotationComposer a) f,
  ) {
    final $LlegadaLineasAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.llegadaLineas,
      getReferencedColumn: (t) => t.productoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $LlegadaLineasAnnotationComposer(
            $db: $db,
            $table: $db.llegadaLineas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $ProductosTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          Productos,
          Producto,
          $ProductosFilterComposer,
          $ProductosOrderingComposer,
          $ProductosAnnotationComposer,
          $ProductosCreateCompanionBuilder,
          $ProductosUpdateCompanionBuilder,
          (Producto, $ProductosReferences),
          Producto,
          PrefetchHooks Function({
            bool conteosRefs,
            bool preciosRefs,
            bool movimientosRefs,
            bool preciosReferenciaRefs,
            bool pedidoLineasRefs,
            bool llegadaLineasRefs,
          })
        > {
  $ProductosTableManager(_$BaseDatos db, Productos table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ProductosFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ProductosOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ProductosAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> codigoOrigen = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<String> unidad = const Value.absent(),
                Value<String> estado = const Value.absent(),
                Value<String?> fotoRuta = const Value.absent(),
                Value<int> favorito = const Value.absent(),
                Value<int> creadoEn = const Value.absent(),
                Value<String?> estante = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductosCompanion(
                id: id,
                codigoOrigen: codigoOrigen,
                nombre: nombre,
                unidad: unidad,
                estado: estado,
                fotoRuta: fotoRuta,
                favorito: favorito,
                creadoEn: creadoEn,
                estante: estante,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> codigoOrigen = const Value.absent(),
                required String nombre,
                Value<String> unidad = const Value.absent(),
                Value<String> estado = const Value.absent(),
                Value<String?> fotoRuta = const Value.absent(),
                Value<int> favorito = const Value.absent(),
                required int creadoEn,
                Value<String?> estante = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductosCompanion.insert(
                id: id,
                codigoOrigen: codigoOrigen,
                nombre: nombre,
                unidad: unidad,
                estado: estado,
                fotoRuta: fotoRuta,
                favorito: favorito,
                creadoEn: creadoEn,
                estante: estante,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Productos, Producto>(table),
                  $ProductosReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                conteosRefs = false,
                preciosRefs = false,
                movimientosRefs = false,
                preciosReferenciaRefs = false,
                pedidoLineasRefs = false,
                llegadaLineasRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (conteosRefs) db.conteos,
                    if (preciosRefs) db.precios,
                    if (movimientosRefs) db.movimientos,
                    if (preciosReferenciaRefs) db.preciosReferencia,
                    if (pedidoLineasRefs) db.pedidoLineas,
                    if (llegadaLineasRefs) db.llegadaLineas,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (conteosRefs)
                        await $_getPrefetchedDataByColumns<
                          Producto,
                          Productos,
                          Conteo,
                          Conteos
                        >(
                          currentTable: table,
                          referencedTable: $ProductosReferences
                              ._conteosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $ProductosReferences(db, table, p0).conteosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'producto_id',
                          typedResults: items,
                        ),
                      if (preciosRefs)
                        await $_getPrefetchedDataByColumns<
                          Producto,
                          Productos,
                          Precio,
                          Precios
                        >(
                          currentTable: table,
                          referencedTable: $ProductosReferences
                              ._preciosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $ProductosReferences(db, table, p0).preciosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'producto_id',
                          typedResults: items,
                        ),
                      if (movimientosRefs)
                        await $_getPrefetchedDataByColumns<
                          Producto,
                          Productos,
                          Movimiento,
                          Movimientos
                        >(
                          currentTable: table,
                          referencedTable: $ProductosReferences
                              ._movimientosRefsTable(db),
                          managerFromTypedResult: (p0) => $ProductosReferences(
                            db,
                            table,
                            p0,
                          ).movimientosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'producto_id',
                          typedResults: items,
                        ),
                      if (preciosReferenciaRefs)
                        await $_getPrefetchedDataByColumns<
                          Producto,
                          Productos,
                          PreciosReferenciaData,
                          PreciosReferencia
                        >(
                          currentTable: table,
                          referencedTable: $ProductosReferences
                              ._preciosReferenciaRefsTable(db),
                          managerFromTypedResult: (p0) => $ProductosReferences(
                            db,
                            table,
                            p0,
                          ).preciosReferenciaRefs,
                          currentColumn: 'id',
                          referencedColumn: 'producto_id',
                          typedResults: items,
                        ),
                      if (pedidoLineasRefs)
                        await $_getPrefetchedDataByColumns<
                          Producto,
                          Productos,
                          PedidoLinea,
                          PedidoLineas
                        >(
                          currentTable: table,
                          referencedTable: $ProductosReferences
                              ._pedidoLineasRefsTable(db),
                          managerFromTypedResult: (p0) => $ProductosReferences(
                            db,
                            table,
                            p0,
                          ).pedidoLineasRefs,
                          currentColumn: 'id',
                          referencedColumn: 'producto_id',
                          typedResults: items,
                        ),
                      if (llegadaLineasRefs)
                        await $_getPrefetchedDataByColumns<
                          Producto,
                          Productos,
                          LlegadaLinea,
                          LlegadaLineas
                        >(
                          currentTable: table,
                          referencedTable: $ProductosReferences
                              ._llegadaLineasRefsTable(db),
                          managerFromTypedResult: (p0) => $ProductosReferences(
                            db,
                            table,
                            p0,
                          ).llegadaLineasRefs,
                          currentColumn: 'id',
                          referencedColumn: 'producto_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $ProductosProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      Productos,
      Producto,
      $ProductosFilterComposer,
      $ProductosOrderingComposer,
      $ProductosAnnotationComposer,
      $ProductosCreateCompanionBuilder,
      $ProductosUpdateCompanionBuilder,
      (Producto, $ProductosReferences),
      Producto,
      PrefetchHooks Function({
        bool conteosRefs,
        bool preciosRefs,
        bool movimientosRefs,
        bool preciosReferenciaRefs,
        bool pedidoLineasRefs,
        bool llegadaLineasRefs,
      })
    >;
typedef $ConteosCreateCompanionBuilder = ConteosCompanion Function({
  required String id,
  required String productoId,
  required int cantidad,
  required int fecha,
  required String usuario,
  Value<String?> nota,
  required int creadoEn,
  Value<int> rowid,
});
typedef $ConteosUpdateCompanionBuilder = ConteosCompanion Function({
  Value<String> id,
  Value<String> productoId,
  Value<int> cantidad,
  Value<int> fecha,
  Value<String> usuario,
  Value<String?> nota,
  Value<int> creadoEn,
  Value<int> rowid,
});

final class $ConteosReferences
    extends BaseReferences<_$BaseDatos, Conteos, Conteo> {
  $ConteosReferences(super.$_db, super.$_table, super.$_typedResult);

  static Productos _productoIdTable(_$BaseDatos db) =>
      db.productos.createAlias('conteos__producto_id__productos__id');

  $ProductosProcessedTableManager get productoId {
    final $_column = $_itemColumn<String>('producto_id')!;

    final manager = $ProductosTableManager(
      $_db,
      $_db.productos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $ConteosFilterComposer extends Composer<_$BaseDatos, Conteos> {
  $ConteosFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cantidad => $composableBuilder(
    column: $table.cantidad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get usuario => $composableBuilder(
    column: $table.usuario,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  $ProductosFilterComposer get productoId {
    final $ProductosFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productoId,
      referencedTable: $db.productos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProductosFilterComposer(
            $db: $db,
            $table: $db.productos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $ConteosOrderingComposer extends Composer<_$BaseDatos, Conteos> {
  $ConteosOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cantidad => $composableBuilder(
    column: $table.cantidad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get usuario => $composableBuilder(
    column: $table.usuario,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  $ProductosOrderingComposer get productoId {
    final $ProductosOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productoId,
      referencedTable: $db.productos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProductosOrderingComposer(
            $db: $db,
            $table: $db.productos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $ConteosAnnotationComposer extends Composer<_$BaseDatos, Conteos> {
  $ConteosAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get cantidad =>
      $composableBuilder(column: $table.cantidad, builder: (column) => column);

  GeneratedColumn<int> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  GeneratedColumn<String> get usuario =>
      $composableBuilder(column: $table.usuario, builder: (column) => column);

  GeneratedColumn<String> get nota =>
      $composableBuilder(column: $table.nota, builder: (column) => column);

  GeneratedColumn<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  $ProductosAnnotationComposer get productoId {
    final $ProductosAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productoId,
      referencedTable: $db.productos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProductosAnnotationComposer(
            $db: $db,
            $table: $db.productos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $ConteosTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          Conteos,
          Conteo,
          $ConteosFilterComposer,
          $ConteosOrderingComposer,
          $ConteosAnnotationComposer,
          $ConteosCreateCompanionBuilder,
          $ConteosUpdateCompanionBuilder,
          (Conteo, $ConteosReferences),
          Conteo,
          PrefetchHooks Function({bool productoId})
        > {
  $ConteosTableManager(_$BaseDatos db, Conteos table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ConteosFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ConteosOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ConteosAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> productoId = const Value.absent(),
                Value<int> cantidad = const Value.absent(),
                Value<int> fecha = const Value.absent(),
                Value<String> usuario = const Value.absent(),
                Value<String?> nota = const Value.absent(),
                Value<int> creadoEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConteosCompanion(
                id: id,
                productoId: productoId,
                cantidad: cantidad,
                fecha: fecha,
                usuario: usuario,
                nota: nota,
                creadoEn: creadoEn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String productoId,
                required int cantidad,
                required int fecha,
                required String usuario,
                Value<String?> nota = const Value.absent(),
                required int creadoEn,
                Value<int> rowid = const Value.absent(),
              }) => ConteosCompanion.insert(
                id: id,
                productoId: productoId,
                cantidad: cantidad,
                fecha: fecha,
                usuario: usuario,
                nota: nota,
                creadoEn: creadoEn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Conteos, Conteo>(table),
                  $ConteosReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({productoId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (productoId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.productoId,
                        referencedTable: $ConteosReferences._productoIdTable(
                          db,
                        ),
                        referencedColumn: $ConteosReferences
                            ._productoIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $ConteosProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      Conteos,
      Conteo,
      $ConteosFilterComposer,
      $ConteosOrderingComposer,
      $ConteosAnnotationComposer,
      $ConteosCreateCompanionBuilder,
      $ConteosUpdateCompanionBuilder,
      (Conteo, $ConteosReferences),
      Conteo,
      PrefetchHooks Function({bool productoId})
    >;
typedef $CuentasCreateCompanionBuilder = CuentasCompanion Function({
  required String id,
  required String nombre,
  required String tipo,
  required int creadoEn,
  Value<int> rowid,
});
typedef $CuentasUpdateCompanionBuilder = CuentasCompanion Function({
  Value<String> id,
  Value<String> nombre,
  Value<String> tipo,
  Value<int> creadoEn,
  Value<int> rowid,
});

final class $CuentasReferences
    extends BaseReferences<_$BaseDatos, Cuentas, Cuenta> {
  $CuentasReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<Movimientos, List<Movimiento>>
  _movimientosRefsTable(_$BaseDatos db) => MultiTypedResultKey.fromTable(
    db.movimientos,
    aliasName: 'cuentas__id__movimientos__cuenta_id',
  );

  $MovimientosProcessedTableManager get movimientosRefs {
    final manager = $MovimientosTableManager(
      $_db,
      $_db.movimientos,
    ).filter((f) => f.cuentaId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_movimientosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<PlataCajon, List<PlataCajonData>>
  _plataCajonRefsTable(_$BaseDatos db) => MultiTypedResultKey.fromTable(
    db.plataCajon,
    aliasName: 'cuentas__id__plata_cajon__cuenta_id',
  );

  $PlataCajonProcessedTableManager get plataCajonRefs {
    final manager = $PlataCajonTableManager(
      $_db,
      $_db.plataCajon,
    ).filter((f) => f.cuentaId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_plataCajonRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $CuentasFilterComposer extends Composer<_$BaseDatos, Cuentas> {
  $CuentasFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> movimientosRefs(
    Expression<bool> Function($MovimientosFilterComposer f) f,
  ) {
    final $MovimientosFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.cuentaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MovimientosFilterComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> plataCajonRefs(
    Expression<bool> Function($PlataCajonFilterComposer f) f,
  ) {
    final $PlataCajonFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.plataCajon,
      getReferencedColumn: (t) => t.cuentaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PlataCajonFilterComposer(
            $db: $db,
            $table: $db.plataCajon,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $CuentasOrderingComposer extends Composer<_$BaseDatos, Cuentas> {
  $CuentasOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $CuentasAnnotationComposer extends Composer<_$BaseDatos, Cuentas> {
  $CuentasAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  Expression<T> movimientosRefs<T extends Object>(
    Expression<T> Function($MovimientosAnnotationComposer a) f,
  ) {
    final $MovimientosAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.cuentaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MovimientosAnnotationComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> plataCajonRefs<T extends Object>(
    Expression<T> Function($PlataCajonAnnotationComposer a) f,
  ) {
    final $PlataCajonAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.plataCajon,
      getReferencedColumn: (t) => t.cuentaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PlataCajonAnnotationComposer(
            $db: $db,
            $table: $db.plataCajon,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $CuentasTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          Cuentas,
          Cuenta,
          $CuentasFilterComposer,
          $CuentasOrderingComposer,
          $CuentasAnnotationComposer,
          $CuentasCreateCompanionBuilder,
          $CuentasUpdateCompanionBuilder,
          (Cuenta, $CuentasReferences),
          Cuenta,
          PrefetchHooks Function({bool movimientosRefs, bool plataCajonRefs})
        > {
  $CuentasTableManager(_$BaseDatos db, Cuentas table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $CuentasFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $CuentasOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $CuentasAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<String> tipo = const Value.absent(),
                Value<int> creadoEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CuentasCompanion(
                id: id,
                nombre: nombre,
                tipo: tipo,
                creadoEn: creadoEn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String nombre,
                required String tipo,
                required int creadoEn,
                Value<int> rowid = const Value.absent(),
              }) => CuentasCompanion.insert(
                id: id,
                nombre: nombre,
                tipo: tipo,
                creadoEn: creadoEn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Cuentas, Cuenta>(table),
                  $CuentasReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({movimientosRefs = false, plataCajonRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (movimientosRefs) db.movimientos,
                    if (plataCajonRefs) db.plataCajon,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (movimientosRefs)
                        await $_getPrefetchedDataByColumns<
                          Cuenta,
                          Cuentas,
                          Movimiento,
                          Movimientos
                        >(
                          currentTable: table,
                          referencedTable: $CuentasReferences
                              ._movimientosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $CuentasReferences(db, table, p0).movimientosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'cuenta_id',
                          typedResults: items,
                        ),
                      if (plataCajonRefs)
                        await $_getPrefetchedDataByColumns<
                          Cuenta,
                          Cuentas,
                          PlataCajonData,
                          PlataCajon
                        >(
                          currentTable: table,
                          referencedTable: $CuentasReferences
                              ._plataCajonRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $CuentasReferences(db, table, p0).plataCajonRefs,
                          currentColumn: 'id',
                          referencedColumn: 'cuenta_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $CuentasProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      Cuentas,
      Cuenta,
      $CuentasFilterComposer,
      $CuentasOrderingComposer,
      $CuentasAnnotationComposer,
      $CuentasCreateCompanionBuilder,
      $CuentasUpdateCompanionBuilder,
      (Cuenta, $CuentasReferences),
      Cuenta,
      PrefetchHooks Function({bool movimientosRefs, bool plataCajonRefs})
    >;
typedef $PreciosCreateCompanionBuilder = PreciosCompanion Function({
  required String id,
  required String productoId,
  required String tipo,
  required int centavos,
  required int vigenteDesde,
  required String usuario,
  Value<String?> fuente,
  Value<String?> confianza,
  required int creadoEn,
  Value<int> rowid,
});
typedef $PreciosUpdateCompanionBuilder = PreciosCompanion Function({
  Value<String> id,
  Value<String> productoId,
  Value<String> tipo,
  Value<int> centavos,
  Value<int> vigenteDesde,
  Value<String> usuario,
  Value<String?> fuente,
  Value<String?> confianza,
  Value<int> creadoEn,
  Value<int> rowid,
});

final class $PreciosReferences
    extends BaseReferences<_$BaseDatos, Precios, Precio> {
  $PreciosReferences(super.$_db, super.$_table, super.$_typedResult);

  static Productos _productoIdTable(_$BaseDatos db) =>
      db.productos.createAlias('precios__producto_id__productos__id');

  $ProductosProcessedTableManager get productoId {
    final $_column = $_itemColumn<String>('producto_id')!;

    final manager = $ProductosTableManager(
      $_db,
      $_db.productos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $PreciosFilterComposer extends Composer<_$BaseDatos, Precios> {
  $PreciosFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get centavos => $composableBuilder(
    column: $table.centavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get vigenteDesde => $composableBuilder(
    column: $table.vigenteDesde,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get usuario => $composableBuilder(
    column: $table.usuario,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fuente => $composableBuilder(
    column: $table.fuente,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get confianza => $composableBuilder(
    column: $table.confianza,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  $ProductosFilterComposer get productoId {
    final $ProductosFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productoId,
      referencedTable: $db.productos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProductosFilterComposer(
            $db: $db,
            $table: $db.productos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PreciosOrderingComposer extends Composer<_$BaseDatos, Precios> {
  $PreciosOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get centavos => $composableBuilder(
    column: $table.centavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get vigenteDesde => $composableBuilder(
    column: $table.vigenteDesde,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get usuario => $composableBuilder(
    column: $table.usuario,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fuente => $composableBuilder(
    column: $table.fuente,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get confianza => $composableBuilder(
    column: $table.confianza,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  $ProductosOrderingComposer get productoId {
    final $ProductosOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productoId,
      referencedTable: $db.productos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProductosOrderingComposer(
            $db: $db,
            $table: $db.productos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PreciosAnnotationComposer extends Composer<_$BaseDatos, Precios> {
  $PreciosAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<int> get centavos =>
      $composableBuilder(column: $table.centavos, builder: (column) => column);

  GeneratedColumn<int> get vigenteDesde => $composableBuilder(
    column: $table.vigenteDesde,
    builder: (column) => column,
  );

  GeneratedColumn<String> get usuario =>
      $composableBuilder(column: $table.usuario, builder: (column) => column);

  GeneratedColumn<String> get fuente =>
      $composableBuilder(column: $table.fuente, builder: (column) => column);

  GeneratedColumn<String> get confianza =>
      $composableBuilder(column: $table.confianza, builder: (column) => column);

  GeneratedColumn<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  $ProductosAnnotationComposer get productoId {
    final $ProductosAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productoId,
      referencedTable: $db.productos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProductosAnnotationComposer(
            $db: $db,
            $table: $db.productos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PreciosTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          Precios,
          Precio,
          $PreciosFilterComposer,
          $PreciosOrderingComposer,
          $PreciosAnnotationComposer,
          $PreciosCreateCompanionBuilder,
          $PreciosUpdateCompanionBuilder,
          (Precio, $PreciosReferences),
          Precio,
          PrefetchHooks Function({bool productoId})
        > {
  $PreciosTableManager(_$BaseDatos db, Precios table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PreciosFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PreciosOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PreciosAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> productoId = const Value.absent(),
                Value<String> tipo = const Value.absent(),
                Value<int> centavos = const Value.absent(),
                Value<int> vigenteDesde = const Value.absent(),
                Value<String> usuario = const Value.absent(),
                Value<String?> fuente = const Value.absent(),
                Value<String?> confianza = const Value.absent(),
                Value<int> creadoEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PreciosCompanion(
                id: id,
                productoId: productoId,
                tipo: tipo,
                centavos: centavos,
                vigenteDesde: vigenteDesde,
                usuario: usuario,
                fuente: fuente,
                confianza: confianza,
                creadoEn: creadoEn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String productoId,
                required String tipo,
                required int centavos,
                required int vigenteDesde,
                required String usuario,
                Value<String?> fuente = const Value.absent(),
                Value<String?> confianza = const Value.absent(),
                required int creadoEn,
                Value<int> rowid = const Value.absent(),
              }) => PreciosCompanion.insert(
                id: id,
                productoId: productoId,
                tipo: tipo,
                centavos: centavos,
                vigenteDesde: vigenteDesde,
                usuario: usuario,
                fuente: fuente,
                confianza: confianza,
                creadoEn: creadoEn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Precios, Precio>(table),
                  $PreciosReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({productoId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (productoId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.productoId,
                        referencedTable: $PreciosReferences._productoIdTable(
                          db,
                        ),
                        referencedColumn: $PreciosReferences
                            ._productoIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $PreciosProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      Precios,
      Precio,
      $PreciosFilterComposer,
      $PreciosOrderingComposer,
      $PreciosAnnotationComposer,
      $PreciosCreateCompanionBuilder,
      $PreciosUpdateCompanionBuilder,
      (Precio, $PreciosReferences),
      Precio,
      PrefetchHooks Function({bool productoId})
    >;
typedef $MovimientosCreateCompanionBuilder = MovimientosCompanion Function({
  required String id,
  required String tipo,
  Value<int?> fecha,
  Value<int> revisarFecha,
  required String usuario,
  Value<String?> grupoId,
  Value<String?> productoId,
  Value<String?> cuentaId,
  Value<int?> cantidad,
  Value<int?> precioUnitarioCentavos,
  Value<int?> costoUnitarioCentavos,
  required int montoCentavos,
  Value<String?> anulaId,
  Value<String?> motivo,
  Value<String?> nota,
  required int creadoEn,
  Value<int> rowid,
});
typedef $MovimientosUpdateCompanionBuilder = MovimientosCompanion Function({
  Value<String> id,
  Value<String> tipo,
  Value<int?> fecha,
  Value<int> revisarFecha,
  Value<String> usuario,
  Value<String?> grupoId,
  Value<String?> productoId,
  Value<String?> cuentaId,
  Value<int?> cantidad,
  Value<int?> precioUnitarioCentavos,
  Value<int?> costoUnitarioCentavos,
  Value<int> montoCentavos,
  Value<String?> anulaId,
  Value<String?> motivo,
  Value<String?> nota,
  Value<int> creadoEn,
  Value<int> rowid,
});

final class $MovimientosReferences
    extends BaseReferences<_$BaseDatos, Movimientos, Movimiento> {
  $MovimientosReferences(super.$_db, super.$_table, super.$_typedResult);

  static Productos _productoIdTable(_$BaseDatos db) =>
      db.productos.createAlias('movimientos__producto_id__productos__id');

  $ProductosProcessedTableManager? get productoId {
    final $_column = $_itemColumn<String>('producto_id');
    if ($_column == null) return null;
    final manager = $ProductosTableManager(
      $_db,
      $_db.productos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static Cuentas _cuentaIdTable(_$BaseDatos db) =>
      db.cuentas.createAlias('movimientos__cuenta_id__cuentas__id');

  $CuentasProcessedTableManager? get cuentaId {
    final $_column = $_itemColumn<String>('cuenta_id');
    if ($_column == null) return null;
    final manager = $CuentasTableManager(
      $_db,
      $_db.cuentas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cuentaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static Movimientos _anulaIdTable(_$BaseDatos db) =>
      db.movimientos.createAlias('movimientos__anula_id__movimientos__id');

  $MovimientosProcessedTableManager? get anulaId {
    final $_column = $_itemColumn<String>('anula_id');
    if ($_column == null) return null;
    final manager = $MovimientosTableManager(
      $_db,
      $_db.movimientos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_anulaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<MediosPago, List<MediosPagoData>>
  _mediosPagoRefsTable(_$BaseDatos db) => MultiTypedResultKey.fromTable(
    db.mediosPago,
    aliasName: 'movimientos__id__medios_pago__movimiento_id',
  );

  $MediosPagoProcessedTableManager get mediosPagoRefs {
    final manager = $MediosPagoTableManager(
      $_db,
      $_db.mediosPago,
    ).filter((f) => f.movimientoId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_mediosPagoRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $MovimientosFilterComposer extends Composer<_$BaseDatos, Movimientos> {
  $MovimientosFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revisarFecha => $composableBuilder(
    column: $table.revisarFecha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get usuario => $composableBuilder(
    column: $table.usuario,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get grupoId => $composableBuilder(
    column: $table.grupoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cantidad => $composableBuilder(
    column: $table.cantidad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get precioUnitarioCentavos => $composableBuilder(
    column: $table.precioUnitarioCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get costoUnitarioCentavos => $composableBuilder(
    column: $table.costoUnitarioCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get montoCentavos => $composableBuilder(
    column: $table.montoCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get motivo => $composableBuilder(
    column: $table.motivo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  $ProductosFilterComposer get productoId {
    final $ProductosFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productoId,
      referencedTable: $db.productos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProductosFilterComposer(
            $db: $db,
            $table: $db.productos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $CuentasFilterComposer get cuentaId {
    final $CuentasFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CuentasFilterComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $MovimientosFilterComposer get anulaId {
    final $MovimientosFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anulaId,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MovimientosFilterComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> mediosPagoRefs(
    Expression<bool> Function($MediosPagoFilterComposer f) f,
  ) {
    final $MediosPagoFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mediosPago,
      getReferencedColumn: (t) => t.movimientoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MediosPagoFilterComposer(
            $db: $db,
            $table: $db.mediosPago,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $MovimientosOrderingComposer extends Composer<_$BaseDatos, Movimientos> {
  $MovimientosOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revisarFecha => $composableBuilder(
    column: $table.revisarFecha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get usuario => $composableBuilder(
    column: $table.usuario,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get grupoId => $composableBuilder(
    column: $table.grupoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cantidad => $composableBuilder(
    column: $table.cantidad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get precioUnitarioCentavos => $composableBuilder(
    column: $table.precioUnitarioCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get costoUnitarioCentavos => $composableBuilder(
    column: $table.costoUnitarioCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get montoCentavos => $composableBuilder(
    column: $table.montoCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get motivo => $composableBuilder(
    column: $table.motivo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  $ProductosOrderingComposer get productoId {
    final $ProductosOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productoId,
      referencedTable: $db.productos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProductosOrderingComposer(
            $db: $db,
            $table: $db.productos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $CuentasOrderingComposer get cuentaId {
    final $CuentasOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CuentasOrderingComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $MovimientosOrderingComposer get anulaId {
    final $MovimientosOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anulaId,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MovimientosOrderingComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $MovimientosAnnotationComposer
    extends Composer<_$BaseDatos, Movimientos> {
  $MovimientosAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<int> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  GeneratedColumn<int> get revisarFecha => $composableBuilder(
    column: $table.revisarFecha,
    builder: (column) => column,
  );

  GeneratedColumn<String> get usuario =>
      $composableBuilder(column: $table.usuario, builder: (column) => column);

  GeneratedColumn<String> get grupoId =>
      $composableBuilder(column: $table.grupoId, builder: (column) => column);

  GeneratedColumn<int> get cantidad =>
      $composableBuilder(column: $table.cantidad, builder: (column) => column);

  GeneratedColumn<int> get precioUnitarioCentavos => $composableBuilder(
    column: $table.precioUnitarioCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<int> get costoUnitarioCentavos => $composableBuilder(
    column: $table.costoUnitarioCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<int> get montoCentavos => $composableBuilder(
    column: $table.montoCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<String> get motivo =>
      $composableBuilder(column: $table.motivo, builder: (column) => column);

  GeneratedColumn<String> get nota =>
      $composableBuilder(column: $table.nota, builder: (column) => column);

  GeneratedColumn<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  $ProductosAnnotationComposer get productoId {
    final $ProductosAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productoId,
      referencedTable: $db.productos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProductosAnnotationComposer(
            $db: $db,
            $table: $db.productos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $CuentasAnnotationComposer get cuentaId {
    final $CuentasAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CuentasAnnotationComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $MovimientosAnnotationComposer get anulaId {
    final $MovimientosAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anulaId,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MovimientosAnnotationComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> mediosPagoRefs<T extends Object>(
    Expression<T> Function($MediosPagoAnnotationComposer a) f,
  ) {
    final $MediosPagoAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mediosPago,
      getReferencedColumn: (t) => t.movimientoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MediosPagoAnnotationComposer(
            $db: $db,
            $table: $db.mediosPago,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $MovimientosTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          Movimientos,
          Movimiento,
          $MovimientosFilterComposer,
          $MovimientosOrderingComposer,
          $MovimientosAnnotationComposer,
          $MovimientosCreateCompanionBuilder,
          $MovimientosUpdateCompanionBuilder,
          (Movimiento, $MovimientosReferences),
          Movimiento,
          PrefetchHooks Function({
            bool productoId,
            bool cuentaId,
            bool anulaId,
            bool mediosPagoRefs,
          })
        > {
  $MovimientosTableManager(_$BaseDatos db, Movimientos table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $MovimientosFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $MovimientosOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $MovimientosAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> tipo = const Value.absent(),
                Value<int?> fecha = const Value.absent(),
                Value<int> revisarFecha = const Value.absent(),
                Value<String> usuario = const Value.absent(),
                Value<String?> grupoId = const Value.absent(),
                Value<String?> productoId = const Value.absent(),
                Value<String?> cuentaId = const Value.absent(),
                Value<int?> cantidad = const Value.absent(),
                Value<int?> precioUnitarioCentavos = const Value.absent(),
                Value<int?> costoUnitarioCentavos = const Value.absent(),
                Value<int> montoCentavos = const Value.absent(),
                Value<String?> anulaId = const Value.absent(),
                Value<String?> motivo = const Value.absent(),
                Value<String?> nota = const Value.absent(),
                Value<int> creadoEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MovimientosCompanion(
                id: id,
                tipo: tipo,
                fecha: fecha,
                revisarFecha: revisarFecha,
                usuario: usuario,
                grupoId: grupoId,
                productoId: productoId,
                cuentaId: cuentaId,
                cantidad: cantidad,
                precioUnitarioCentavos: precioUnitarioCentavos,
                costoUnitarioCentavos: costoUnitarioCentavos,
                montoCentavos: montoCentavos,
                anulaId: anulaId,
                motivo: motivo,
                nota: nota,
                creadoEn: creadoEn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String tipo,
                Value<int?> fecha = const Value.absent(),
                Value<int> revisarFecha = const Value.absent(),
                required String usuario,
                Value<String?> grupoId = const Value.absent(),
                Value<String?> productoId = const Value.absent(),
                Value<String?> cuentaId = const Value.absent(),
                Value<int?> cantidad = const Value.absent(),
                Value<int?> precioUnitarioCentavos = const Value.absent(),
                Value<int?> costoUnitarioCentavos = const Value.absent(),
                required int montoCentavos,
                Value<String?> anulaId = const Value.absent(),
                Value<String?> motivo = const Value.absent(),
                Value<String?> nota = const Value.absent(),
                required int creadoEn,
                Value<int> rowid = const Value.absent(),
              }) => MovimientosCompanion.insert(
                id: id,
                tipo: tipo,
                fecha: fecha,
                revisarFecha: revisarFecha,
                usuario: usuario,
                grupoId: grupoId,
                productoId: productoId,
                cuentaId: cuentaId,
                cantidad: cantidad,
                precioUnitarioCentavos: precioUnitarioCentavos,
                costoUnitarioCentavos: costoUnitarioCentavos,
                montoCentavos: montoCentavos,
                anulaId: anulaId,
                motivo: motivo,
                nota: nota,
                creadoEn: creadoEn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Movimientos, Movimiento>(table),
                  $MovimientosReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                productoId = false,
                cuentaId = false,
                anulaId = false,
                mediosPagoRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [if (mediosPagoRefs) db.mediosPago],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (productoId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.productoId,
                            referencedTable: $MovimientosReferences
                                ._productoIdTable(db),
                            referencedColumn: $MovimientosReferences
                                ._productoIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (cuentaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.cuentaId,
                            referencedTable: $MovimientosReferences
                                ._cuentaIdTable(db),
                            referencedColumn: $MovimientosReferences
                                ._cuentaIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (anulaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.anulaId,
                            referencedTable: $MovimientosReferences
                                ._anulaIdTable(db),
                            referencedColumn: $MovimientosReferences
                                ._anulaIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (mediosPagoRefs)
                        await $_getPrefetchedDataByColumns<
                          Movimiento,
                          Movimientos,
                          MediosPagoData,
                          MediosPago
                        >(
                          currentTable: table,
                          referencedTable: $MovimientosReferences
                              ._mediosPagoRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $MovimientosReferences(
                                db,
                                table,
                                p0,
                              ).mediosPagoRefs,
                          currentColumn: 'id',
                          referencedColumn: 'movimiento_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $MovimientosProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      Movimientos,
      Movimiento,
      $MovimientosFilterComposer,
      $MovimientosOrderingComposer,
      $MovimientosAnnotationComposer,
      $MovimientosCreateCompanionBuilder,
      $MovimientosUpdateCompanionBuilder,
      (Movimiento, $MovimientosReferences),
      Movimiento,
      PrefetchHooks Function({
        bool productoId,
        bool cuentaId,
        bool anulaId,
        bool mediosPagoRefs,
      })
    >;
typedef $MediosPagoCreateCompanionBuilder = MediosPagoCompanion Function({
  required String id,
  required String movimientoId,
  required String medio,
  required int creadoEn,
  Value<int> rowid,
});
typedef $MediosPagoUpdateCompanionBuilder = MediosPagoCompanion Function({
  Value<String> id,
  Value<String> movimientoId,
  Value<String> medio,
  Value<int> creadoEn,
  Value<int> rowid,
});

final class $MediosPagoReferences
    extends BaseReferences<_$BaseDatos, MediosPago, MediosPagoData> {
  $MediosPagoReferences(super.$_db, super.$_table, super.$_typedResult);

  static Movimientos _movimientoIdTable(_$BaseDatos db) =>
      db.movimientos.createAlias('medios_pago__movimiento_id__movimientos__id');

  $MovimientosProcessedTableManager get movimientoId {
    final $_column = $_itemColumn<String>('movimiento_id')!;

    final manager = $MovimientosTableManager(
      $_db,
      $_db.movimientos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_movimientoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $MediosPagoFilterComposer extends Composer<_$BaseDatos, MediosPago> {
  $MediosPagoFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get medio => $composableBuilder(
    column: $table.medio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  $MovimientosFilterComposer get movimientoId {
    final $MovimientosFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.movimientoId,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MovimientosFilterComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $MediosPagoOrderingComposer extends Composer<_$BaseDatos, MediosPago> {
  $MediosPagoOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get medio => $composableBuilder(
    column: $table.medio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  $MovimientosOrderingComposer get movimientoId {
    final $MovimientosOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.movimientoId,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MovimientosOrderingComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $MediosPagoAnnotationComposer extends Composer<_$BaseDatos, MediosPago> {
  $MediosPagoAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get medio =>
      $composableBuilder(column: $table.medio, builder: (column) => column);

  GeneratedColumn<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  $MovimientosAnnotationComposer get movimientoId {
    final $MovimientosAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.movimientoId,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MovimientosAnnotationComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $MediosPagoTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          MediosPago,
          MediosPagoData,
          $MediosPagoFilterComposer,
          $MediosPagoOrderingComposer,
          $MediosPagoAnnotationComposer,
          $MediosPagoCreateCompanionBuilder,
          $MediosPagoUpdateCompanionBuilder,
          (MediosPagoData, $MediosPagoReferences),
          MediosPagoData,
          PrefetchHooks Function({bool movimientoId})
        > {
  $MediosPagoTableManager(_$BaseDatos db, MediosPago table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $MediosPagoFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $MediosPagoOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $MediosPagoAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> movimientoId = const Value.absent(),
                Value<String> medio = const Value.absent(),
                Value<int> creadoEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MediosPagoCompanion(
                id: id,
                movimientoId: movimientoId,
                medio: medio,
                creadoEn: creadoEn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String movimientoId,
                required String medio,
                required int creadoEn,
                Value<int> rowid = const Value.absent(),
              }) => MediosPagoCompanion.insert(
                id: id,
                movimientoId: movimientoId,
                medio: medio,
                creadoEn: creadoEn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<MediosPago, MediosPagoData>(table),
                  $MediosPagoReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({movimientoId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (movimientoId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.movimientoId,
                        referencedTable: $MediosPagoReferences
                            ._movimientoIdTable(db),
                        referencedColumn: $MediosPagoReferences
                            ._movimientoIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $MediosPagoProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      MediosPago,
      MediosPagoData,
      $MediosPagoFilterComposer,
      $MediosPagoOrderingComposer,
      $MediosPagoAnnotationComposer,
      $MediosPagoCreateCompanionBuilder,
      $MediosPagoUpdateCompanionBuilder,
      (MediosPagoData, $MediosPagoReferences),
      MediosPagoData,
      PrefetchHooks Function({bool movimientoId})
    >;
typedef $CobroFiadosCreateCompanionBuilder = CobroFiadosCompanion Function({
  required String id,
  required String cobroId,
  required String fiadoId,
  required int montoCentavos,
  required int creadoEn,
  Value<int> rowid,
});
typedef $CobroFiadosUpdateCompanionBuilder = CobroFiadosCompanion Function({
  Value<String> id,
  Value<String> cobroId,
  Value<String> fiadoId,
  Value<int> montoCentavos,
  Value<int> creadoEn,
  Value<int> rowid,
});

final class $CobroFiadosReferences
    extends BaseReferences<_$BaseDatos, CobroFiados, CobroFiado> {
  $CobroFiadosReferences(super.$_db, super.$_table, super.$_typedResult);

  static Movimientos _cobroIdTable(_$BaseDatos db) =>
      db.movimientos.createAlias('cobro_fiados__cobro_id__movimientos__id');

  $MovimientosProcessedTableManager get cobroId {
    final $_column = $_itemColumn<String>('cobro_id')!;

    final manager = $MovimientosTableManager(
      $_db,
      $_db.movimientos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cobroIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static Movimientos _fiadoIdTable(_$BaseDatos db) =>
      db.movimientos.createAlias('cobro_fiados__fiado_id__movimientos__id');

  $MovimientosProcessedTableManager get fiadoId {
    final $_column = $_itemColumn<String>('fiado_id')!;

    final manager = $MovimientosTableManager(
      $_db,
      $_db.movimientos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_fiadoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $CobroFiadosFilterComposer extends Composer<_$BaseDatos, CobroFiados> {
  $CobroFiadosFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get montoCentavos => $composableBuilder(
    column: $table.montoCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  $MovimientosFilterComposer get cobroId {
    final $MovimientosFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cobroId,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MovimientosFilterComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $MovimientosFilterComposer get fiadoId {
    final $MovimientosFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fiadoId,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MovimientosFilterComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $CobroFiadosOrderingComposer extends Composer<_$BaseDatos, CobroFiados> {
  $CobroFiadosOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get montoCentavos => $composableBuilder(
    column: $table.montoCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  $MovimientosOrderingComposer get cobroId {
    final $MovimientosOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cobroId,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MovimientosOrderingComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $MovimientosOrderingComposer get fiadoId {
    final $MovimientosOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fiadoId,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MovimientosOrderingComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $CobroFiadosAnnotationComposer
    extends Composer<_$BaseDatos, CobroFiados> {
  $CobroFiadosAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get montoCentavos => $composableBuilder(
    column: $table.montoCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  $MovimientosAnnotationComposer get cobroId {
    final $MovimientosAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cobroId,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MovimientosAnnotationComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $MovimientosAnnotationComposer get fiadoId {
    final $MovimientosAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fiadoId,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $MovimientosAnnotationComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $CobroFiadosTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          CobroFiados,
          CobroFiado,
          $CobroFiadosFilterComposer,
          $CobroFiadosOrderingComposer,
          $CobroFiadosAnnotationComposer,
          $CobroFiadosCreateCompanionBuilder,
          $CobroFiadosUpdateCompanionBuilder,
          (CobroFiado, $CobroFiadosReferences),
          CobroFiado,
          PrefetchHooks Function({bool cobroId, bool fiadoId})
        > {
  $CobroFiadosTableManager(_$BaseDatos db, CobroFiados table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $CobroFiadosFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $CobroFiadosOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $CobroFiadosAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> cobroId = const Value.absent(),
                Value<String> fiadoId = const Value.absent(),
                Value<int> montoCentavos = const Value.absent(),
                Value<int> creadoEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CobroFiadosCompanion(
                id: id,
                cobroId: cobroId,
                fiadoId: fiadoId,
                montoCentavos: montoCentavos,
                creadoEn: creadoEn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String cobroId,
                required String fiadoId,
                required int montoCentavos,
                required int creadoEn,
                Value<int> rowid = const Value.absent(),
              }) => CobroFiadosCompanion.insert(
                id: id,
                cobroId: cobroId,
                fiadoId: fiadoId,
                montoCentavos: montoCentavos,
                creadoEn: creadoEn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<CobroFiados, CobroFiado>(table),
                  $CobroFiadosReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({cobroId = false, fiadoId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (cobroId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.cobroId,
                        referencedTable: $CobroFiadosReferences._cobroIdTable(
                          db,
                        ),
                        referencedColumn: $CobroFiadosReferences
                            ._cobroIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (fiadoId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.fiadoId,
                        referencedTable: $CobroFiadosReferences._fiadoIdTable(
                          db,
                        ),
                        referencedColumn: $CobroFiadosReferences
                            ._fiadoIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $CobroFiadosProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      CobroFiados,
      CobroFiado,
      $CobroFiadosFilterComposer,
      $CobroFiadosOrderingComposer,
      $CobroFiadosAnnotationComposer,
      $CobroFiadosCreateCompanionBuilder,
      $CobroFiadosUpdateCompanionBuilder,
      (CobroFiado, $CobroFiadosReferences),
      CobroFiado,
      PrefetchHooks Function({bool cobroId, bool fiadoId})
    >;
typedef $AjustesCreateCompanionBuilder = AjustesCompanion Function({
  required String clave,
  required int valor,
  Value<int> rowid,
});
typedef $AjustesUpdateCompanionBuilder = AjustesCompanion Function({
  Value<String> clave,
  Value<int> valor,
  Value<int> rowid,
});

class $AjustesFilterComposer extends Composer<_$BaseDatos, Ajustes> {
  $AjustesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get clave => $composableBuilder(
    column: $table.clave,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnFilters(column),
  );
}

class $AjustesOrderingComposer extends Composer<_$BaseDatos, Ajustes> {
  $AjustesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get clave => $composableBuilder(
    column: $table.clave,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnOrderings(column),
  );
}

class $AjustesAnnotationComposer extends Composer<_$BaseDatos, Ajustes> {
  $AjustesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get clave =>
      $composableBuilder(column: $table.clave, builder: (column) => column);

  GeneratedColumn<int> get valor =>
      $composableBuilder(column: $table.valor, builder: (column) => column);
}

class $AjustesTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          Ajustes,
          Ajuste,
          $AjustesFilterComposer,
          $AjustesOrderingComposer,
          $AjustesAnnotationComposer,
          $AjustesCreateCompanionBuilder,
          $AjustesUpdateCompanionBuilder,
          (Ajuste, BaseReferences<_$BaseDatos, Ajustes, Ajuste>),
          Ajuste,
          PrefetchHooks Function()
        > {
  $AjustesTableManager(_$BaseDatos db, Ajustes table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AjustesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AjustesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AjustesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> clave = const Value.absent(),
            Value<int> valor = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => AjustesCompanion(clave: clave, valor: valor, rowid: rowid),
          createCompanionCallback:
              ({
                required String clave,
                required int valor,
                Value<int> rowid = const Value.absent(),
              }) => AjustesCompanion.insert(
                clave: clave,
                valor: valor,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Ajustes, Ajuste>(table),
                  BaseReferences<_$BaseDatos, Ajustes, Ajuste>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $AjustesProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      Ajustes,
      Ajuste,
      $AjustesFilterComposer,
      $AjustesOrderingComposer,
      $AjustesAnnotationComposer,
      $AjustesCreateCompanionBuilder,
      $AjustesUpdateCompanionBuilder,
      (Ajuste, BaseReferences<_$BaseDatos, Ajustes, Ajuste>),
      Ajuste,
      PrefetchHooks Function()
    >;
typedef $ConteosCajaCreateCompanionBuilder = ConteosCajaCompanion Function({
  required String id,
  required int centavos,
  required int fecha,
  required String usuario,
  Value<String?> nota,
  required int creadoEn,
  Value<String?> momento,
  Value<int> rowid,
});
typedef $ConteosCajaUpdateCompanionBuilder = ConteosCajaCompanion Function({
  Value<String> id,
  Value<int> centavos,
  Value<int> fecha,
  Value<String> usuario,
  Value<String?> nota,
  Value<int> creadoEn,
  Value<String?> momento,
  Value<int> rowid,
});

final class $ConteosCajaReferences
    extends BaseReferences<_$BaseDatos, ConteosCaja, ConteosCajaData> {
  $ConteosCajaReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<ConteoBilletes, List<ConteoBillete>>
  _conteoBilletesRefsTable(_$BaseDatos db) => MultiTypedResultKey.fromTable(
    db.conteoBilletes,
    aliasName: 'conteos_caja__id__conteo_billetes__conteo_id',
  );

  $ConteoBilletesProcessedTableManager get conteoBilletesRefs {
    final manager = $ConteoBilletesTableManager(
      $_db,
      $_db.conteoBilletes,
    ).filter((f) => f.conteoId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_conteoBilletesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $ConteosCajaFilterComposer extends Composer<_$BaseDatos, ConteosCaja> {
  $ConteosCajaFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get centavos => $composableBuilder(
    column: $table.centavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get usuario => $composableBuilder(
    column: $table.usuario,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get momento => $composableBuilder(
    column: $table.momento,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> conteoBilletesRefs(
    Expression<bool> Function($ConteoBilletesFilterComposer f) f,
  ) {
    final $ConteoBilletesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.conteoBilletes,
      getReferencedColumn: (t) => t.conteoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ConteoBilletesFilterComposer(
            $db: $db,
            $table: $db.conteoBilletes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $ConteosCajaOrderingComposer extends Composer<_$BaseDatos, ConteosCaja> {
  $ConteosCajaOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get centavos => $composableBuilder(
    column: $table.centavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get usuario => $composableBuilder(
    column: $table.usuario,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get momento => $composableBuilder(
    column: $table.momento,
    builder: (column) => ColumnOrderings(column),
  );
}

class $ConteosCajaAnnotationComposer
    extends Composer<_$BaseDatos, ConteosCaja> {
  $ConteosCajaAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get centavos =>
      $composableBuilder(column: $table.centavos, builder: (column) => column);

  GeneratedColumn<int> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  GeneratedColumn<String> get usuario =>
      $composableBuilder(column: $table.usuario, builder: (column) => column);

  GeneratedColumn<String> get nota =>
      $composableBuilder(column: $table.nota, builder: (column) => column);

  GeneratedColumn<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<String> get momento =>
      $composableBuilder(column: $table.momento, builder: (column) => column);

  Expression<T> conteoBilletesRefs<T extends Object>(
    Expression<T> Function($ConteoBilletesAnnotationComposer a) f,
  ) {
    final $ConteoBilletesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.conteoBilletes,
      getReferencedColumn: (t) => t.conteoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ConteoBilletesAnnotationComposer(
            $db: $db,
            $table: $db.conteoBilletes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $ConteosCajaTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          ConteosCaja,
          ConteosCajaData,
          $ConteosCajaFilterComposer,
          $ConteosCajaOrderingComposer,
          $ConteosCajaAnnotationComposer,
          $ConteosCajaCreateCompanionBuilder,
          $ConteosCajaUpdateCompanionBuilder,
          (ConteosCajaData, $ConteosCajaReferences),
          ConteosCajaData,
          PrefetchHooks Function({bool conteoBilletesRefs})
        > {
  $ConteosCajaTableManager(_$BaseDatos db, ConteosCaja table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ConteosCajaFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ConteosCajaOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ConteosCajaAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> centavos = const Value.absent(),
                Value<int> fecha = const Value.absent(),
                Value<String> usuario = const Value.absent(),
                Value<String?> nota = const Value.absent(),
                Value<int> creadoEn = const Value.absent(),
                Value<String?> momento = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConteosCajaCompanion(
                id: id,
                centavos: centavos,
                fecha: fecha,
                usuario: usuario,
                nota: nota,
                creadoEn: creadoEn,
                momento: momento,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int centavos,
                required int fecha,
                required String usuario,
                Value<String?> nota = const Value.absent(),
                required int creadoEn,
                Value<String?> momento = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConteosCajaCompanion.insert(
                id: id,
                centavos: centavos,
                fecha: fecha,
                usuario: usuario,
                nota: nota,
                creadoEn: creadoEn,
                momento: momento,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<ConteosCaja, ConteosCajaData>(table),
                  $ConteosCajaReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({conteoBilletesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (conteoBilletesRefs) db.conteoBilletes,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (conteoBilletesRefs)
                    await $_getPrefetchedDataByColumns<
                      ConteosCajaData,
                      ConteosCaja,
                      ConteoBillete,
                      ConteoBilletes
                    >(
                      currentTable: table,
                      referencedTable: $ConteosCajaReferences
                          ._conteoBilletesRefsTable(db),
                      managerFromTypedResult: (p0) => $ConteosCajaReferences(
                        db,
                        table,
                        p0,
                      ).conteoBilletesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'conteo_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $ConteosCajaProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      ConteosCaja,
      ConteosCajaData,
      $ConteosCajaFilterComposer,
      $ConteosCajaOrderingComposer,
      $ConteosCajaAnnotationComposer,
      $ConteosCajaCreateCompanionBuilder,
      $ConteosCajaUpdateCompanionBuilder,
      (ConteosCajaData, $ConteosCajaReferences),
      ConteosCajaData,
      PrefetchHooks Function({bool conteoBilletesRefs})
    >;
typedef $ConteoBilletesCreateCompanionBuilder =
    ConteoBilletesCompanion Function({
      required String id,
      required String conteoId,
      required int denominacionCentavos,
      required int cantidad,
      required int creadoEn,
      Value<int> rowid,
    });
typedef $ConteoBilletesUpdateCompanionBuilder =
    ConteoBilletesCompanion Function({
      Value<String> id,
      Value<String> conteoId,
      Value<int> denominacionCentavos,
      Value<int> cantidad,
      Value<int> creadoEn,
      Value<int> rowid,
    });

final class $ConteoBilletesReferences
    extends BaseReferences<_$BaseDatos, ConteoBilletes, ConteoBillete> {
  $ConteoBilletesReferences(super.$_db, super.$_table, super.$_typedResult);

  static ConteosCaja _conteoIdTable(_$BaseDatos db) => db.conteosCaja
      .createAlias('conteo_billetes__conteo_id__conteos_caja__id');

  $ConteosCajaProcessedTableManager get conteoId {
    final $_column = $_itemColumn<String>('conteo_id')!;

    final manager = $ConteosCajaTableManager(
      $_db,
      $_db.conteosCaja,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_conteoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $ConteoBilletesFilterComposer
    extends Composer<_$BaseDatos, ConteoBilletes> {
  $ConteoBilletesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get denominacionCentavos => $composableBuilder(
    column: $table.denominacionCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cantidad => $composableBuilder(
    column: $table.cantidad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  $ConteosCajaFilterComposer get conteoId {
    final $ConteosCajaFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.conteoId,
      referencedTable: $db.conteosCaja,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ConteosCajaFilterComposer(
            $db: $db,
            $table: $db.conteosCaja,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $ConteoBilletesOrderingComposer
    extends Composer<_$BaseDatos, ConteoBilletes> {
  $ConteoBilletesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get denominacionCentavos => $composableBuilder(
    column: $table.denominacionCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cantidad => $composableBuilder(
    column: $table.cantidad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  $ConteosCajaOrderingComposer get conteoId {
    final $ConteosCajaOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.conteoId,
      referencedTable: $db.conteosCaja,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ConteosCajaOrderingComposer(
            $db: $db,
            $table: $db.conteosCaja,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $ConteoBilletesAnnotationComposer
    extends Composer<_$BaseDatos, ConteoBilletes> {
  $ConteoBilletesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get denominacionCentavos => $composableBuilder(
    column: $table.denominacionCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<int> get cantidad =>
      $composableBuilder(column: $table.cantidad, builder: (column) => column);

  GeneratedColumn<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  $ConteosCajaAnnotationComposer get conteoId {
    final $ConteosCajaAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.conteoId,
      referencedTable: $db.conteosCaja,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ConteosCajaAnnotationComposer(
            $db: $db,
            $table: $db.conteosCaja,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $ConteoBilletesTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          ConteoBilletes,
          ConteoBillete,
          $ConteoBilletesFilterComposer,
          $ConteoBilletesOrderingComposer,
          $ConteoBilletesAnnotationComposer,
          $ConteoBilletesCreateCompanionBuilder,
          $ConteoBilletesUpdateCompanionBuilder,
          (ConteoBillete, $ConteoBilletesReferences),
          ConteoBillete,
          PrefetchHooks Function({bool conteoId})
        > {
  $ConteoBilletesTableManager(_$BaseDatos db, ConteoBilletes table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ConteoBilletesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ConteoBilletesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ConteoBilletesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> conteoId = const Value.absent(),
                Value<int> denominacionCentavos = const Value.absent(),
                Value<int> cantidad = const Value.absent(),
                Value<int> creadoEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConteoBilletesCompanion(
                id: id,
                conteoId: conteoId,
                denominacionCentavos: denominacionCentavos,
                cantidad: cantidad,
                creadoEn: creadoEn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String conteoId,
                required int denominacionCentavos,
                required int cantidad,
                required int creadoEn,
                Value<int> rowid = const Value.absent(),
              }) => ConteoBilletesCompanion.insert(
                id: id,
                conteoId: conteoId,
                denominacionCentavos: denominacionCentavos,
                cantidad: cantidad,
                creadoEn: creadoEn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<ConteoBilletes, ConteoBillete>(table),
                  $ConteoBilletesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({conteoId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (conteoId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.conteoId,
                        referencedTable: $ConteoBilletesReferences
                            ._conteoIdTable(db),
                        referencedColumn: $ConteoBilletesReferences
                            ._conteoIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $ConteoBilletesProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      ConteoBilletes,
      ConteoBillete,
      $ConteoBilletesFilterComposer,
      $ConteoBilletesOrderingComposer,
      $ConteoBilletesAnnotationComposer,
      $ConteoBilletesCreateCompanionBuilder,
      $ConteoBilletesUpdateCompanionBuilder,
      (ConteoBillete, $ConteoBilletesReferences),
      ConteoBillete,
      PrefetchHooks Function({bool conteoId})
    >;
typedef $PagosVentaCreateCompanionBuilder = PagosVentaCompanion Function({
  required String id,
  required String grupoId,
  required int recibidoCentavos,
  required int creadoEn,
  Value<int> rowid,
});
typedef $PagosVentaUpdateCompanionBuilder = PagosVentaCompanion Function({
  Value<String> id,
  Value<String> grupoId,
  Value<int> recibidoCentavos,
  Value<int> creadoEn,
  Value<int> rowid,
});

class $PagosVentaFilterComposer extends Composer<_$BaseDatos, PagosVenta> {
  $PagosVentaFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get grupoId => $composableBuilder(
    column: $table.grupoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recibidoCentavos => $composableBuilder(
    column: $table.recibidoCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );
}

class $PagosVentaOrderingComposer extends Composer<_$BaseDatos, PagosVenta> {
  $PagosVentaOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get grupoId => $composableBuilder(
    column: $table.grupoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recibidoCentavos => $composableBuilder(
    column: $table.recibidoCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $PagosVentaAnnotationComposer extends Composer<_$BaseDatos, PagosVenta> {
  $PagosVentaAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get grupoId =>
      $composableBuilder(column: $table.grupoId, builder: (column) => column);

  GeneratedColumn<int> get recibidoCentavos => $composableBuilder(
    column: $table.recibidoCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);
}

class $PagosVentaTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          PagosVenta,
          PagosVentaData,
          $PagosVentaFilterComposer,
          $PagosVentaOrderingComposer,
          $PagosVentaAnnotationComposer,
          $PagosVentaCreateCompanionBuilder,
          $PagosVentaUpdateCompanionBuilder,
          (
            PagosVentaData,
            BaseReferences<_$BaseDatos, PagosVenta, PagosVentaData>,
          ),
          PagosVentaData,
          PrefetchHooks Function()
        > {
  $PagosVentaTableManager(_$BaseDatos db, PagosVenta table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PagosVentaFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PagosVentaOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PagosVentaAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> grupoId = const Value.absent(),
                Value<int> recibidoCentavos = const Value.absent(),
                Value<int> creadoEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PagosVentaCompanion(
                id: id,
                grupoId: grupoId,
                recibidoCentavos: recibidoCentavos,
                creadoEn: creadoEn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String grupoId,
                required int recibidoCentavos,
                required int creadoEn,
                Value<int> rowid = const Value.absent(),
              }) => PagosVentaCompanion.insert(
                id: id,
                grupoId: grupoId,
                recibidoCentavos: recibidoCentavos,
                creadoEn: creadoEn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<PagosVenta, PagosVentaData>(table),
                  BaseReferences<_$BaseDatos, PagosVenta, PagosVentaData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $PagosVentaProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      PagosVenta,
      PagosVentaData,
      $PagosVentaFilterComposer,
      $PagosVentaOrderingComposer,
      $PagosVentaAnnotationComposer,
      $PagosVentaCreateCompanionBuilder,
      $PagosVentaUpdateCompanionBuilder,
      (PagosVentaData, BaseReferences<_$BaseDatos, PagosVenta, PagosVentaData>),
      PagosVentaData,
      PrefetchHooks Function()
    >;
typedef $PreciosReferenciaCreateCompanionBuilder =
    PreciosReferenciaCompanion Function({
      required String id,
      required String productoId,
      required int centavos,
      required String lugarTipo,
      Value<String?> lugar,
      Value<String?> ciudad,
      Value<int?> fecha,
      Value<String?> link,
      required int creadoEn,
      Value<int> rowid,
    });
typedef $PreciosReferenciaUpdateCompanionBuilder =
    PreciosReferenciaCompanion Function({
      Value<String> id,
      Value<String> productoId,
      Value<int> centavos,
      Value<String> lugarTipo,
      Value<String?> lugar,
      Value<String?> ciudad,
      Value<int?> fecha,
      Value<String?> link,
      Value<int> creadoEn,
      Value<int> rowid,
    });

final class $PreciosReferenciaReferences
    extends
        BaseReferences<_$BaseDatos, PreciosReferencia, PreciosReferenciaData> {
  $PreciosReferenciaReferences(super.$_db, super.$_table, super.$_typedResult);

  static Productos _productoIdTable(_$BaseDatos db) => db.productos.createAlias(
    'precios_referencia__producto_id__productos__id',
  );

  $ProductosProcessedTableManager get productoId {
    final $_column = $_itemColumn<String>('producto_id')!;

    final manager = $ProductosTableManager(
      $_db,
      $_db.productos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $PreciosReferenciaFilterComposer
    extends Composer<_$BaseDatos, PreciosReferencia> {
  $PreciosReferenciaFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get centavos => $composableBuilder(
    column: $table.centavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lugarTipo => $composableBuilder(
    column: $table.lugarTipo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lugar => $composableBuilder(
    column: $table.lugar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ciudad => $composableBuilder(
    column: $table.ciudad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get link => $composableBuilder(
    column: $table.link,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  $ProductosFilterComposer get productoId {
    final $ProductosFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productoId,
      referencedTable: $db.productos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProductosFilterComposer(
            $db: $db,
            $table: $db.productos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PreciosReferenciaOrderingComposer
    extends Composer<_$BaseDatos, PreciosReferencia> {
  $PreciosReferenciaOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get centavos => $composableBuilder(
    column: $table.centavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lugarTipo => $composableBuilder(
    column: $table.lugarTipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lugar => $composableBuilder(
    column: $table.lugar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ciudad => $composableBuilder(
    column: $table.ciudad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get link => $composableBuilder(
    column: $table.link,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  $ProductosOrderingComposer get productoId {
    final $ProductosOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productoId,
      referencedTable: $db.productos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProductosOrderingComposer(
            $db: $db,
            $table: $db.productos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PreciosReferenciaAnnotationComposer
    extends Composer<_$BaseDatos, PreciosReferencia> {
  $PreciosReferenciaAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get centavos =>
      $composableBuilder(column: $table.centavos, builder: (column) => column);

  GeneratedColumn<String> get lugarTipo =>
      $composableBuilder(column: $table.lugarTipo, builder: (column) => column);

  GeneratedColumn<String> get lugar =>
      $composableBuilder(column: $table.lugar, builder: (column) => column);

  GeneratedColumn<String> get ciudad =>
      $composableBuilder(column: $table.ciudad, builder: (column) => column);

  GeneratedColumn<int> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  GeneratedColumn<String> get link =>
      $composableBuilder(column: $table.link, builder: (column) => column);

  GeneratedColumn<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  $ProductosAnnotationComposer get productoId {
    final $ProductosAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productoId,
      referencedTable: $db.productos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProductosAnnotationComposer(
            $db: $db,
            $table: $db.productos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PreciosReferenciaTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          PreciosReferencia,
          PreciosReferenciaData,
          $PreciosReferenciaFilterComposer,
          $PreciosReferenciaOrderingComposer,
          $PreciosReferenciaAnnotationComposer,
          $PreciosReferenciaCreateCompanionBuilder,
          $PreciosReferenciaUpdateCompanionBuilder,
          (PreciosReferenciaData, $PreciosReferenciaReferences),
          PreciosReferenciaData,
          PrefetchHooks Function({bool productoId})
        > {
  $PreciosReferenciaTableManager(_$BaseDatos db, PreciosReferencia table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PreciosReferenciaFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PreciosReferenciaOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PreciosReferenciaAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> productoId = const Value.absent(),
                Value<int> centavos = const Value.absent(),
                Value<String> lugarTipo = const Value.absent(),
                Value<String?> lugar = const Value.absent(),
                Value<String?> ciudad = const Value.absent(),
                Value<int?> fecha = const Value.absent(),
                Value<String?> link = const Value.absent(),
                Value<int> creadoEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PreciosReferenciaCompanion(
                id: id,
                productoId: productoId,
                centavos: centavos,
                lugarTipo: lugarTipo,
                lugar: lugar,
                ciudad: ciudad,
                fecha: fecha,
                link: link,
                creadoEn: creadoEn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String productoId,
                required int centavos,
                required String lugarTipo,
                Value<String?> lugar = const Value.absent(),
                Value<String?> ciudad = const Value.absent(),
                Value<int?> fecha = const Value.absent(),
                Value<String?> link = const Value.absent(),
                required int creadoEn,
                Value<int> rowid = const Value.absent(),
              }) => PreciosReferenciaCompanion.insert(
                id: id,
                productoId: productoId,
                centavos: centavos,
                lugarTipo: lugarTipo,
                lugar: lugar,
                ciudad: ciudad,
                fecha: fecha,
                link: link,
                creadoEn: creadoEn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<PreciosReferencia, PreciosReferenciaData>(table),
                  $PreciosReferenciaReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({productoId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (productoId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.productoId,
                        referencedTable: $PreciosReferenciaReferences
                            ._productoIdTable(db),
                        referencedColumn: $PreciosReferenciaReferences
                            ._productoIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $PreciosReferenciaProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      PreciosReferencia,
      PreciosReferenciaData,
      $PreciosReferenciaFilterComposer,
      $PreciosReferenciaOrderingComposer,
      $PreciosReferenciaAnnotationComposer,
      $PreciosReferenciaCreateCompanionBuilder,
      $PreciosReferenciaUpdateCompanionBuilder,
      (PreciosReferenciaData, $PreciosReferenciaReferences),
      PreciosReferenciaData,
      PrefetchHooks Function({bool productoId})
    >;
typedef $PlataCajonCreateCompanionBuilder = PlataCajonCompanion Function({
  required String id,
  required String que,
  required int centavos,
  Value<String?> cuentaId,
  Value<String?> anulaId,
  Value<String?> motivo,
  Value<String?> nota,
  required int fecha,
  required String usuario,
  required int creadoEn,
  Value<int> rowid,
});
typedef $PlataCajonUpdateCompanionBuilder = PlataCajonCompanion Function({
  Value<String> id,
  Value<String> que,
  Value<int> centavos,
  Value<String?> cuentaId,
  Value<String?> anulaId,
  Value<String?> motivo,
  Value<String?> nota,
  Value<int> fecha,
  Value<String> usuario,
  Value<int> creadoEn,
  Value<int> rowid,
});

final class $PlataCajonReferences
    extends BaseReferences<_$BaseDatos, PlataCajon, PlataCajonData> {
  $PlataCajonReferences(super.$_db, super.$_table, super.$_typedResult);

  static Cuentas _cuentaIdTable(_$BaseDatos db) =>
      db.cuentas.createAlias('plata_cajon__cuenta_id__cuentas__id');

  $CuentasProcessedTableManager? get cuentaId {
    final $_column = $_itemColumn<String>('cuenta_id');
    if ($_column == null) return null;
    final manager = $CuentasTableManager(
      $_db,
      $_db.cuentas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cuentaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static PlataCajon _anulaIdTable(_$BaseDatos db) =>
      db.plataCajon.createAlias('plata_cajon__anula_id__plata_cajon__id');

  $PlataCajonProcessedTableManager? get anulaId {
    final $_column = $_itemColumn<String>('anula_id');
    if ($_column == null) return null;
    final manager = $PlataCajonTableManager(
      $_db,
      $_db.plataCajon,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_anulaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<PlataCajonBilletes, List<PlataCajonBillete>>
  _plataCajonBilletesRefsTable(_$BaseDatos db) => MultiTypedResultKey.fromTable(
    db.plataCajonBilletes,
    aliasName: 'plata_cajon__id__plata_cajon_billetes__plata_id',
  );

  $PlataCajonBilletesProcessedTableManager get plataCajonBilletesRefs {
    final manager = $PlataCajonBilletesTableManager(
      $_db,
      $_db.plataCajonBilletes,
    ).filter((f) => f.plataId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _plataCajonBilletesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $PlataCajonFilterComposer extends Composer<_$BaseDatos, PlataCajon> {
  $PlataCajonFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get que => $composableBuilder(
    column: $table.que,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get centavos => $composableBuilder(
    column: $table.centavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get motivo => $composableBuilder(
    column: $table.motivo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get usuario => $composableBuilder(
    column: $table.usuario,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  $CuentasFilterComposer get cuentaId {
    final $CuentasFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CuentasFilterComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $PlataCajonFilterComposer get anulaId {
    final $PlataCajonFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anulaId,
      referencedTable: $db.plataCajon,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PlataCajonFilterComposer(
            $db: $db,
            $table: $db.plataCajon,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> plataCajonBilletesRefs(
    Expression<bool> Function($PlataCajonBilletesFilterComposer f) f,
  ) {
    final $PlataCajonBilletesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.plataCajonBilletes,
      getReferencedColumn: (t) => t.plataId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PlataCajonBilletesFilterComposer(
            $db: $db,
            $table: $db.plataCajonBilletes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $PlataCajonOrderingComposer extends Composer<_$BaseDatos, PlataCajon> {
  $PlataCajonOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get que => $composableBuilder(
    column: $table.que,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get centavos => $composableBuilder(
    column: $table.centavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get motivo => $composableBuilder(
    column: $table.motivo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get usuario => $composableBuilder(
    column: $table.usuario,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  $CuentasOrderingComposer get cuentaId {
    final $CuentasOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CuentasOrderingComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $PlataCajonOrderingComposer get anulaId {
    final $PlataCajonOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anulaId,
      referencedTable: $db.plataCajon,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PlataCajonOrderingComposer(
            $db: $db,
            $table: $db.plataCajon,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PlataCajonAnnotationComposer extends Composer<_$BaseDatos, PlataCajon> {
  $PlataCajonAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get que =>
      $composableBuilder(column: $table.que, builder: (column) => column);

  GeneratedColumn<int> get centavos =>
      $composableBuilder(column: $table.centavos, builder: (column) => column);

  GeneratedColumn<String> get motivo =>
      $composableBuilder(column: $table.motivo, builder: (column) => column);

  GeneratedColumn<String> get nota =>
      $composableBuilder(column: $table.nota, builder: (column) => column);

  GeneratedColumn<int> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  GeneratedColumn<String> get usuario =>
      $composableBuilder(column: $table.usuario, builder: (column) => column);

  GeneratedColumn<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  $CuentasAnnotationComposer get cuentaId {
    final $CuentasAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $CuentasAnnotationComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $PlataCajonAnnotationComposer get anulaId {
    final $PlataCajonAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.anulaId,
      referencedTable: $db.plataCajon,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PlataCajonAnnotationComposer(
            $db: $db,
            $table: $db.plataCajon,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> plataCajonBilletesRefs<T extends Object>(
    Expression<T> Function($PlataCajonBilletesAnnotationComposer a) f,
  ) {
    final $PlataCajonBilletesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.plataCajonBilletes,
      getReferencedColumn: (t) => t.plataId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PlataCajonBilletesAnnotationComposer(
            $db: $db,
            $table: $db.plataCajonBilletes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $PlataCajonTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          PlataCajon,
          PlataCajonData,
          $PlataCajonFilterComposer,
          $PlataCajonOrderingComposer,
          $PlataCajonAnnotationComposer,
          $PlataCajonCreateCompanionBuilder,
          $PlataCajonUpdateCompanionBuilder,
          (PlataCajonData, $PlataCajonReferences),
          PlataCajonData,
          PrefetchHooks Function({
            bool cuentaId,
            bool anulaId,
            bool plataCajonBilletesRefs,
          })
        > {
  $PlataCajonTableManager(_$BaseDatos db, PlataCajon table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PlataCajonFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PlataCajonOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PlataCajonAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> que = const Value.absent(),
                Value<int> centavos = const Value.absent(),
                Value<String?> cuentaId = const Value.absent(),
                Value<String?> anulaId = const Value.absent(),
                Value<String?> motivo = const Value.absent(),
                Value<String?> nota = const Value.absent(),
                Value<int> fecha = const Value.absent(),
                Value<String> usuario = const Value.absent(),
                Value<int> creadoEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlataCajonCompanion(
                id: id,
                que: que,
                centavos: centavos,
                cuentaId: cuentaId,
                anulaId: anulaId,
                motivo: motivo,
                nota: nota,
                fecha: fecha,
                usuario: usuario,
                creadoEn: creadoEn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String que,
                required int centavos,
                Value<String?> cuentaId = const Value.absent(),
                Value<String?> anulaId = const Value.absent(),
                Value<String?> motivo = const Value.absent(),
                Value<String?> nota = const Value.absent(),
                required int fecha,
                required String usuario,
                required int creadoEn,
                Value<int> rowid = const Value.absent(),
              }) => PlataCajonCompanion.insert(
                id: id,
                que: que,
                centavos: centavos,
                cuentaId: cuentaId,
                anulaId: anulaId,
                motivo: motivo,
                nota: nota,
                fecha: fecha,
                usuario: usuario,
                creadoEn: creadoEn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<PlataCajon, PlataCajonData>(table),
                  $PlataCajonReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                cuentaId = false,
                anulaId = false,
                plataCajonBilletesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (plataCajonBilletesRefs) db.plataCajonBilletes,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (cuentaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.cuentaId,
                            referencedTable: $PlataCajonReferences
                                ._cuentaIdTable(db),
                            referencedColumn: $PlataCajonReferences
                                ._cuentaIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (anulaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.anulaId,
                            referencedTable: $PlataCajonReferences
                                ._anulaIdTable(db),
                            referencedColumn: $PlataCajonReferences
                                ._anulaIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (plataCajonBilletesRefs)
                        await $_getPrefetchedDataByColumns<
                          PlataCajonData,
                          PlataCajon,
                          PlataCajonBillete,
                          PlataCajonBilletes
                        >(
                          currentTable: table,
                          referencedTable: $PlataCajonReferences
                              ._plataCajonBilletesRefsTable(db),
                          managerFromTypedResult: (p0) => $PlataCajonReferences(
                            db,
                            table,
                            p0,
                          ).plataCajonBilletesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'plata_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $PlataCajonProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      PlataCajon,
      PlataCajonData,
      $PlataCajonFilterComposer,
      $PlataCajonOrderingComposer,
      $PlataCajonAnnotationComposer,
      $PlataCajonCreateCompanionBuilder,
      $PlataCajonUpdateCompanionBuilder,
      (PlataCajonData, $PlataCajonReferences),
      PlataCajonData,
      PrefetchHooks Function({
        bool cuentaId,
        bool anulaId,
        bool plataCajonBilletesRefs,
      })
    >;
typedef $PlataCajonBilletesCreateCompanionBuilder =
    PlataCajonBilletesCompanion Function({
      required String id,
      required String plataId,
      required int denominacionCentavos,
      required int cantidad,
      required int creadoEn,
      Value<int> rowid,
    });
typedef $PlataCajonBilletesUpdateCompanionBuilder =
    PlataCajonBilletesCompanion Function({
      Value<String> id,
      Value<String> plataId,
      Value<int> denominacionCentavos,
      Value<int> cantidad,
      Value<int> creadoEn,
      Value<int> rowid,
    });

final class $PlataCajonBilletesReferences
    extends BaseReferences<_$BaseDatos, PlataCajonBilletes, PlataCajonBillete> {
  $PlataCajonBilletesReferences(super.$_db, super.$_table, super.$_typedResult);

  static PlataCajon _plataIdTable(_$BaseDatos db) => db.plataCajon.createAlias(
    'plata_cajon_billetes__plata_id__plata_cajon__id',
  );

  $PlataCajonProcessedTableManager get plataId {
    final $_column = $_itemColumn<String>('plata_id')!;

    final manager = $PlataCajonTableManager(
      $_db,
      $_db.plataCajon,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_plataIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $PlataCajonBilletesFilterComposer
    extends Composer<_$BaseDatos, PlataCajonBilletes> {
  $PlataCajonBilletesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get denominacionCentavos => $composableBuilder(
    column: $table.denominacionCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cantidad => $composableBuilder(
    column: $table.cantidad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  $PlataCajonFilterComposer get plataId {
    final $PlataCajonFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.plataId,
      referencedTable: $db.plataCajon,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PlataCajonFilterComposer(
            $db: $db,
            $table: $db.plataCajon,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PlataCajonBilletesOrderingComposer
    extends Composer<_$BaseDatos, PlataCajonBilletes> {
  $PlataCajonBilletesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get denominacionCentavos => $composableBuilder(
    column: $table.denominacionCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cantidad => $composableBuilder(
    column: $table.cantidad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  $PlataCajonOrderingComposer get plataId {
    final $PlataCajonOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.plataId,
      referencedTable: $db.plataCajon,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PlataCajonOrderingComposer(
            $db: $db,
            $table: $db.plataCajon,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PlataCajonBilletesAnnotationComposer
    extends Composer<_$BaseDatos, PlataCajonBilletes> {
  $PlataCajonBilletesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get denominacionCentavos => $composableBuilder(
    column: $table.denominacionCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<int> get cantidad =>
      $composableBuilder(column: $table.cantidad, builder: (column) => column);

  GeneratedColumn<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  $PlataCajonAnnotationComposer get plataId {
    final $PlataCajonAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.plataId,
      referencedTable: $db.plataCajon,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PlataCajonAnnotationComposer(
            $db: $db,
            $table: $db.plataCajon,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PlataCajonBilletesTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          PlataCajonBilletes,
          PlataCajonBillete,
          $PlataCajonBilletesFilterComposer,
          $PlataCajonBilletesOrderingComposer,
          $PlataCajonBilletesAnnotationComposer,
          $PlataCajonBilletesCreateCompanionBuilder,
          $PlataCajonBilletesUpdateCompanionBuilder,
          (PlataCajonBillete, $PlataCajonBilletesReferences),
          PlataCajonBillete,
          PrefetchHooks Function({bool plataId})
        > {
  $PlataCajonBilletesTableManager(_$BaseDatos db, PlataCajonBilletes table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PlataCajonBilletesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PlataCajonBilletesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PlataCajonBilletesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> plataId = const Value.absent(),
                Value<int> denominacionCentavos = const Value.absent(),
                Value<int> cantidad = const Value.absent(),
                Value<int> creadoEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlataCajonBilletesCompanion(
                id: id,
                plataId: plataId,
                denominacionCentavos: denominacionCentavos,
                cantidad: cantidad,
                creadoEn: creadoEn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String plataId,
                required int denominacionCentavos,
                required int cantidad,
                required int creadoEn,
                Value<int> rowid = const Value.absent(),
              }) => PlataCajonBilletesCompanion.insert(
                id: id,
                plataId: plataId,
                denominacionCentavos: denominacionCentavos,
                cantidad: cantidad,
                creadoEn: creadoEn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<PlataCajonBilletes, PlataCajonBillete>(table),
                  $PlataCajonBilletesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({plataId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (plataId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.plataId,
                        referencedTable: $PlataCajonBilletesReferences
                            ._plataIdTable(db),
                        referencedColumn: $PlataCajonBilletesReferences
                            ._plataIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $PlataCajonBilletesProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      PlataCajonBilletes,
      PlataCajonBillete,
      $PlataCajonBilletesFilterComposer,
      $PlataCajonBilletesOrderingComposer,
      $PlataCajonBilletesAnnotationComposer,
      $PlataCajonBilletesCreateCompanionBuilder,
      $PlataCajonBilletesUpdateCompanionBuilder,
      (PlataCajonBillete, $PlataCajonBilletesReferences),
      PlataCajonBillete,
      PrefetchHooks Function({bool plataId})
    >;
typedef $PausasCreateCompanionBuilder = PausasCompanion Function({
  required String id,
  required String que,
  required int fecha,
  required int creadoEn,
  Value<int> rowid,
});
typedef $PausasUpdateCompanionBuilder = PausasCompanion Function({
  Value<String> id,
  Value<String> que,
  Value<int> fecha,
  Value<int> creadoEn,
  Value<int> rowid,
});

class $PausasFilterComposer extends Composer<_$BaseDatos, Pausas> {
  $PausasFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get que => $composableBuilder(
    column: $table.que,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );
}

class $PausasOrderingComposer extends Composer<_$BaseDatos, Pausas> {
  $PausasOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get que => $composableBuilder(
    column: $table.que,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $PausasAnnotationComposer extends Composer<_$BaseDatos, Pausas> {
  $PausasAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get que =>
      $composableBuilder(column: $table.que, builder: (column) => column);

  GeneratedColumn<int> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  GeneratedColumn<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);
}

class $PausasTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          Pausas,
          Pausa,
          $PausasFilterComposer,
          $PausasOrderingComposer,
          $PausasAnnotationComposer,
          $PausasCreateCompanionBuilder,
          $PausasUpdateCompanionBuilder,
          (Pausa, BaseReferences<_$BaseDatos, Pausas, Pausa>),
          Pausa,
          PrefetchHooks Function()
        > {
  $PausasTableManager(_$BaseDatos db, Pausas table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PausasFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PausasOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PausasAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> que = const Value.absent(),
                Value<int> fecha = const Value.absent(),
                Value<int> creadoEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PausasCompanion(
                id: id,
                que: que,
                fecha: fecha,
                creadoEn: creadoEn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String que,
                required int fecha,
                required int creadoEn,
                Value<int> rowid = const Value.absent(),
              }) => PausasCompanion.insert(
                id: id,
                que: que,
                fecha: fecha,
                creadoEn: creadoEn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Pausas, Pausa>(table),
                  BaseReferences<_$BaseDatos, Pausas, Pausa>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $PausasProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      Pausas,
      Pausa,
      $PausasFilterComposer,
      $PausasOrderingComposer,
      $PausasAnnotationComposer,
      $PausasCreateCompanionBuilder,
      $PausasUpdateCompanionBuilder,
      (Pausa, BaseReferences<_$BaseDatos, Pausas, Pausa>),
      Pausa,
      PrefetchHooks Function()
    >;
typedef $PedidosCreateCompanionBuilder = PedidosCompanion Function({
  required String id,
  Value<String?> proveedor,
  required int fecha,
  Value<int?> paraCuando,
  Value<String?> nota,
  required int creadoEn,
  Value<int> rowid,
});
typedef $PedidosUpdateCompanionBuilder = PedidosCompanion Function({
  Value<String> id,
  Value<String?> proveedor,
  Value<int> fecha,
  Value<int?> paraCuando,
  Value<String?> nota,
  Value<int> creadoEn,
  Value<int> rowid,
});

final class $PedidosReferences
    extends BaseReferences<_$BaseDatos, Pedidos, Pedido> {
  $PedidosReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<PedidoLineas, List<PedidoLinea>>
  _pedidoLineasRefsTable(_$BaseDatos db) => MultiTypedResultKey.fromTable(
    db.pedidoLineas,
    aliasName: 'pedidos__id__pedido_lineas__pedido_id',
  );

  $PedidoLineasProcessedTableManager get pedidoLineasRefs {
    final manager = $PedidoLineasTableManager(
      $_db,
      $_db.pedidoLineas,
    ).filter((f) => f.pedidoId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_pedidoLineasRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<PedidoCancelaciones, List<PedidoCancelacione>>
  _pedidoCancelacionesRefsTable(_$BaseDatos db) =>
      MultiTypedResultKey.fromTable(
        db.pedidoCancelaciones,
        aliasName: 'pedidos__id__pedido_cancelaciones__pedido_id',
      );

  $PedidoCancelacionesProcessedTableManager get pedidoCancelacionesRefs {
    final manager = $PedidoCancelacionesTableManager(
      $_db,
      $_db.pedidoCancelaciones,
    ).filter((f) => f.pedidoId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _pedidoCancelacionesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<Llegadas, List<Llegada>> _llegadasRefsTable(
    _$BaseDatos db,
  ) => MultiTypedResultKey.fromTable(
    db.llegadas,
    aliasName: 'pedidos__id__llegadas__pedido_id',
  );

  $LlegadasProcessedTableManager get llegadasRefs {
    final manager = $LlegadasTableManager(
      $_db,
      $_db.llegadas,
    ).filter((f) => f.pedidoId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_llegadasRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $PedidosFilterComposer extends Composer<_$BaseDatos, Pedidos> {
  $PedidosFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get proveedor => $composableBuilder(
    column: $table.proveedor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get paraCuando => $composableBuilder(
    column: $table.paraCuando,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> pedidoLineasRefs(
    Expression<bool> Function($PedidoLineasFilterComposer f) f,
  ) {
    final $PedidoLineasFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pedidoLineas,
      getReferencedColumn: (t) => t.pedidoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PedidoLineasFilterComposer(
            $db: $db,
            $table: $db.pedidoLineas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> pedidoCancelacionesRefs(
    Expression<bool> Function($PedidoCancelacionesFilterComposer f) f,
  ) {
    final $PedidoCancelacionesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pedidoCancelaciones,
      getReferencedColumn: (t) => t.pedidoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PedidoCancelacionesFilterComposer(
            $db: $db,
            $table: $db.pedidoCancelaciones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> llegadasRefs(
    Expression<bool> Function($LlegadasFilterComposer f) f,
  ) {
    final $LlegadasFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.llegadas,
      getReferencedColumn: (t) => t.pedidoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $LlegadasFilterComposer(
            $db: $db,
            $table: $db.llegadas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $PedidosOrderingComposer extends Composer<_$BaseDatos, Pedidos> {
  $PedidosOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get proveedor => $composableBuilder(
    column: $table.proveedor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get paraCuando => $composableBuilder(
    column: $table.paraCuando,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $PedidosAnnotationComposer extends Composer<_$BaseDatos, Pedidos> {
  $PedidosAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get proveedor =>
      $composableBuilder(column: $table.proveedor, builder: (column) => column);

  GeneratedColumn<int> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  GeneratedColumn<int> get paraCuando => $composableBuilder(
    column: $table.paraCuando,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nota =>
      $composableBuilder(column: $table.nota, builder: (column) => column);

  GeneratedColumn<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  Expression<T> pedidoLineasRefs<T extends Object>(
    Expression<T> Function($PedidoLineasAnnotationComposer a) f,
  ) {
    final $PedidoLineasAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pedidoLineas,
      getReferencedColumn: (t) => t.pedidoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PedidoLineasAnnotationComposer(
            $db: $db,
            $table: $db.pedidoLineas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> pedidoCancelacionesRefs<T extends Object>(
    Expression<T> Function($PedidoCancelacionesAnnotationComposer a) f,
  ) {
    final $PedidoCancelacionesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pedidoCancelaciones,
      getReferencedColumn: (t) => t.pedidoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PedidoCancelacionesAnnotationComposer(
            $db: $db,
            $table: $db.pedidoCancelaciones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> llegadasRefs<T extends Object>(
    Expression<T> Function($LlegadasAnnotationComposer a) f,
  ) {
    final $LlegadasAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.llegadas,
      getReferencedColumn: (t) => t.pedidoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $LlegadasAnnotationComposer(
            $db: $db,
            $table: $db.llegadas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $PedidosTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          Pedidos,
          Pedido,
          $PedidosFilterComposer,
          $PedidosOrderingComposer,
          $PedidosAnnotationComposer,
          $PedidosCreateCompanionBuilder,
          $PedidosUpdateCompanionBuilder,
          (Pedido, $PedidosReferences),
          Pedido,
          PrefetchHooks Function({
            bool pedidoLineasRefs,
            bool pedidoCancelacionesRefs,
            bool llegadasRefs,
          })
        > {
  $PedidosTableManager(_$BaseDatos db, Pedidos table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PedidosFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PedidosOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PedidosAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> proveedor = const Value.absent(),
                Value<int> fecha = const Value.absent(),
                Value<int?> paraCuando = const Value.absent(),
                Value<String?> nota = const Value.absent(),
                Value<int> creadoEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PedidosCompanion(
                id: id,
                proveedor: proveedor,
                fecha: fecha,
                paraCuando: paraCuando,
                nota: nota,
                creadoEn: creadoEn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> proveedor = const Value.absent(),
                required int fecha,
                Value<int?> paraCuando = const Value.absent(),
                Value<String?> nota = const Value.absent(),
                required int creadoEn,
                Value<int> rowid = const Value.absent(),
              }) => PedidosCompanion.insert(
                id: id,
                proveedor: proveedor,
                fecha: fecha,
                paraCuando: paraCuando,
                nota: nota,
                creadoEn: creadoEn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Pedidos, Pedido>(table),
                  $PedidosReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                pedidoLineasRefs = false,
                pedidoCancelacionesRefs = false,
                llegadasRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (pedidoLineasRefs) db.pedidoLineas,
                    if (pedidoCancelacionesRefs) db.pedidoCancelaciones,
                    if (llegadasRefs) db.llegadas,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (pedidoLineasRefs)
                        await $_getPrefetchedDataByColumns<
                          Pedido,
                          Pedidos,
                          PedidoLinea,
                          PedidoLineas
                        >(
                          currentTable: table,
                          referencedTable: $PedidosReferences
                              ._pedidoLineasRefsTable(db),
                          managerFromTypedResult: (p0) => $PedidosReferences(
                            db,
                            table,
                            p0,
                          ).pedidoLineasRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pedido_id',
                          typedResults: items,
                        ),
                      if (pedidoCancelacionesRefs)
                        await $_getPrefetchedDataByColumns<
                          Pedido,
                          Pedidos,
                          PedidoCancelacione,
                          PedidoCancelaciones
                        >(
                          currentTable: table,
                          referencedTable: $PedidosReferences
                              ._pedidoCancelacionesRefsTable(db),
                          managerFromTypedResult: (p0) => $PedidosReferences(
                            db,
                            table,
                            p0,
                          ).pedidoCancelacionesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pedido_id',
                          typedResults: items,
                        ),
                      if (llegadasRefs)
                        await $_getPrefetchedDataByColumns<
                          Pedido,
                          Pedidos,
                          Llegada,
                          Llegadas
                        >(
                          currentTable: table,
                          referencedTable: $PedidosReferences
                              ._llegadasRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $PedidosReferences(db, table, p0).llegadasRefs,
                          currentColumn: 'id',
                          referencedColumn: 'pedido_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $PedidosProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      Pedidos,
      Pedido,
      $PedidosFilterComposer,
      $PedidosOrderingComposer,
      $PedidosAnnotationComposer,
      $PedidosCreateCompanionBuilder,
      $PedidosUpdateCompanionBuilder,
      (Pedido, $PedidosReferences),
      Pedido,
      PrefetchHooks Function({
        bool pedidoLineasRefs,
        bool pedidoCancelacionesRefs,
        bool llegadasRefs,
      })
    >;
typedef $PedidoLineasCreateCompanionBuilder = PedidoLineasCompanion Function({
  required String id,
  required String pedidoId,
  required String productoId,
  Value<int?> cantidad,
  required int creadoEn,
  Value<int> rowid,
});
typedef $PedidoLineasUpdateCompanionBuilder = PedidoLineasCompanion Function({
  Value<String> id,
  Value<String> pedidoId,
  Value<String> productoId,
  Value<int?> cantidad,
  Value<int> creadoEn,
  Value<int> rowid,
});

final class $PedidoLineasReferences
    extends BaseReferences<_$BaseDatos, PedidoLineas, PedidoLinea> {
  $PedidoLineasReferences(super.$_db, super.$_table, super.$_typedResult);

  static Pedidos _pedidoIdTable(_$BaseDatos db) =>
      db.pedidos.createAlias('pedido_lineas__pedido_id__pedidos__id');

  $PedidosProcessedTableManager get pedidoId {
    final $_column = $_itemColumn<String>('pedido_id')!;

    final manager = $PedidosTableManager(
      $_db,
      $_db.pedidos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_pedidoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static Productos _productoIdTable(_$BaseDatos db) =>
      db.productos.createAlias('pedido_lineas__producto_id__productos__id');

  $ProductosProcessedTableManager get productoId {
    final $_column = $_itemColumn<String>('producto_id')!;

    final manager = $ProductosTableManager(
      $_db,
      $_db.productos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $PedidoLineasFilterComposer extends Composer<_$BaseDatos, PedidoLineas> {
  $PedidoLineasFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cantidad => $composableBuilder(
    column: $table.cantidad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  $PedidosFilterComposer get pedidoId {
    final $PedidosFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pedidoId,
      referencedTable: $db.pedidos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PedidosFilterComposer(
            $db: $db,
            $table: $db.pedidos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $ProductosFilterComposer get productoId {
    final $ProductosFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productoId,
      referencedTable: $db.productos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProductosFilterComposer(
            $db: $db,
            $table: $db.productos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PedidoLineasOrderingComposer
    extends Composer<_$BaseDatos, PedidoLineas> {
  $PedidoLineasOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cantidad => $composableBuilder(
    column: $table.cantidad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  $PedidosOrderingComposer get pedidoId {
    final $PedidosOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pedidoId,
      referencedTable: $db.pedidos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PedidosOrderingComposer(
            $db: $db,
            $table: $db.pedidos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $ProductosOrderingComposer get productoId {
    final $ProductosOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productoId,
      referencedTable: $db.productos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProductosOrderingComposer(
            $db: $db,
            $table: $db.productos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PedidoLineasAnnotationComposer
    extends Composer<_$BaseDatos, PedidoLineas> {
  $PedidoLineasAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get cantidad =>
      $composableBuilder(column: $table.cantidad, builder: (column) => column);

  GeneratedColumn<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  $PedidosAnnotationComposer get pedidoId {
    final $PedidosAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pedidoId,
      referencedTable: $db.pedidos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PedidosAnnotationComposer(
            $db: $db,
            $table: $db.pedidos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $ProductosAnnotationComposer get productoId {
    final $ProductosAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productoId,
      referencedTable: $db.productos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProductosAnnotationComposer(
            $db: $db,
            $table: $db.productos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PedidoLineasTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          PedidoLineas,
          PedidoLinea,
          $PedidoLineasFilterComposer,
          $PedidoLineasOrderingComposer,
          $PedidoLineasAnnotationComposer,
          $PedidoLineasCreateCompanionBuilder,
          $PedidoLineasUpdateCompanionBuilder,
          (PedidoLinea, $PedidoLineasReferences),
          PedidoLinea,
          PrefetchHooks Function({bool pedidoId, bool productoId})
        > {
  $PedidoLineasTableManager(_$BaseDatos db, PedidoLineas table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PedidoLineasFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PedidoLineasOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PedidoLineasAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> pedidoId = const Value.absent(),
                Value<String> productoId = const Value.absent(),
                Value<int?> cantidad = const Value.absent(),
                Value<int> creadoEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PedidoLineasCompanion(
                id: id,
                pedidoId: pedidoId,
                productoId: productoId,
                cantidad: cantidad,
                creadoEn: creadoEn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String pedidoId,
                required String productoId,
                Value<int?> cantidad = const Value.absent(),
                required int creadoEn,
                Value<int> rowid = const Value.absent(),
              }) => PedidoLineasCompanion.insert(
                id: id,
                pedidoId: pedidoId,
                productoId: productoId,
                cantidad: cantidad,
                creadoEn: creadoEn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<PedidoLineas, PedidoLinea>(table),
                  $PedidoLineasReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({pedidoId = false, productoId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (pedidoId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.pedidoId,
                        referencedTable: $PedidoLineasReferences._pedidoIdTable(
                          db,
                        ),
                        referencedColumn: $PedidoLineasReferences
                            ._pedidoIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (productoId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.productoId,
                        referencedTable: $PedidoLineasReferences
                            ._productoIdTable(db),
                        referencedColumn: $PedidoLineasReferences
                            ._productoIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $PedidoLineasProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      PedidoLineas,
      PedidoLinea,
      $PedidoLineasFilterComposer,
      $PedidoLineasOrderingComposer,
      $PedidoLineasAnnotationComposer,
      $PedidoLineasCreateCompanionBuilder,
      $PedidoLineasUpdateCompanionBuilder,
      (PedidoLinea, $PedidoLineasReferences),
      PedidoLinea,
      PrefetchHooks Function({bool pedidoId, bool productoId})
    >;
typedef $PedidoCancelacionesCreateCompanionBuilder =
    PedidoCancelacionesCompanion Function({
      required String id,
      required String pedidoId,
      required int fecha,
      required int creadoEn,
      Value<int> rowid,
    });
typedef $PedidoCancelacionesUpdateCompanionBuilder =
    PedidoCancelacionesCompanion Function({
      Value<String> id,
      Value<String> pedidoId,
      Value<int> fecha,
      Value<int> creadoEn,
      Value<int> rowid,
    });

final class $PedidoCancelacionesReferences
    extends
        BaseReferences<_$BaseDatos, PedidoCancelaciones, PedidoCancelacione> {
  $PedidoCancelacionesReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static Pedidos _pedidoIdTable(_$BaseDatos db) =>
      db.pedidos.createAlias('pedido_cancelaciones__pedido_id__pedidos__id');

  $PedidosProcessedTableManager get pedidoId {
    final $_column = $_itemColumn<String>('pedido_id')!;

    final manager = $PedidosTableManager(
      $_db,
      $_db.pedidos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_pedidoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $PedidoCancelacionesFilterComposer
    extends Composer<_$BaseDatos, PedidoCancelaciones> {
  $PedidoCancelacionesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  $PedidosFilterComposer get pedidoId {
    final $PedidosFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pedidoId,
      referencedTable: $db.pedidos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PedidosFilterComposer(
            $db: $db,
            $table: $db.pedidos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PedidoCancelacionesOrderingComposer
    extends Composer<_$BaseDatos, PedidoCancelaciones> {
  $PedidoCancelacionesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  $PedidosOrderingComposer get pedidoId {
    final $PedidosOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pedidoId,
      referencedTable: $db.pedidos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PedidosOrderingComposer(
            $db: $db,
            $table: $db.pedidos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PedidoCancelacionesAnnotationComposer
    extends Composer<_$BaseDatos, PedidoCancelaciones> {
  $PedidoCancelacionesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  GeneratedColumn<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  $PedidosAnnotationComposer get pedidoId {
    final $PedidosAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pedidoId,
      referencedTable: $db.pedidos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PedidosAnnotationComposer(
            $db: $db,
            $table: $db.pedidos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $PedidoCancelacionesTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          PedidoCancelaciones,
          PedidoCancelacione,
          $PedidoCancelacionesFilterComposer,
          $PedidoCancelacionesOrderingComposer,
          $PedidoCancelacionesAnnotationComposer,
          $PedidoCancelacionesCreateCompanionBuilder,
          $PedidoCancelacionesUpdateCompanionBuilder,
          (PedidoCancelacione, $PedidoCancelacionesReferences),
          PedidoCancelacione,
          PrefetchHooks Function({bool pedidoId})
        > {
  $PedidoCancelacionesTableManager(_$BaseDatos db, PedidoCancelaciones table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PedidoCancelacionesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PedidoCancelacionesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PedidoCancelacionesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> pedidoId = const Value.absent(),
                Value<int> fecha = const Value.absent(),
                Value<int> creadoEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PedidoCancelacionesCompanion(
                id: id,
                pedidoId: pedidoId,
                fecha: fecha,
                creadoEn: creadoEn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String pedidoId,
                required int fecha,
                required int creadoEn,
                Value<int> rowid = const Value.absent(),
              }) => PedidoCancelacionesCompanion.insert(
                id: id,
                pedidoId: pedidoId,
                fecha: fecha,
                creadoEn: creadoEn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<PedidoCancelaciones, PedidoCancelacione>(table),
                  $PedidoCancelacionesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({pedidoId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (pedidoId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.pedidoId,
                        referencedTable: $PedidoCancelacionesReferences
                            ._pedidoIdTable(db),
                        referencedColumn: $PedidoCancelacionesReferences
                            ._pedidoIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $PedidoCancelacionesProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      PedidoCancelaciones,
      PedidoCancelacione,
      $PedidoCancelacionesFilterComposer,
      $PedidoCancelacionesOrderingComposer,
      $PedidoCancelacionesAnnotationComposer,
      $PedidoCancelacionesCreateCompanionBuilder,
      $PedidoCancelacionesUpdateCompanionBuilder,
      (PedidoCancelacione, $PedidoCancelacionesReferences),
      PedidoCancelacione,
      PrefetchHooks Function({bool pedidoId})
    >;
typedef $LlegadasCreateCompanionBuilder = LlegadasCompanion Function({
  required String id,
  Value<String?> pedidoId,
  Value<String?> proveedor,
  required int fecha,
  Value<String?> nota,
  required int creadoEn,
  Value<int> rowid,
});
typedef $LlegadasUpdateCompanionBuilder = LlegadasCompanion Function({
  Value<String> id,
  Value<String?> pedidoId,
  Value<String?> proveedor,
  Value<int> fecha,
  Value<String?> nota,
  Value<int> creadoEn,
  Value<int> rowid,
});

final class $LlegadasReferences
    extends BaseReferences<_$BaseDatos, Llegadas, Llegada> {
  $LlegadasReferences(super.$_db, super.$_table, super.$_typedResult);

  static Pedidos _pedidoIdTable(_$BaseDatos db) =>
      db.pedidos.createAlias('llegadas__pedido_id__pedidos__id');

  $PedidosProcessedTableManager? get pedidoId {
    final $_column = $_itemColumn<String>('pedido_id');
    if ($_column == null) return null;
    final manager = $PedidosTableManager(
      $_db,
      $_db.pedidos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_pedidoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<LlegadaLineas, List<LlegadaLinea>>
  _llegadaLineasRefsTable(_$BaseDatos db) => MultiTypedResultKey.fromTable(
    db.llegadaLineas,
    aliasName: 'llegadas__id__llegada_lineas__llegada_id',
  );

  $LlegadaLineasProcessedTableManager get llegadaLineasRefs {
    final manager = $LlegadaLineasTableManager(
      $_db,
      $_db.llegadaLineas,
    ).filter((f) => f.llegadaId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_llegadaLineasRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<LlegadaAnulaciones, List<LlegadaAnulacione>>
  _llegadaAnulacionesRefsTable(_$BaseDatos db) => MultiTypedResultKey.fromTable(
    db.llegadaAnulaciones,
    aliasName: 'llegadas__id__llegada_anulaciones__llegada_id',
  );

  $LlegadaAnulacionesProcessedTableManager get llegadaAnulacionesRefs {
    final manager = $LlegadaAnulacionesTableManager(
      $_db,
      $_db.llegadaAnulaciones,
    ).filter((f) => f.llegadaId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _llegadaAnulacionesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $LlegadasFilterComposer extends Composer<_$BaseDatos, Llegadas> {
  $LlegadasFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get proveedor => $composableBuilder(
    column: $table.proveedor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  $PedidosFilterComposer get pedidoId {
    final $PedidosFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pedidoId,
      referencedTable: $db.pedidos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PedidosFilterComposer(
            $db: $db,
            $table: $db.pedidos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> llegadaLineasRefs(
    Expression<bool> Function($LlegadaLineasFilterComposer f) f,
  ) {
    final $LlegadaLineasFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.llegadaLineas,
      getReferencedColumn: (t) => t.llegadaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $LlegadaLineasFilterComposer(
            $db: $db,
            $table: $db.llegadaLineas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> llegadaAnulacionesRefs(
    Expression<bool> Function($LlegadaAnulacionesFilterComposer f) f,
  ) {
    final $LlegadaAnulacionesFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.llegadaAnulaciones,
      getReferencedColumn: (t) => t.llegadaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $LlegadaAnulacionesFilterComposer(
            $db: $db,
            $table: $db.llegadaAnulaciones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $LlegadasOrderingComposer extends Composer<_$BaseDatos, Llegadas> {
  $LlegadasOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get proveedor => $composableBuilder(
    column: $table.proveedor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  $PedidosOrderingComposer get pedidoId {
    final $PedidosOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pedidoId,
      referencedTable: $db.pedidos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PedidosOrderingComposer(
            $db: $db,
            $table: $db.pedidos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $LlegadasAnnotationComposer extends Composer<_$BaseDatos, Llegadas> {
  $LlegadasAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get proveedor =>
      $composableBuilder(column: $table.proveedor, builder: (column) => column);

  GeneratedColumn<int> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  GeneratedColumn<String> get nota =>
      $composableBuilder(column: $table.nota, builder: (column) => column);

  GeneratedColumn<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  $PedidosAnnotationComposer get pedidoId {
    final $PedidosAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pedidoId,
      referencedTable: $db.pedidos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $PedidosAnnotationComposer(
            $db: $db,
            $table: $db.pedidos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> llegadaLineasRefs<T extends Object>(
    Expression<T> Function($LlegadaLineasAnnotationComposer a) f,
  ) {
    final $LlegadaLineasAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.llegadaLineas,
      getReferencedColumn: (t) => t.llegadaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $LlegadaLineasAnnotationComposer(
            $db: $db,
            $table: $db.llegadaLineas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> llegadaAnulacionesRefs<T extends Object>(
    Expression<T> Function($LlegadaAnulacionesAnnotationComposer a) f,
  ) {
    final $LlegadaAnulacionesAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.llegadaAnulaciones,
      getReferencedColumn: (t) => t.llegadaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $LlegadaAnulacionesAnnotationComposer(
            $db: $db,
            $table: $db.llegadaAnulaciones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $LlegadasTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          Llegadas,
          Llegada,
          $LlegadasFilterComposer,
          $LlegadasOrderingComposer,
          $LlegadasAnnotationComposer,
          $LlegadasCreateCompanionBuilder,
          $LlegadasUpdateCompanionBuilder,
          (Llegada, $LlegadasReferences),
          Llegada,
          PrefetchHooks Function({
            bool pedidoId,
            bool llegadaLineasRefs,
            bool llegadaAnulacionesRefs,
          })
        > {
  $LlegadasTableManager(_$BaseDatos db, Llegadas table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $LlegadasFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $LlegadasOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $LlegadasAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> pedidoId = const Value.absent(),
                Value<String?> proveedor = const Value.absent(),
                Value<int> fecha = const Value.absent(),
                Value<String?> nota = const Value.absent(),
                Value<int> creadoEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LlegadasCompanion(
                id: id,
                pedidoId: pedidoId,
                proveedor: proveedor,
                fecha: fecha,
                nota: nota,
                creadoEn: creadoEn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> pedidoId = const Value.absent(),
                Value<String?> proveedor = const Value.absent(),
                required int fecha,
                Value<String?> nota = const Value.absent(),
                required int creadoEn,
                Value<int> rowid = const Value.absent(),
              }) => LlegadasCompanion.insert(
                id: id,
                pedidoId: pedidoId,
                proveedor: proveedor,
                fecha: fecha,
                nota: nota,
                creadoEn: creadoEn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Llegadas, Llegada>(table),
                  $LlegadasReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                pedidoId = false,
                llegadaLineasRefs = false,
                llegadaAnulacionesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (llegadaLineasRefs) db.llegadaLineas,
                    if (llegadaAnulacionesRefs) db.llegadaAnulaciones,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (pedidoId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.pedidoId,
                            referencedTable: $LlegadasReferences._pedidoIdTable(
                              db,
                            ),
                            referencedColumn: $LlegadasReferences
                                ._pedidoIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (llegadaLineasRefs)
                        await $_getPrefetchedDataByColumns<
                          Llegada,
                          Llegadas,
                          LlegadaLinea,
                          LlegadaLineas
                        >(
                          currentTable: table,
                          referencedTable: $LlegadasReferences
                              ._llegadaLineasRefsTable(db),
                          managerFromTypedResult: (p0) => $LlegadasReferences(
                            db,
                            table,
                            p0,
                          ).llegadaLineasRefs,
                          currentColumn: 'id',
                          referencedColumn: 'llegada_id',
                          typedResults: items,
                        ),
                      if (llegadaAnulacionesRefs)
                        await $_getPrefetchedDataByColumns<
                          Llegada,
                          Llegadas,
                          LlegadaAnulacione,
                          LlegadaAnulaciones
                        >(
                          currentTable: table,
                          referencedTable: $LlegadasReferences
                              ._llegadaAnulacionesRefsTable(db),
                          managerFromTypedResult: (p0) => $LlegadasReferences(
                            db,
                            table,
                            p0,
                          ).llegadaAnulacionesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'llegada_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $LlegadasProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      Llegadas,
      Llegada,
      $LlegadasFilterComposer,
      $LlegadasOrderingComposer,
      $LlegadasAnnotationComposer,
      $LlegadasCreateCompanionBuilder,
      $LlegadasUpdateCompanionBuilder,
      (Llegada, $LlegadasReferences),
      Llegada,
      PrefetchHooks Function({
        bool pedidoId,
        bool llegadaLineasRefs,
        bool llegadaAnulacionesRefs,
      })
    >;
typedef $LlegadaLineasCreateCompanionBuilder = LlegadaLineasCompanion Function({
  required String id,
  required String llegadaId,
  required String productoId,
  required int cantidad,
  required int creadoEn,
  Value<int> rowid,
});
typedef $LlegadaLineasUpdateCompanionBuilder = LlegadaLineasCompanion Function({
  Value<String> id,
  Value<String> llegadaId,
  Value<String> productoId,
  Value<int> cantidad,
  Value<int> creadoEn,
  Value<int> rowid,
});

final class $LlegadaLineasReferences
    extends BaseReferences<_$BaseDatos, LlegadaLineas, LlegadaLinea> {
  $LlegadaLineasReferences(super.$_db, super.$_table, super.$_typedResult);

  static Llegadas _llegadaIdTable(_$BaseDatos db) =>
      db.llegadas.createAlias('llegada_lineas__llegada_id__llegadas__id');

  $LlegadasProcessedTableManager get llegadaId {
    final $_column = $_itemColumn<String>('llegada_id')!;

    final manager = $LlegadasTableManager(
      $_db,
      $_db.llegadas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_llegadaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static Productos _productoIdTable(_$BaseDatos db) =>
      db.productos.createAlias('llegada_lineas__producto_id__productos__id');

  $ProductosProcessedTableManager get productoId {
    final $_column = $_itemColumn<String>('producto_id')!;

    final manager = $ProductosTableManager(
      $_db,
      $_db.productos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $LlegadaLineasFilterComposer
    extends Composer<_$BaseDatos, LlegadaLineas> {
  $LlegadaLineasFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cantidad => $composableBuilder(
    column: $table.cantidad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  $LlegadasFilterComposer get llegadaId {
    final $LlegadasFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.llegadaId,
      referencedTable: $db.llegadas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $LlegadasFilterComposer(
            $db: $db,
            $table: $db.llegadas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $ProductosFilterComposer get productoId {
    final $ProductosFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productoId,
      referencedTable: $db.productos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProductosFilterComposer(
            $db: $db,
            $table: $db.productos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $LlegadaLineasOrderingComposer
    extends Composer<_$BaseDatos, LlegadaLineas> {
  $LlegadaLineasOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cantidad => $composableBuilder(
    column: $table.cantidad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  $LlegadasOrderingComposer get llegadaId {
    final $LlegadasOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.llegadaId,
      referencedTable: $db.llegadas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $LlegadasOrderingComposer(
            $db: $db,
            $table: $db.llegadas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $ProductosOrderingComposer get productoId {
    final $ProductosOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productoId,
      referencedTable: $db.productos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProductosOrderingComposer(
            $db: $db,
            $table: $db.productos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $LlegadaLineasAnnotationComposer
    extends Composer<_$BaseDatos, LlegadaLineas> {
  $LlegadaLineasAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get cantidad =>
      $composableBuilder(column: $table.cantidad, builder: (column) => column);

  GeneratedColumn<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  $LlegadasAnnotationComposer get llegadaId {
    final $LlegadasAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.llegadaId,
      referencedTable: $db.llegadas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $LlegadasAnnotationComposer(
            $db: $db,
            $table: $db.llegadas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $ProductosAnnotationComposer get productoId {
    final $ProductosAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productoId,
      referencedTable: $db.productos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $ProductosAnnotationComposer(
            $db: $db,
            $table: $db.productos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $LlegadaLineasTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          LlegadaLineas,
          LlegadaLinea,
          $LlegadaLineasFilterComposer,
          $LlegadaLineasOrderingComposer,
          $LlegadaLineasAnnotationComposer,
          $LlegadaLineasCreateCompanionBuilder,
          $LlegadaLineasUpdateCompanionBuilder,
          (LlegadaLinea, $LlegadaLineasReferences),
          LlegadaLinea,
          PrefetchHooks Function({bool llegadaId, bool productoId})
        > {
  $LlegadaLineasTableManager(_$BaseDatos db, LlegadaLineas table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $LlegadaLineasFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $LlegadaLineasOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $LlegadaLineasAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> llegadaId = const Value.absent(),
                Value<String> productoId = const Value.absent(),
                Value<int> cantidad = const Value.absent(),
                Value<int> creadoEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LlegadaLineasCompanion(
                id: id,
                llegadaId: llegadaId,
                productoId: productoId,
                cantidad: cantidad,
                creadoEn: creadoEn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String llegadaId,
                required String productoId,
                required int cantidad,
                required int creadoEn,
                Value<int> rowid = const Value.absent(),
              }) => LlegadaLineasCompanion.insert(
                id: id,
                llegadaId: llegadaId,
                productoId: productoId,
                cantidad: cantidad,
                creadoEn: creadoEn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<LlegadaLineas, LlegadaLinea>(table),
                  $LlegadaLineasReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({llegadaId = false, productoId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (llegadaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.llegadaId,
                        referencedTable: $LlegadaLineasReferences
                            ._llegadaIdTable(db),
                        referencedColumn: $LlegadaLineasReferences
                            ._llegadaIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (productoId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.productoId,
                        referencedTable: $LlegadaLineasReferences
                            ._productoIdTable(db),
                        referencedColumn: $LlegadaLineasReferences
                            ._productoIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $LlegadaLineasProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      LlegadaLineas,
      LlegadaLinea,
      $LlegadaLineasFilterComposer,
      $LlegadaLineasOrderingComposer,
      $LlegadaLineasAnnotationComposer,
      $LlegadaLineasCreateCompanionBuilder,
      $LlegadaLineasUpdateCompanionBuilder,
      (LlegadaLinea, $LlegadaLineasReferences),
      LlegadaLinea,
      PrefetchHooks Function({bool llegadaId, bool productoId})
    >;
typedef $LlegadaAnulacionesCreateCompanionBuilder =
    LlegadaAnulacionesCompanion Function({
      required String id,
      required String llegadaId,
      required String motivo,
      required int fecha,
      required int creadoEn,
      Value<int> rowid,
    });
typedef $LlegadaAnulacionesUpdateCompanionBuilder =
    LlegadaAnulacionesCompanion Function({
      Value<String> id,
      Value<String> llegadaId,
      Value<String> motivo,
      Value<int> fecha,
      Value<int> creadoEn,
      Value<int> rowid,
    });

final class $LlegadaAnulacionesReferences
    extends BaseReferences<_$BaseDatos, LlegadaAnulaciones, LlegadaAnulacione> {
  $LlegadaAnulacionesReferences(super.$_db, super.$_table, super.$_typedResult);

  static Llegadas _llegadaIdTable(_$BaseDatos db) =>
      db.llegadas.createAlias('llegada_anulaciones__llegada_id__llegadas__id');

  $LlegadasProcessedTableManager get llegadaId {
    final $_column = $_itemColumn<String>('llegada_id')!;

    final manager = $LlegadasTableManager(
      $_db,
      $_db.llegadas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_llegadaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $LlegadaAnulacionesFilterComposer
    extends Composer<_$BaseDatos, LlegadaAnulaciones> {
  $LlegadaAnulacionesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get motivo => $composableBuilder(
    column: $table.motivo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  $LlegadasFilterComposer get llegadaId {
    final $LlegadasFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.llegadaId,
      referencedTable: $db.llegadas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $LlegadasFilterComposer(
            $db: $db,
            $table: $db.llegadas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $LlegadaAnulacionesOrderingComposer
    extends Composer<_$BaseDatos, LlegadaAnulaciones> {
  $LlegadaAnulacionesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get motivo => $composableBuilder(
    column: $table.motivo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  $LlegadasOrderingComposer get llegadaId {
    final $LlegadasOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.llegadaId,
      referencedTable: $db.llegadas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $LlegadasOrderingComposer(
            $db: $db,
            $table: $db.llegadas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $LlegadaAnulacionesAnnotationComposer
    extends Composer<_$BaseDatos, LlegadaAnulaciones> {
  $LlegadaAnulacionesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get motivo =>
      $composableBuilder(column: $table.motivo, builder: (column) => column);

  GeneratedColumn<int> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  GeneratedColumn<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  $LlegadasAnnotationComposer get llegadaId {
    final $LlegadasAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.llegadaId,
      referencedTable: $db.llegadas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $LlegadasAnnotationComposer(
            $db: $db,
            $table: $db.llegadas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $LlegadaAnulacionesTableManager
    extends
        RootTableManager<
          _$BaseDatos,
          LlegadaAnulaciones,
          LlegadaAnulacione,
          $LlegadaAnulacionesFilterComposer,
          $LlegadaAnulacionesOrderingComposer,
          $LlegadaAnulacionesAnnotationComposer,
          $LlegadaAnulacionesCreateCompanionBuilder,
          $LlegadaAnulacionesUpdateCompanionBuilder,
          (LlegadaAnulacione, $LlegadaAnulacionesReferences),
          LlegadaAnulacione,
          PrefetchHooks Function({bool llegadaId})
        > {
  $LlegadaAnulacionesTableManager(_$BaseDatos db, LlegadaAnulaciones table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $LlegadaAnulacionesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $LlegadaAnulacionesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $LlegadaAnulacionesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> llegadaId = const Value.absent(),
                Value<String> motivo = const Value.absent(),
                Value<int> fecha = const Value.absent(),
                Value<int> creadoEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LlegadaAnulacionesCompanion(
                id: id,
                llegadaId: llegadaId,
                motivo: motivo,
                fecha: fecha,
                creadoEn: creadoEn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String llegadaId,
                required String motivo,
                required int fecha,
                required int creadoEn,
                Value<int> rowid = const Value.absent(),
              }) => LlegadaAnulacionesCompanion.insert(
                id: id,
                llegadaId: llegadaId,
                motivo: motivo,
                fecha: fecha,
                creadoEn: creadoEn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<LlegadaAnulaciones, LlegadaAnulacione>(table),
                  $LlegadaAnulacionesReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({llegadaId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (llegadaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.llegadaId,
                        referencedTable: $LlegadaAnulacionesReferences
                            ._llegadaIdTable(db),
                        referencedColumn: $LlegadaAnulacionesReferences
                            ._llegadaIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $LlegadaAnulacionesProcessedTableManager =
    ProcessedTableManager<
      _$BaseDatos,
      LlegadaAnulaciones,
      LlegadaAnulacione,
      $LlegadaAnulacionesFilterComposer,
      $LlegadaAnulacionesOrderingComposer,
      $LlegadaAnulacionesAnnotationComposer,
      $LlegadaAnulacionesCreateCompanionBuilder,
      $LlegadaAnulacionesUpdateCompanionBuilder,
      (LlegadaAnulacione, $LlegadaAnulacionesReferences),
      LlegadaAnulacione,
      PrefetchHooks Function({bool llegadaId})
    >;

class $BaseDatosManager {
  final _$BaseDatos _db;
  $BaseDatosManager(this._db);
  $ProductosTableManager get productos =>
      $ProductosTableManager(_db, _db.productos);
  $ConteosTableManager get conteos => $ConteosTableManager(_db, _db.conteos);
  $CuentasTableManager get cuentas => $CuentasTableManager(_db, _db.cuentas);
  $PreciosTableManager get precios => $PreciosTableManager(_db, _db.precios);
  $MovimientosTableManager get movimientos =>
      $MovimientosTableManager(_db, _db.movimientos);
  $MediosPagoTableManager get mediosPago =>
      $MediosPagoTableManager(_db, _db.mediosPago);
  $CobroFiadosTableManager get cobroFiados =>
      $CobroFiadosTableManager(_db, _db.cobroFiados);
  $AjustesTableManager get ajustes => $AjustesTableManager(_db, _db.ajustes);
  $ConteosCajaTableManager get conteosCaja =>
      $ConteosCajaTableManager(_db, _db.conteosCaja);
  $ConteoBilletesTableManager get conteoBilletes =>
      $ConteoBilletesTableManager(_db, _db.conteoBilletes);
  $PagosVentaTableManager get pagosVenta =>
      $PagosVentaTableManager(_db, _db.pagosVenta);
  $PreciosReferenciaTableManager get preciosReferencia =>
      $PreciosReferenciaTableManager(_db, _db.preciosReferencia);
  $PlataCajonTableManager get plataCajon =>
      $PlataCajonTableManager(_db, _db.plataCajon);
  $PlataCajonBilletesTableManager get plataCajonBilletes =>
      $PlataCajonBilletesTableManager(_db, _db.plataCajonBilletes);
  $PausasTableManager get pausas => $PausasTableManager(_db, _db.pausas);
  $PedidosTableManager get pedidos => $PedidosTableManager(_db, _db.pedidos);
  $PedidoLineasTableManager get pedidoLineas =>
      $PedidoLineasTableManager(_db, _db.pedidoLineas);
  $PedidoCancelacionesTableManager get pedidoCancelaciones =>
      $PedidoCancelacionesTableManager(_db, _db.pedidoCancelaciones);
  $LlegadasTableManager get llegadas =>
      $LlegadasTableManager(_db, _db.llegadas);
  $LlegadaLineasTableManager get llegadaLineas =>
      $LlegadaLineasTableManager(_db, _db.llegadaLineas);
  $LlegadaAnulacionesTableManager get llegadaAnulaciones =>
      $LlegadaAnulacionesTableManager(_db, _db.llegadaAnulaciones);
}

class HistorialPreciosResult {
  final String id;
  final String tipo;
  final int centavos;
  final int vigenteDesde;
  final String usuario;
  final String? fuente;
  final String? confianza;
  final int creadoEn;
  HistorialPreciosResult({
    required this.id,
    required this.tipo,
    required this.centavos,
    required this.vigenteDesde,
    required this.usuario,
    this.fuente,
    this.confianza,
    required this.creadoEn,
  });
}
