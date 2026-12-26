import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:scanner_pokemon_tcg/core/card.dart';

void main() {
  test('Decodifica una respuesta real de TCGdex con precios', () {
    final json = jsonDecode(
      File('test/fixtures/charizard.json').readAsStringSync(),
    ) as Json;
    final card = Card.fromJson(json);
    expect(card.id, 'base1-4');
    expect(card.officialCount, 102);
    expect(card.price?.currency, 'EUR');
    expect(card.price?.normal.trend, isNotNull);
    expect(card.pricesFor(CardVariant.holo)?.trend, 347.1);
    expect(
      Card.fromJson(card.toJson()).price?.holo.trend,
      card.price?.holo.trend,
    );
  });
  test('Admite una respuesta real sin precios de Cardmarket', () {
    final json = jsonDecode(
      File('test/fixtures/sin_precios.json').readAsStringSync(),
    ) as Json;
    final card = Card.fromJson(json);
    expect(card.price, isNull);
    expect(card.pricesFor(CardVariant.reverse), isNull);
  });
}
