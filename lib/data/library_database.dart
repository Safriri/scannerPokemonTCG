import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../core/card.dart' as model;
import '../core/pricing.dart';
import '../core/grading.dart';

part 'library_database.g.dart';

@DataClassName('LibraryRow')
class LibraryEntries extends Table {
  TextColumn get cardId => text()();
  TextColumn get variant => text()();
  TextColumn get cardJson => text()();
  IntColumn get quantity => integer().withDefault(const Constant(1))();
  DateTimeColumn get addedAt => dateTime()();
  RealColumn get savedPrice => real().nullable()();
  TextColumn get estimateJson => text().nullable()();
  @override
  Set<Column> get primaryKey => {cardId, variant};
}

class LibraryItem {
  final model.Card card;
  final model.CardVariant variant;
  final int quantity;
  final DateTime addedAt;
  final double? savedPrice;
  final GradeEstimate? estimate;
  const LibraryItem({
    required this.card,
    required this.variant,
    required this.quantity,
    required this.addedAt,
    this.savedPrice,
    this.estimate,
  });
  factory LibraryItem.fromRow(LibraryRow row) => LibraryItem(
    card: model.Card.fromJson(jsonDecode(row.cardJson) as model.Json),
    variant: model.CardVariant.values.byName(row.variant),
    quantity: row.quantity,
    addedAt: row.addedAt,
    savedPrice: row.savedPrice,
    estimate: row.estimateJson == null
        ? null
        : GradeEstimate.fromJson(
            jsonDecode(row.estimateJson!) as Map<String, dynamic>,
          ),
  );
}

@DriftDatabase(tables: [LibraryEntries])
class LibraryDatabase extends _$LibraryDatabase {
  LibraryDatabase() : super(driftDatabase(name: 'pokemon_library'));
  LibraryDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(libraryEntries, libraryEntries.estimateJson);
      }
    },
  );

  Stream<List<LibraryItem>> watchItems() =>
      select(libraryEntries)
          .watch()
          .map((rows) => rows.map(LibraryItem.fromRow).toList());

  Future<void> addCard(model.Card card, model.CardVariant variant) =>
      transaction(() async {
        final existing =
            await (select(libraryEntries)..where(
                  (t) =>
                      t.cardId.equals(card.id) & t.variant.equals(variant.name),
                ))
                .getSingleOrNull();
        if (existing != null) {
          await (update(libraryEntries)..where(
                (t) =>
                    t.cardId.equals(card.id) & t.variant.equals(variant.name),
              ))
              .write(
                LibraryEntriesCompanion(quantity: Value(existing.quantity + 1)),
              );
        } else {
          final price = PriceComparison.forCard(card, variant).current;
          await into(libraryEntries).insert(
            LibraryEntriesCompanion.insert(
              cardId: card.id,
              variant: variant.name,
              cardJson: jsonEncode(card.toJson()),
              addedAt: DateTime.now(),
              savedPrice: Value(price),
            ),
          );
        }
      });

  Future<void> updateCard(model.Card card, model.CardVariant variant) async {
    await (update(libraryEntries)..where(
          (t) => t.cardId.equals(card.id) & t.variant.equals(variant.name),
        ))
        .write(
          LibraryEntriesCompanion(cardJson: Value(jsonEncode(card.toJson()))),
        );
  }

  Future<void> saveEstimate(
    String id,
    model.CardVariant variant,
    GradeEstimate estimate,
  ) async {
    await (update(libraryEntries)
          ..where((t) => t.cardId.equals(id) & t.variant.equals(variant.name)))
        .write(
          LibraryEntriesCompanion(
            estimateJson: Value(jsonEncode(estimate.toJson())),
          ),
        );
  }

  Future<void> removeCard(String id, model.CardVariant variant) async {
    await (delete(
      libraryEntries,
    )..where((t) => t.cardId.equals(id) & t.variant.equals(variant.name))).go();
  }
}
