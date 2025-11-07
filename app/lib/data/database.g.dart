// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $DatasetsTable extends Datasets with TableInfo<$DatasetsTable, Dataset> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DatasetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
      'path', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _rowsMeta = const VerificationMeta('rows');
  @override
  late final GeneratedColumn<int> rows = GeneratedColumn<int>(
      'rows', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _colsMeta = const VerificationMeta('cols');
  @override
  late final GeneratedColumn<int> cols = GeneratedColumn<int>(
      'cols', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _lastOpenedMeta =
      const VerificationMeta('lastOpened');
  @override
  late final GeneratedColumn<DateTime> lastOpened = GeneratedColumn<DateTime>(
      'last_opened', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, name, path, rows, cols, lastOpened];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'datasets';
  @override
  VerificationContext validateIntegrity(Insertable<Dataset> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('path')) {
      context.handle(
          _pathMeta, path.isAcceptableOrUnknown(data['path']!, _pathMeta));
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('rows')) {
      context.handle(
          _rowsMeta, rows.isAcceptableOrUnknown(data['rows']!, _rowsMeta));
    }
    if (data.containsKey('cols')) {
      context.handle(
          _colsMeta, cols.isAcceptableOrUnknown(data['cols']!, _colsMeta));
    }
    if (data.containsKey('last_opened')) {
      context.handle(
          _lastOpenedMeta,
          lastOpened.isAcceptableOrUnknown(
              data['last_opened']!, _lastOpenedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Dataset map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Dataset(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      path: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}path'])!,
      rows: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}rows']),
      cols: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}cols']),
      lastOpened: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}last_opened']),
    );
  }

  @override
  $DatasetsTable createAlias(String alias) {
    return $DatasetsTable(attachedDatabase, alias);
  }
}

class Dataset extends DataClass implements Insertable<Dataset> {
  final int id;
  final String name;
  final String path;
  final int? rows;
  final int? cols;
  final DateTime? lastOpened;
  const Dataset(
      {required this.id,
      required this.name,
      required this.path,
      this.rows,
      this.cols,
      this.lastOpened});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['path'] = Variable<String>(path);
    if (!nullToAbsent || rows != null) {
      map['rows'] = Variable<int>(rows);
    }
    if (!nullToAbsent || cols != null) {
      map['cols'] = Variable<int>(cols);
    }
    if (!nullToAbsent || lastOpened != null) {
      map['last_opened'] = Variable<DateTime>(lastOpened);
    }
    return map;
  }

  DatasetsCompanion toCompanion(bool nullToAbsent) {
    return DatasetsCompanion(
      id: Value(id),
      name: Value(name),
      path: Value(path),
      rows: rows == null && nullToAbsent ? const Value.absent() : Value(rows),
      cols: cols == null && nullToAbsent ? const Value.absent() : Value(cols),
      lastOpened: lastOpened == null && nullToAbsent
          ? const Value.absent()
          : Value(lastOpened),
    );
  }

  factory Dataset.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Dataset(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      path: serializer.fromJson<String>(json['path']),
      rows: serializer.fromJson<int?>(json['rows']),
      cols: serializer.fromJson<int?>(json['cols']),
      lastOpened: serializer.fromJson<DateTime?>(json['lastOpened']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'path': serializer.toJson<String>(path),
      'rows': serializer.toJson<int?>(rows),
      'cols': serializer.toJson<int?>(cols),
      'lastOpened': serializer.toJson<DateTime?>(lastOpened),
    };
  }

  Dataset copyWith(
          {int? id,
          String? name,
          String? path,
          Value<int?> rows = const Value.absent(),
          Value<int?> cols = const Value.absent(),
          Value<DateTime?> lastOpened = const Value.absent()}) =>
      Dataset(
        id: id ?? this.id,
        name: name ?? this.name,
        path: path ?? this.path,
        rows: rows.present ? rows.value : this.rows,
        cols: cols.present ? cols.value : this.cols,
        lastOpened: lastOpened.present ? lastOpened.value : this.lastOpened,
      );
  Dataset copyWithCompanion(DatasetsCompanion data) {
    return Dataset(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      path: data.path.present ? data.path.value : this.path,
      rows: data.rows.present ? data.rows.value : this.rows,
      cols: data.cols.present ? data.cols.value : this.cols,
      lastOpened:
          data.lastOpened.present ? data.lastOpened.value : this.lastOpened,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Dataset(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('path: $path, ')
          ..write('rows: $rows, ')
          ..write('cols: $cols, ')
          ..write('lastOpened: $lastOpened')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, path, rows, cols, lastOpened);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Dataset &&
          other.id == this.id &&
          other.name == this.name &&
          other.path == this.path &&
          other.rows == this.rows &&
          other.cols == this.cols &&
          other.lastOpened == this.lastOpened);
}

