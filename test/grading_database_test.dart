import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scanner_pokemon_tcg/core/card.dart' as model;
import 'package:scanner_pokemon_tcg/core/grading.dart';
import 'package:scanner_pokemon_tcg/data/library_database.dart';

void main() {
  test('Migra una biblioteca anterior y guarda la estimación', () async {
    final db = LibraryDatabase.forTesting(
      NativeDatabase.memory(
        setup: (raw) {
          raw.execute(
            'CREATE TABLE library_entries (card_id TEXT NOT NULL, variant TEXT NOT NULL, card_json TEXT NOT NULL, quantity INTEGER NOT NULL DEFAULT 1, added_at INTEGER NOT NULL, saved_price REAL, PRIMARY KEY (card_id, variant))',
          );
          raw.execute(
            """INSERT INTO library_entries VALUES ('a', 'normal', '{"id":"a","name":"Furret","localId":"136"}', 1, 1700000000, NULL)""",
          );
          raw.execute('PRAGMA user_version = 1');
        },
      ),
    );
    addTearDown(db.close);
    expect((await db.watchItems().first).single.estimate, isNull);
    await db.saveEstimate(
      'a',
      model.CardVariant.normal,
      const GradeEstimate(8, 9, ['Bordes']),
    );
    final estimate = (await db.watchItems().first).single.estimate!;
    expect((estimate.low, estimate.high), (8, 9));
    expect(estimate.reasons, ['Bordes']);
  });
}
