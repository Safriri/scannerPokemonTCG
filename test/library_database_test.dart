import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scanner_pokemon_tcg/core/card.dart' as model;
import 'package:scanner_pokemon_tcg/data/library_database.dart';

void main() {
  test('Conserva las cartas al cerrar y abrir SQLite', () async {
    final dir = await Directory.systemTemp.createTemp('tcg_library');
    final file = File('${dir.path}/library.sqlite');
    try {
      final first = LibraryDatabase.forTesting(NativeDatabase(file));
      await first.addCard(
        const model.Card(id: 'a', name: 'Furret', localId: '136'),
        model.CardVariant.normal,
      );
      await first.close();
      final second = LibraryDatabase.forTesting(NativeDatabase(file));
      expect((await second.watchItems().first).single.card.id, 'a');
      await second.close();
    } finally {
      await dir.delete(recursive: true);
    }
  });
  test('Guarda variantes, suma duplicados y elimina una entrada', () async {
    final db = LibraryDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    const card = model.Card(
      id: 'a',
      name: 'Furret',
      localId: '136',
      price: model.CardPrice(
        currency: 'EUR',
        normal: model.PriceMetrics(trend: 2.5),
      ),
    );
    await db.addCard(card, model.CardVariant.normal);
    await db.addCard(card, model.CardVariant.normal);
    await db.addCard(card, model.CardVariant.reverse);
    final items = await db.watchItems().first;
    expect(items.length, 2);
    final normal = items.singleWhere(
      (e) => e.variant == model.CardVariant.normal,
    );
    expect(normal.quantity, 2);
    expect(normal.savedPrice, 2.5);
    await db.updateCard(
      const model.Card(
        id: 'a',
        name: 'Furret',
        localId: '136',
        price: model.CardPrice(
          currency: 'EUR',
          normal: model.PriceMetrics(trend: 5),
        ),
      ),
      model.CardVariant.normal,
    );
    expect(
      (await db.watchItems().first)
          .singleWhere((e) => e.variant == model.CardVariant.normal)
          .savedPrice,
      2.5,
    );
    expect(
      items
          .singleWhere((e) => e.variant == model.CardVariant.reverse)
          .savedPrice,
      isNull,
    );
    await db.removeCard('a', model.CardVariant.normal);
    expect((await db.watchItems().first).length, 1);
  });
}