class DatasetsCompanion extends UpdateCompanion<Dataset> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> path;
  final Value<int?> rows;
  final Value<int?> cols;
  final Value<DateTime?> lastOpened;
  const DatasetsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.path = const Value.absent(),
    this.rows = const Value.absent(),
    this.cols = const Value.absent(),
    this.lastOpened = const Value.absent(),
  });
  DatasetsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String path,
    this.rows = const Value.absent(),
    this.cols = const Value.absent(),
    this.lastOpened = const Value.absent(),
  })  : name = Value(name),
        path = Value(path);
  static Insertable<Dataset> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? path,
    Expression<int>? rows,
    Expression<int>? cols,
    Expression<DateTime>? lastOpened,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (path != null) 'path': path,
      if (rows != null) 'rows': rows,
      if (cols != null) 'cols': cols,
      if (lastOpened != null) 'last_opened': lastOpened,
    });
  }

  DatasetsCompanion copyWith(
      {Value<int>? id,
      Value<String>? name,
      Value<String>? path,
      Value<int?>? rows,
      Value<int?>? cols,
      Value<DateTime?>? lastOpened}) {
    return DatasetsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      path: path ?? this.path,
      rows: rows ?? this.rows,
      cols: cols ?? this.cols,
      lastOpened: lastOpened ?? this.lastOpened,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (rows.present) {
      map['rows'] = Variable<int>(rows.value);
    }
    if (cols.present) {
      map['cols'] = Variable<int>(cols.value);
    }
    if (lastOpened.present) {
      map['last_opened'] = Variable<DateTime>(lastOpened.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DatasetsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('path: $path, ')
          ..write('rows: $rows, ')
          ..write('cols: $cols, ')
          ..write('lastOpened: $lastOpened')
          ..write(')'))
        .toString();
  }
}

class $DatasetColumnsTable extends DatasetColumns
    with TableInfo<$DatasetColumnsTable, DatasetColumn> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DatasetColumnsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _datasetIdMeta =
      const VerificationMeta('datasetId');
  @override
  late final GeneratedColumn<int> datasetId = GeneratedColumn<int>(
      'dataset_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES datasets (id)'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _inferredTypeMeta =
      const VerificationMeta('inferredType');
  @override
  late final GeneratedColumn<String> inferredType = GeneratedColumn<String>(
      'inferred_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _ordinalMeta =
      const VerificationMeta('ordinal');
  @override
  late final GeneratedColumn<int> ordinal = GeneratedColumn<int>(
      'ordinal', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, datasetId, name, inferredType, ordinal];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dataset_columns';
  @override
  VerificationContext validateIntegrity(Insertable<DatasetColumn> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('dataset_id')) {
      context.handle(_datasetIdMeta,
          datasetId.isAcceptableOrUnknown(data['dataset_id']!, _datasetIdMeta));
    } else if (isInserting) {
      context.missing(_datasetIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('inferred_type')) {
      context.handle(
          _inferredTypeMeta,
          inferredType.isAcceptableOrUnknown(
              data['inferred_type']!, _inferredTypeMeta));
    } else if (isInserting) {
      context.missing(_inferredTypeMeta);
    }
    if (data.containsKey('ordinal')) {
      context.handle(_ordinalMeta,
          ordinal.isAcceptableOrUnknown(data['ordinal']!, _ordinalMeta));
    } else if (isInserting) {
      context.missing(_ordinalMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DatasetColumn map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DatasetColumn(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      datasetId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}dataset_id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      inferredType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}inferred_type'])!,
      ordinal: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}ordinal'])!,
    );
  }

  @override
  $DatasetColumnsTable createAlias(String alias) {
    return $DatasetColumnsTable(attachedDatabase, alias);
  }
}

