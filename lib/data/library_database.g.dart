// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'library_database.dart';

// ignore_for_file: type=lint
class $LibraryEntriesTable extends LibraryEntries
    with TableInfo<$LibraryEntriesTable, LibraryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LibraryEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<String> cardId = GeneratedColumn<String>(
    'card_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _variantMeta = const VerificationMeta(
    'variant',
  );
  @override
  late final GeneratedColumn<String> variant = GeneratedColumn<String>(
    'variant',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cardJsonMeta = const VerificationMeta(
    'cardJson',
  );
  @override
  late final GeneratedColumn<String> cardJson = GeneratedColumn<String>(
    'card_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<int> quantity = GeneratedColumn<int>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _savedPriceMeta = const VerificationMeta(
    'savedPrice',
  );
  @override
  late final GeneratedColumn<double> savedPrice = GeneratedColumn<double>(
    'saved_price',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _estimateJsonMeta = const VerificationMeta(
    'estimateJson',
  );
  @override
  late final GeneratedColumn<String> estimateJson = GeneratedColumn<String>(
    'estimate_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    cardId,
    variant,
    cardJson,
    quantity,
    addedAt,
    savedPrice,
    estimateJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'library_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<LibraryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('card_id')) {
      context.handle(
        _cardIdMeta,
        cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cardIdMeta);
    }
    if (data.containsKey('variant')) {
      context.handle(
        _variantMeta,
        variant.isAcceptableOrUnknown(data['variant']!, _variantMeta),
      );
    } else if (isInserting) {
      context.missing(_variantMeta);
    }
    if (data.containsKey('card_json')) {
      context.handle(
        _cardJsonMeta,
        cardJson.isAcceptableOrUnknown(data['card_json']!, _cardJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_cardJsonMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    if (data.containsKey('saved_price')) {
      context.handle(
        _savedPriceMeta,
        savedPrice.isAcceptableOrUnknown(data['saved_price']!, _savedPriceMeta),
      );
    }
    if (data.containsKey('estimate_json')) {
      context.handle(
        _estimateJsonMeta,
        estimateJson.isAcceptableOrUnknown(
          data['estimate_json']!,
          _estimateJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {cardId, variant};
  @override
  LibraryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LibraryRow(
      cardId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}card_id'],
      )!,
      variant: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}variant'],
      )!,
      cardJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}card_json'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity'],
      )!,
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
      savedPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}saved_price'],
      ),
      estimateJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}estimate_json'],
      ),
    );
  }

  @override
  $LibraryEntriesTable createAlias(String alias) {
    return $LibraryEntriesTable(attachedDatabase, alias);
  }
}