class DatasetColumn extends DataClass implements Insertable<DatasetColumn> {
  final int id;
  final int datasetId;
  final String name;
  final String inferredType;
  final int ordinal;
  const DatasetColumn(
      {required this.id,
      required this.datasetId,
      required this.name,
      required this.inferredType,
      required this.ordinal});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['dataset_id'] = Variable<int>(datasetId);
    map['name'] = Variable<String>(name);
    map['inferred_type'] = Variable<String>(inferredType);
    map['ordinal'] = Variable<int>(ordinal);
    return map;
  }

  DatasetColumnsCompanion toCompanion(bool nullToAbsent) {
    return DatasetColumnsCompanion(
      id: Value(id),
      datasetId: Value(datasetId),
      name: Value(name),
      inferredType: Value(inferredType),
      ordinal: Value(ordinal),
    );
  }

  factory DatasetColumn.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DatasetColumn(
      id: serializer.fromJson<int>(json['id']),
      datasetId: serializer.fromJson<int>(json['datasetId']),
      name: serializer.fromJson<String>(json['name']),
      inferredType: serializer.fromJson<String>(json['inferredType']),
      ordinal: serializer.fromJson<int>(json['ordinal']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'datasetId': serializer.toJson<int>(datasetId),
      'name': serializer.toJson<String>(name),
      'inferredType': serializer.toJson<String>(inferredType),
      'ordinal': serializer.toJson<int>(ordinal),
    };
  }

  DatasetColumn copyWith(
          {int? id,
          int? datasetId,
          String? name,
          String? inferredType,
          int? ordinal}) =>
      DatasetColumn(
        id: id ?? this.id,
        datasetId: datasetId ?? this.datasetId,
        name: name ?? this.name,
        inferredType: inferredType ?? this.inferredType,
        ordinal: ordinal ?? this.ordinal,
      );
  DatasetColumn copyWithCompanion(DatasetColumnsCompanion data) {
    return DatasetColumn(
      id: data.id.present ? data.id.value : this.id,
      datasetId: data.datasetId.present ? data.datasetId.value : this.datasetId,
      name: data.name.present ? data.name.value : this.name,
      inferredType: data.inferredType.present
          ? data.inferredType.value
          : this.inferredType,
      ordinal: data.ordinal.present ? data.ordinal.value : this.ordinal,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DatasetColumn(')
          ..write('id: $id, ')
          ..write('datasetId: $datasetId, ')
          ..write('name: $name, ')
          ..write('inferredType: $inferredType, ')
          ..write('ordinal: $ordinal')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, datasetId, name, inferredType, ordinal);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DatasetColumn &&
          other.id == this.id &&
          other.datasetId == this.datasetId &&
          other.name == this.name &&
          other.inferredType == this.inferredType &&
          other.ordinal == this.ordinal);
}