class LibraryRow extends DataClass implements Insertable<LibraryRow> {
  final String cardId;
  final String variant;
  final String cardJson;
  final int quantity;
  final DateTime addedAt;
  final double? savedPrice;
  final String? estimateJson;
  const LibraryRow({
    required this.cardId,
    required this.variant,
    required this.cardJson,
    required this.quantity,
    required this.addedAt,
    this.savedPrice,
    this.estimateJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['card_id'] = Variable<String>(cardId);
    map['variant'] = Variable<String>(variant);
    map['card_json'] = Variable<String>(cardJson);
    map['quantity'] = Variable<int>(quantity);
    map['added_at'] = Variable<DateTime>(addedAt);
    if (!nullToAbsent || savedPrice != null) {
      map['saved_price'] = Variable<double>(savedPrice);
    }
    if (!nullToAbsent || estimateJson != null) {
      map['estimate_json'] = Variable<String>(estimateJson);
    }
    return map;
  }

  LibraryEntriesCompanion toCompanion(bool nullToAbsent) {
    return LibraryEntriesCompanion(
      cardId: Value(cardId),
      variant: Value(variant),
      cardJson: Value(cardJson),
      quantity: Value(quantity),
      addedAt: Value(addedAt),
      savedPrice: savedPrice == null && nullToAbsent
          ? const Value.absent()
          : Value(savedPrice),
      estimateJson: estimateJson == null && nullToAbsent
          ? const Value.absent()
          : Value(estimateJson),
    );
  }

  factory LibraryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LibraryRow(
      cardId: serializer.fromJson<String>(json['cardId']),
      variant: serializer.fromJson<String>(json['variant']),
      cardJson: serializer.fromJson<String>(json['cardJson']),
      quantity: serializer.fromJson<int>(json['quantity']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
      savedPrice: serializer.fromJson<double?>(json['savedPrice']),
      estimateJson: serializer.fromJson<String?>(json['estimateJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'cardId': serializer.toJson<String>(cardId),
      'variant': serializer.toJson<String>(variant),
      'cardJson': serializer.toJson<String>(cardJson),
      'quantity': serializer.toJson<int>(quantity),
      'addedAt': serializer.toJson<DateTime>(addedAt),
      'savedPrice': serializer.toJson<double?>(savedPrice),
      'estimateJson': serializer.toJson<String?>(estimateJson),
    };
  }

  LibraryRow copyWith({
    String? cardId,
    String? variant,
    String? cardJson,
    int? quantity,
    DateTime? addedAt,
    Value<double?> savedPrice = const Value.absent(),
    Value<String?> estimateJson = const Value.absent(),
  }) => LibraryRow(
    cardId: cardId ?? this.cardId,
    variant: variant ?? this.variant,
    cardJson: cardJson ?? this.cardJson,
    quantity: quantity ?? this.quantity,
    addedAt: addedAt ?? this.addedAt,
    savedPrice: savedPrice.present ? savedPrice.value : this.savedPrice,
    estimateJson: estimateJson.present ? estimateJson.value : this.estimateJson,
  );
  LibraryRow copyWithCompanion(LibraryEntriesCompanion data) {
    return LibraryRow(
      cardId: data.cardId.present ? data.cardId.value : this.cardId,
      variant: data.variant.present ? data.variant.value : this.variant,
      cardJson: data.cardJson.present ? data.cardJson.value : this.cardJson,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
      savedPrice: data.savedPrice.present
          ? data.savedPrice.value
          : this.savedPrice,
      estimateJson: data.estimateJson.present
          ? data.estimateJson.value
          : this.estimateJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LibraryRow(')
          ..write('cardId: $cardId, ')
          ..write('variant: $variant, ')
          ..write('cardJson: $cardJson, ')
          ..write('quantity: $quantity, ')
          ..write('addedAt: $addedAt, ')
          ..write('savedPrice: $savedPrice, ')
          ..write('estimateJson: $estimateJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    cardId,
    variant,
    cardJson,
    quantity,
    addedAt,
    savedPrice,
    estimateJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LibraryRow &&
          other.cardId == this.cardId &&
          other.variant == this.variant &&
          other.cardJson == this.cardJson &&
          other.quantity == this.quantity &&
          other.addedAt == this.addedAt &&
          other.savedPrice == this.savedPrice &&
          other.estimateJson == this.estimateJson);
}

class LibraryEntriesCompanion extends UpdateCompanion<LibraryRow> {
  final Value<String> cardId;
  final Value<String> variant;
  final Value<String> cardJson;
  final Value<int> quantity;
  final Value<DateTime> addedAt;
  final Value<double?> savedPrice;
  final Value<String?> estimateJson;
  final Value<int> rowid;
  const LibraryEntriesCompanion({
    this.cardId = const Value.absent(),
    this.variant = const Value.absent(),
    this.cardJson = const Value.absent(),
    this.quantity = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.savedPrice = const Value.absent(),
    this.estimateJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LibraryEntriesCompanion.insert({
    required String cardId,
    required String variant,
    required String cardJson,
    this.quantity = const Value.absent(),
    required DateTime addedAt,
    this.savedPrice = const Value.absent(),
    this.estimateJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : cardId = Value(cardId),
       variant = Value(variant),
       cardJson = Value(cardJson),
       addedAt = Value(addedAt);
  static Insertable<LibraryRow> custom({
    Expression<String>? cardId,
    Expression<String>? variant,
    Expression<String>? cardJson,
    Expression<int>? quantity,
    Expression<DateTime>? addedAt,
    Expression<double>? savedPrice,
    Expression<String>? estimateJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (cardId != null) 'card_id': cardId,
      if (variant != null) 'variant': variant,
      if (cardJson != null) 'card_json': cardJson,
      if (quantity != null) 'quantity': quantity,
      if (addedAt != null) 'added_at': addedAt,
      if (savedPrice != null) 'saved_price': savedPrice,
      if (estimateJson != null) 'estimate_json': estimateJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LibraryEntriesCompanion copyWith({
    Value<String>? cardId,
    Value<String>? variant,
    Value<String>? cardJson,
    Value<int>? quantity,
    Value<DateTime>? addedAt,
    Value<double?>? savedPrice,
    Value<String?>? estimateJson,
    Value<int>? rowid,
  }) {
    return LibraryEntriesCompanion(
      cardId: cardId ?? this.cardId,
      variant: variant ?? this.variant,
      cardJson: cardJson ?? this.cardJson,
      quantity: quantity ?? this.quantity,
      addedAt: addedAt ?? this.addedAt,
      savedPrice: savedPrice ?? this.savedPrice,
      estimateJson: estimateJson ?? this.estimateJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (cardId.present) {
      map['card_id'] = Variable<String>(cardId.value);
    }
    if (variant.present) {
      map['variant'] = Variable<String>(variant.value);
    }
    if (cardJson.present) {
      map['card_json'] = Variable<String>(cardJson.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    if (savedPrice.present) {
      map['saved_price'] = Variable<double>(savedPrice.value);
    }
    if (estimateJson.present) {
      map['estimate_json'] = Variable<String>(estimateJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LibraryEntriesCompanion(')
          ..write('cardId: $cardId, ')
          ..write('variant: $variant, ')
          ..write('cardJson: $cardJson, ')
          ..write('quantity: $quantity, ')
          ..write('addedAt: $addedAt, ')
          ..write('savedPrice: $savedPrice, ')
          ..write('estimateJson: $estimateJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$LibraryDatabase extends GeneratedDatabase {
  _$LibraryDatabase(QueryExecutor e) : super(e);
  $LibraryDatabaseManager get managers => $LibraryDatabaseManager(this);
  late final $LibraryEntriesTable libraryEntries = $LibraryEntriesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [libraryEntries];
}

typedef $$LibraryEntriesTableCreateCompanionBuilder =
    LibraryEntriesCompanion Function({
      required String cardId,
      required String variant,
      required String cardJson,
      Value<int> quantity,
      required DateTime addedAt,
      Value<double?> savedPrice,
      Value<String?> estimateJson,
      Value<int> rowid,
    });
typedef $$LibraryEntriesTableUpdateCompanionBuilder =
    LibraryEntriesCompanion Function({
      Value<String> cardId,
      Value<String> variant,
      Value<String> cardJson,
      Value<int> quantity,
      Value<DateTime> addedAt,
      Value<double?> savedPrice,
      Value<String?> estimateJson,
      Value<int> rowid,
    });

class $$LibraryEntriesTableFilterComposer
    extends Composer<_$LibraryDatabase, $LibraryEntriesTable> {
  $$LibraryEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get cardId => $composableBuilder(
    column: $table.cardId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get variant => $composableBuilder(
    column: $table.variant,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cardJson => $composableBuilder(
    column: $table.cardJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get savedPrice => $composableBuilder(
    column: $table.savedPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get estimateJson => $composableBuilder(
    column: $table.estimateJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LibraryEntriesTableOrderingComposer
    extends Composer<_$LibraryDatabase, $LibraryEntriesTable> {
  $$LibraryEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get cardId => $composableBuilder(
    column: $table.cardId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get variant => $composableBuilder(
    column: $table.variant,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cardJson => $composableBuilder(
    column: $table.cardJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get savedPrice => $composableBuilder(
    column: $table.savedPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get estimateJson => $composableBuilder(
    column: $table.estimateJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LibraryEntriesTableAnnotationComposer
    extends Composer<_$LibraryDatabase, $LibraryEntriesTable> {
  $$LibraryEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get cardId =>
      $composableBuilder(column: $table.cardId, builder: (column) => column);

  GeneratedColumn<String> get variant =>
      $composableBuilder(column: $table.variant, builder: (column) => column);

  GeneratedColumn<String> get cardJson =>
      $composableBuilder(column: $table.cardJson, builder: (column) => column);

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  GeneratedColumn<double> get savedPrice => $composableBuilder(
    column: $table.savedPrice,
    builder: (column) => column,
  );

  GeneratedColumn<String> get estimateJson => $composableBuilder(
    column: $table.estimateJson,
    builder: (column) => column,
  );
}

class $$LibraryEntriesTableTableManager
    extends
        RootTableManager<
          _$LibraryDatabase,
          $LibraryEntriesTable,
          LibraryRow,
          $$LibraryEntriesTableFilterComposer,
          $$LibraryEntriesTableOrderingComposer,
          $$LibraryEntriesTableAnnotationComposer,
          $$LibraryEntriesTableCreateCompanionBuilder,
          $$LibraryEntriesTableUpdateCompanionBuilder,
          (
            LibraryRow,
            BaseReferences<_$LibraryDatabase, $LibraryEntriesTable, LibraryRow>,
          ),
          LibraryRow,
          PrefetchHooks Function()
        > {
  $$LibraryEntriesTableTableManager(
    _$LibraryDatabase db,
    $LibraryEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LibraryEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LibraryEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LibraryEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> cardId = const Value.absent(),
                Value<String> variant = const Value.absent(),
                Value<String> cardJson = const Value.absent(),
                Value<int> quantity = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
                Value<double?> savedPrice = const Value.absent(),
                Value<String?> estimateJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LibraryEntriesCompanion(
                cardId: cardId,
                variant: variant,
                cardJson: cardJson,
                quantity: quantity,
                addedAt: addedAt,
                savedPrice: savedPrice,
                estimateJson: estimateJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String cardId,
                required String variant,
                required String cardJson,
                Value<int> quantity = const Value.absent(),
                required DateTime addedAt,
                Value<double?> savedPrice = const Value.absent(),
                Value<String?> estimateJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LibraryEntriesCompanion.insert(
                cardId: cardId,
                variant: variant,
                cardJson: cardJson,
                quantity: quantity,
                addedAt: addedAt,
                savedPrice: savedPrice,
                estimateJson: estimateJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LibraryEntriesTable, LibraryRow>(table),
                  BaseReferences<
                    _$LibraryDatabase,
                    $LibraryEntriesTable,
                    LibraryRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LibraryEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$LibraryDatabase,
      $LibraryEntriesTable,
      LibraryRow,
      $$LibraryEntriesTableFilterComposer,
      $$LibraryEntriesTableOrderingComposer,
      $$LibraryEntriesTableAnnotationComposer,
      $$LibraryEntriesTableCreateCompanionBuilder,
      $$LibraryEntriesTableUpdateCompanionBuilder,
      (
        LibraryRow,
        BaseReferences<_$LibraryDatabase, $LibraryEntriesTable, LibraryRow>,
      ),
      LibraryRow,
      PrefetchHooks Function()
    >;

class $LibraryDatabaseManager {
  final _$LibraryDatabase _db;
  $LibraryDatabaseManager(this._db);
  $$LibraryEntriesTableTableManager get libraryEntries =>
      $$LibraryEntriesTableTableManager(_db, _db.libraryEntries);
}