class DatasetColumnsCompanion extends UpdateCompanion<DatasetColumn> {
  final Value<int> id;
  final Value<int> datasetId;
  final Value<String> name;
  final Value<String> inferredType;
  final Value<int> ordinal;
  const DatasetColumnsCompanion({
    this.id = const Value.absent(),
    this.datasetId = const Value.absent(),
    this.name = const Value.absent(),
    this.inferredType = const Value.absent(),
    this.ordinal = const Value.absent(),
  });
  DatasetColumnsCompanion.insert({
    this.id = const Value.absent(),
    required int datasetId,
    required String name,
    required String inferredType,
    required int ordinal,
  })  : datasetId = Value(datasetId),
        name = Value(name),
        inferredType = Value(inferredType),
        ordinal = Value(ordinal);
  static Insertable<DatasetColumn> custom({
    Expression<int>? id,
    Expression<int>? datasetId,
    Expression<String>? name,
    Expression<String>? inferredType,
    Expression<int>? ordinal,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (datasetId != null) 'dataset_id': datasetId,
      if (name != null) 'name': name,
      if (inferredType != null) 'inferred_type': inferredType,
      if (ordinal != null) 'ordinal': ordinal,
    });
  }

  DatasetColumnsCompanion copyWith(
      {Value<int>? id,
      Value<int>? datasetId,
      Value<String>? name,
      Value<String>? inferredType,
      Value<int>? ordinal}) {
    return DatasetColumnsCompanion(
      id: id ?? this.id,
      datasetId: datasetId ?? this.datasetId,
      name: name ?? this.name,
      inferredType: inferredType ?? this.inferredType,
      ordinal: ordinal ?? this.ordinal,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (datasetId.present) {
      map['dataset_id'] = Variable<int>(datasetId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (inferredType.present) {
      map['inferred_type'] = Variable<String>(inferredType.value);
    }
    if (ordinal.present) {
      map['ordinal'] = Variable<int>(ordinal.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DatasetColumnsCompanion(')
          ..write('id: $id, ')
          ..write('datasetId: $datasetId, ')
          ..write('name: $name, ')
          ..write('inferredType: $inferredType, ')
          ..write('ordinal: $ordinal')
          ..write(')'))
        .toString();
  }
}

class $DatasetRowsTable extends DatasetRows
    with TableInfo<$DatasetRowsTable, DatasetRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DatasetRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _datasetIdMeta =
      const VerificationMeta('datasetId');
  @override
  late final GeneratedColumn<int> datasetId = GeneratedColumn<int>(
      'dataset_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES datasets (id)'));
  static const VerificationMeta _rawJsonMeta =
      const VerificationMeta('rawJson');
  @override
  late final GeneratedColumn<String> rawJson = GeneratedColumn<String>(
      'raw_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [id, datasetId, rawJson, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dataset_rows';
  @override
  VerificationContext validateIntegrity(Insertable<DatasetRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('dataset_id')) {
      context.handle(_datasetIdMeta,
          datasetId.isAcceptableOrUnknown(data['dataset_id']!, _datasetIdMeta));
    } else if (isInserting) {
      context.missing(_datasetIdMeta);
    }
    if (data.containsKey('raw_json')) {
      context.handle(_rawJsonMeta,
          rawJson.isAcceptableOrUnknown(data['raw_json']!, _rawJsonMeta));
    } else if (isInserting) {
      context.missing(_rawJsonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DatasetRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DatasetRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      datasetId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}dataset_id'])!,
      rawJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}raw_json'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $DatasetRowsTable createAlias(String alias) {
    return $DatasetRowsTable(attachedDatabase, alias);
  }
}

class DatasetRow extends DataClass implements Insertable<DatasetRow> {
  final int id;
  final int datasetId;
  final String rawJson;
  final DateTime createdAt;
  const DatasetRow(
      {required this.id,
      required this.datasetId,
      required this.rawJson,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['dataset_id'] = Variable<int>(datasetId);
    map['raw_json'] = Variable<String>(rawJson);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  DatasetRowsCompanion toCompanion(bool nullToAbsent) {
    return DatasetRowsCompanion(
      id: Value(id),
      datasetId: Value(datasetId),
      rawJson: Value(rawJson),
      createdAt: Value(createdAt),
    );
  }

  factory DatasetRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DatasetRow(
      id: serializer.fromJson<int>(json['id']),
      datasetId: serializer.fromJson<int>(json['datasetId']),
      rawJson: serializer.fromJson<String>(json['rawJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'datasetId': serializer.toJson<int>(datasetId),
      'rawJson': serializer.toJson<String>(rawJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  DatasetRow copyWith(
          {int? id, int? datasetId, String? rawJson, DateTime? createdAt}) =>
      DatasetRow(
        id: id ?? this.id,
        datasetId: datasetId ?? this.datasetId,
        rawJson: rawJson ?? this.rawJson,
        createdAt: createdAt ?? this.createdAt,
      );
  DatasetRow copyWithCompanion(DatasetRowsCompanion data) {
    return DatasetRow(
      id: data.id.present ? data.id.value : this.id,
      datasetId: data.datasetId.present ? data.datasetId.value : this.datasetId,
      rawJson: data.rawJson.present ? data.rawJson.value : this.rawJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DatasetRow(')
          ..write('id: $id, ')
          ..write('datasetId: $datasetId, ')
          ..write('rawJson: $rawJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, datasetId, rawJson, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DatasetRow &&
          other.id == this.id &&
          other.datasetId == this.datasetId &&
          other.rawJson == this.rawJson &&
          other.createdAt == this.createdAt);
}

class DatasetRowsCompanion extends UpdateCompanion<DatasetRow> {
  final Value<int> id;
  final Value<int> datasetId;
  final Value<String> rawJson;
  final Value<DateTime> createdAt;
  const DatasetRowsCompanion({
    this.id = const Value.absent(),
    this.datasetId = const Value.absent(),
    this.rawJson = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  DatasetRowsCompanion.insert({
    this.id = const Value.absent(),
    required int datasetId,
    required String rawJson,
    this.createdAt = const Value.absent(),
  })  : datasetId = Value(datasetId),
        rawJson = Value(rawJson);
  static Insertable<DatasetRow> custom({
    Expression<int>? id,
    Expression<int>? datasetId,
    Expression<String>? rawJson,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (datasetId != null) 'dataset_id': datasetId,
      if (rawJson != null) 'raw_json': rawJson,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  DatasetRowsCompanion copyWith(
      {Value<int>? id,
      Value<int>? datasetId,
      Value<String>? rawJson,
      Value<DateTime>? createdAt}) {
    return DatasetRowsCompanion(
      id: id ?? this.id,
      datasetId: datasetId ?? this.datasetId,
      rawJson: rawJson ?? this.rawJson,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (datasetId.present) {
      map['dataset_id'] = Variable<int>(datasetId.value);
    }
    if (rawJson.present) {
      map['raw_json'] = Variable<String>(rawJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DatasetRowsCompanion(')
          ..write('id: $id, ')
          ..write('datasetId: $datasetId, ')
          ..write('rawJson: $rawJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $DatasetsTable datasets = $DatasetsTable(this);
  late final $DatasetColumnsTable datasetColumns = $DatasetColumnsTable(this);
  late final $DatasetRowsTable datasetRows = $DatasetRowsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities =>
      [datasets, datasetColumns, datasetRows];
}

typedef $$DatasetsTableCreateCompanionBuilder = DatasetsCompanion Function({
  Value<int> id,
  required String name,
  required String path,
  Value<int?> rows,
  Value<int?> cols,
  Value<DateTime?> lastOpened,
});
typedef $$DatasetsTableUpdateCompanionBuilder = DatasetsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> path,
  Value<int?> rows,
  Value<int?> cols,
  Value<DateTime?> lastOpened,
});

final class $$DatasetsTableReferences
    extends BaseReferences<_$AppDatabase, $DatasetsTable, Dataset> {
  $$DatasetsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$DatasetColumnsTable, List<DatasetColumn>>
      _datasetColumnsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.datasetColumns,
              aliasName: $_aliasNameGenerator(
                  db.datasets.id, db.datasetColumns.datasetId));

  $$DatasetColumnsTableProcessedTableManager get datasetColumnsRefs {
    final manager = $$DatasetColumnsTableTableManager($_db, $_db.datasetColumns)
        .filter((f) => f.datasetId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_datasetColumnsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$DatasetRowsTable, List<DatasetRow>>
      _datasetRowsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
          db.datasetRows,
          aliasName:
              $_aliasNameGenerator(db.datasets.id, db.datasetRows.datasetId));

  $$DatasetRowsTableProcessedTableManager get datasetRowsRefs {
    final manager = $$DatasetRowsTableTableManager($_db, $_db.datasetRows)
        .filter((f) => f.datasetId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_datasetRowsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$DatasetsTableFilterComposer
    extends Composer<_$AppDatabase, $DatasetsTable> {
  $$DatasetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get path => $composableBuilder(
      column: $table.path, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get rows => $composableBuilder(
      column: $table.rows, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get cols => $composableBuilder(
      column: $table.cols, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastOpened => $composableBuilder(
      column: $table.lastOpened, builder: (column) => ColumnFilters(column));

  Expression<bool> datasetColumnsRefs(
      Expression<bool> Function($$DatasetColumnsTableFilterComposer f) f) {
    final $$DatasetColumnsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.datasetColumns,
        getReferencedColumn: (t) => t.datasetId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DatasetColumnsTableFilterComposer(
              $db: $db,
              $table: $db.datasetColumns,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> datasetRowsRefs(
      Expression<bool> Function($$DatasetRowsTableFilterComposer f) f) {
    final $$DatasetRowsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.datasetRows,
        getReferencedColumn: (t) => t.datasetId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DatasetRowsTableFilterComposer(
              $db: $db,
              $table: $db.datasetRows,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$DatasetsTableOrderingComposer
    extends Composer<_$AppDatabase, $DatasetsTable> {
  $$DatasetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get path => $composableBuilder(
      column: $table.path, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get rows => $composableBuilder(
      column: $table.rows, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get cols => $composableBuilder(
      column: $table.cols, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastOpened => $composableBuilder(
      column: $table.lastOpened, builder: (column) => ColumnOrderings(column));
}

class $$DatasetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DatasetsTable> {
  $$DatasetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<int> get rows =>
      $composableBuilder(column: $table.rows, builder: (column) => column);

  GeneratedColumn<int> get cols =>
      $composableBuilder(column: $table.cols, builder: (column) => column);

  GeneratedColumn<DateTime> get lastOpened => $composableBuilder(
      column: $table.lastOpened, builder: (column) => column);

  Expression<T> datasetColumnsRefs<T extends Object>(
      Expression<T> Function($$DatasetColumnsTableAnnotationComposer a) f) {
    final $$DatasetColumnsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.datasetColumns,
        getReferencedColumn: (t) => t.datasetId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DatasetColumnsTableAnnotationComposer(
              $db: $db,
              $table: $db.datasetColumns,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> datasetRowsRefs<T extends Object>(
      Expression<T> Function($$DatasetRowsTableAnnotationComposer a) f) {
    final $$DatasetRowsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.datasetRows,
        getReferencedColumn: (t) => t.datasetId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DatasetRowsTableAnnotationComposer(
              $db: $db,
              $table: $db.datasetRows,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$DatasetsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $DatasetsTable,
    Dataset,
    $$DatasetsTableFilterComposer,
    $$DatasetsTableOrderingComposer,
    $$DatasetsTableAnnotationComposer,
    $$DatasetsTableCreateCompanionBuilder,
    $$DatasetsTableUpdateCompanionBuilder,
    (Dataset, $$DatasetsTableReferences),
    Dataset,
    PrefetchHooks Function({bool datasetColumnsRefs, bool datasetRowsRefs})> {
  $$DatasetsTableTableManager(_$AppDatabase db, $DatasetsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DatasetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DatasetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DatasetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> path = const Value.absent(),
            Value<int?> rows = const Value.absent(),
            Value<int?> cols = const Value.absent(),
            Value<DateTime?> lastOpened = const Value.absent(),
          }) =>
              DatasetsCompanion(
            id: id,
            name: name,
            path: path,
            rows: rows,
            cols: cols,
            lastOpened: lastOpened,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
            required String path,
            Value<int?> rows = const Value.absent(),
            Value<int?> cols = const Value.absent(),
            Value<DateTime?> lastOpened = const Value.absent(),
          }) =>
              DatasetsCompanion.insert(
            id: id,
            name: name,
            path: path,
            rows: rows,
            cols: cols,
            lastOpened: lastOpened,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$DatasetsTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: (
              {datasetColumnsRefs = false, datasetRowsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (datasetColumnsRefs) db.datasetColumns,
                if (datasetRowsRefs) db.datasetRows
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (datasetColumnsRefs)
                    await $_getPrefetchedData<Dataset, $DatasetsTable,
                            DatasetColumn>(
                        currentTable: table,
                        referencedTable: $$DatasetsTableReferences
                            ._datasetColumnsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$DatasetsTableReferences(db, table, p0)
                                .datasetColumnsRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.datasetId == item.id),
                        typedResults: items),
                  if (datasetRowsRefs)
                    await $_getPrefetchedData<Dataset, $DatasetsTable,
                            DatasetRow>(
                        currentTable: table,
                        referencedTable:
                            $$DatasetsTableReferences._datasetRowsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$DatasetsTableReferences(db, table, p0)
                                .datasetRowsRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.datasetId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$DatasetsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $DatasetsTable,
    Dataset,
    $$DatasetsTableFilterComposer,
    $$DatasetsTableOrderingComposer,
    $$DatasetsTableAnnotationComposer,
    $$DatasetsTableCreateCompanionBuilder,
    $$DatasetsTableUpdateCompanionBuilder,
    (Dataset, $$DatasetsTableReferences),
    Dataset,
    PrefetchHooks Function({bool datasetColumnsRefs, bool datasetRowsRefs})>;
typedef $$DatasetColumnsTableCreateCompanionBuilder = DatasetColumnsCompanion
    Function({
  Value<int> id,
  required int datasetId,
  required String name,
  required String inferredType,
  required int ordinal,
});
typedef $$DatasetColumnsTableUpdateCompanionBuilder = DatasetColumnsCompanion
    Function({
  Value<int> id,
  Value<int> datasetId,
  Value<String> name,
  Value<String> inferredType,
  Value<int> ordinal,
});

final class $$DatasetColumnsTableReferences
    extends BaseReferences<_$AppDatabase, $DatasetColumnsTable, DatasetColumn> {
  $$DatasetColumnsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $DatasetsTable _datasetIdTable(_$AppDatabase db) =>
      db.datasets.createAlias(
          $_aliasNameGenerator(db.datasetColumns.datasetId, db.datasets.id));

  $$DatasetsTableProcessedTableManager get datasetId {
    final $_column = $_itemColumn<int>('dataset_id')!;

    final manager = $$DatasetsTableTableManager($_db, $_db.datasets)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_datasetIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$DatasetColumnsTableFilterComposer
    extends Composer<_$AppDatabase, $DatasetColumnsTable> {
  $$DatasetColumnsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get inferredType => $composableBuilder(
      column: $table.inferredType, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get ordinal => $composableBuilder(
      column: $table.ordinal, builder: (column) => ColumnFilters(column));

  $$DatasetsTableFilterComposer get datasetId {
    final $$DatasetsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.datasetId,
        referencedTable: $db.datasets,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DatasetsTableFilterComposer(
              $db: $db,
              $table: $db.datasets,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$DatasetColumnsTableOrderingComposer
    extends Composer<_$AppDatabase, $DatasetColumnsTable> {
  $$DatasetColumnsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get inferredType => $composableBuilder(
      column: $table.inferredType,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get ordinal => $composableBuilder(
      column: $table.ordinal, builder: (column) => ColumnOrderings(column));

  $$DatasetsTableOrderingComposer get datasetId {
    final $$DatasetsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.datasetId,
        referencedTable: $db.datasets,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DatasetsTableOrderingComposer(
              $db: $db,
              $table: $db.datasets,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$DatasetColumnsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DatasetColumnsTable> {
  $$DatasetColumnsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get inferredType => $composableBuilder(
      column: $table.inferredType, builder: (column) => column);

  GeneratedColumn<int> get ordinal =>
      $composableBuilder(column: $table.ordinal, builder: (column) => column);

  $$DatasetsTableAnnotationComposer get datasetId {
    final $$DatasetsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.datasetId,
        referencedTable: $db.datasets,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DatasetsTableAnnotationComposer(
              $db: $db,
              $table: $db.datasets,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$DatasetColumnsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $DatasetColumnsTable,
    DatasetColumn,
    $$DatasetColumnsTableFilterComposer,
    $$DatasetColumnsTableOrderingComposer,
    $$DatasetColumnsTableAnnotationComposer,
    $$DatasetColumnsTableCreateCompanionBuilder,
    $$DatasetColumnsTableUpdateCompanionBuilder,
    (DatasetColumn, $$DatasetColumnsTableReferences),
    DatasetColumn,
    PrefetchHooks Function({bool datasetId})> {
  $$DatasetColumnsTableTableManager(
      _$AppDatabase db, $DatasetColumnsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DatasetColumnsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DatasetColumnsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DatasetColumnsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> datasetId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> inferredType = const Value.absent(),
            Value<int> ordinal = const Value.absent(),
          }) =>
              DatasetColumnsCompanion(
            id: id,
            datasetId: datasetId,
            name: name,
            inferredType: inferredType,
            ordinal: ordinal,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int datasetId,
            required String name,
            required String inferredType,
            required int ordinal,
          }) =>
              DatasetColumnsCompanion.insert(
            id: id,
            datasetId: datasetId,
            name: name,
            inferredType: inferredType,
            ordinal: ordinal,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$DatasetColumnsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({datasetId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                      dynamic>>(state) {
                if (datasetId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.datasetId,
                    referencedTable:
                        $$DatasetColumnsTableReferences._datasetIdTable(db),
                    referencedColumn:
                        $$DatasetColumnsTableReferences._datasetIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$DatasetColumnsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $DatasetColumnsTable,
    DatasetColumn,
    $$DatasetColumnsTableFilterComposer,
    $$DatasetColumnsTableOrderingComposer,
    $$DatasetColumnsTableAnnotationComposer,
    $$DatasetColumnsTableCreateCompanionBuilder,
    $$DatasetColumnsTableUpdateCompanionBuilder,
    (DatasetColumn, $$DatasetColumnsTableReferences),
    DatasetColumn,
    PrefetchHooks Function({bool datasetId})>;
typedef $$DatasetRowsTableCreateCompanionBuilder = DatasetRowsCompanion
    Function({
  Value<int> id,
  required int datasetId,
  required String rawJson,
  Value<DateTime> createdAt,
});
typedef $$DatasetRowsTableUpdateCompanionBuilder = DatasetRowsCompanion
    Function({
  Value<int> id,
  Value<int> datasetId,
  Value<String> rawJson,
  Value<DateTime> createdAt,
});

final class $$DatasetRowsTableReferences
    extends BaseReferences<_$AppDatabase, $DatasetRowsTable, DatasetRow> {
  $$DatasetRowsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $DatasetsTable _datasetIdTable(_$AppDatabase db) =>
      db.datasets.createAlias(
          $_aliasNameGenerator(db.datasetRows.datasetId, db.datasets.id));

  $$DatasetsTableProcessedTableManager get datasetId {
    final $_column = $_itemColumn<int>('dataset_id')!;

    final manager = $$DatasetsTableTableManager($_db, $_db.datasets)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_datasetIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$DatasetRowsTableFilterComposer
    extends Composer<_$AppDatabase, $DatasetRowsTable> {
  $$DatasetRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get rawJson => $composableBuilder(
      column: $table.rawJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  $$DatasetsTableFilterComposer get datasetId {
    final $$DatasetsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.datasetId,
        referencedTable: $db.datasets,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DatasetsTableFilterComposer(
              $db: $db,
              $table: $db.datasets,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$DatasetRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $DatasetRowsTable> {
  $$DatasetRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get rawJson => $composableBuilder(
      column: $table.rawJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  $$DatasetsTableOrderingComposer get datasetId {
    final $$DatasetsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.datasetId,
        referencedTable: $db.datasets,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DatasetsTableOrderingComposer(
              $db: $db,
              $table: $db.datasets,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$DatasetRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DatasetRowsTable> {
  $$DatasetRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get rawJson =>
      $composableBuilder(column: $table.rawJson, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$DatasetsTableAnnotationComposer get datasetId {
    final $$DatasetsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.datasetId,
        referencedTable: $db.datasets,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DatasetsTableAnnotationComposer(
              $db: $db,
              $table: $db.datasets,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$DatasetRowsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $DatasetRowsTable,
    DatasetRow,
    $$DatasetRowsTableFilterComposer,
    $$DatasetRowsTableOrderingComposer,
    $$DatasetRowsTableAnnotationComposer,
    $$DatasetRowsTableCreateCompanionBuilder,
    $$DatasetRowsTableUpdateCompanionBuilder,
    (DatasetRow, $$DatasetRowsTableReferences),
    DatasetRow,
    PrefetchHooks Function({bool datasetId})> {
  $$DatasetRowsTableTableManager(_$AppDatabase db, $DatasetRowsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DatasetRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DatasetRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DatasetRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> datasetId = const Value.absent(),
            Value<String> rawJson = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              DatasetRowsCompanion(
            id: id,
            datasetId: datasetId,
            rawJson: rawJson,
            createdAt: createdAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int datasetId,
            required String rawJson,
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              DatasetRowsCompanion.insert(
            id: id,
            datasetId: datasetId,
            rawJson: rawJson,
            createdAt: createdAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$DatasetRowsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({datasetId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                      dynamic>>(state) {
                if (datasetId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.datasetId,
                    referencedTable:
                        $$DatasetRowsTableReferences._datasetIdTable(db),
                    referencedColumn:
                        $$DatasetRowsTableReferences._datasetIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$DatasetRowsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $DatasetRowsTable,
    DatasetRow,
    $$DatasetRowsTableFilterComposer,
    $$DatasetRowsTableOrderingComposer,
    $$DatasetRowsTableAnnotationComposer,
    $$DatasetRowsTableCreateCompanionBuilder,
    $$DatasetRowsTableUpdateCompanionBuilder,
    (DatasetRow, $$DatasetRowsTableReferences),
    DatasetRow,
    PrefetchHooks Function({bool datasetId})>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$DatasetsTableTableManager get datasets =>
      $$DatasetsTableTableManager(_db, _db.datasets);
  $$DatasetColumnsTableTableManager get datasetColumns =>
      $$DatasetColumnsTableTableManager(_db, _db.datasetColumns);
  $$DatasetRowsTableTableManager get datasetRows =>
      $$DatasetRowsTableTableManager(_db, _db.datasetRows);
}
