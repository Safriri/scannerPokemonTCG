import 'package:flutter_test/flutter_test.dart';
import 'package:scanner_pokemon_tcg/core/card.dart';
import 'package:scanner_pokemon_tcg/core/pricing.dart';

void main() {
  test('Compara precio actual con precio guardado y media mensual', () {
    const card = Card(
      id: 'a',
      name: 'A',
      localId: '1',
      price: CardPrice(
        currency: 'EUR',
        normal: PriceMetrics(trend: 12, avg30: 8),
        holo: PriceMetrics(trend: 20),
      ),
    );
    final p = PriceComparison.forCard(card, CardVariant.normal, saved: 10);
    expect(p.current, 12);
    expect(p.differenceFromSaved, 2);
    expect(p.percentFromSaved, 20);
    expect(p.percentFromMonth, 50);
    expect(PriceComparison.forCard(card, CardVariant.holo).current, 20);
    expect(PriceComparison.forCard(card, CardVariant.reverse).current, isNull);
  });
  test('No inventa precios ni porcentajes con datos ausentes o base cero', () {
    const card = Card(
      id: 'a',
      name: 'A',
      localId: '1',
      price: CardPrice(currency: 'USD', normal: PriceMetrics(trend: 10)),
    );
    expect(PriceComparison.forCard(card, CardVariant.normal).current, isNull);
    const eur = Card(
      id: 'b',
      name: 'B',
      localId: '2',
      price: CardPrice(
        currency: 'EUR',
        normal: PriceMetrics(trend: 10, avg30: 0),
      ),
    );
    final p = PriceComparison.forCard(eur, CardVariant.normal, saved: 0);
    expect(p.percentFromSaved, isNull);
    expect(p.percentFromMonth, isNull);
    expect(libraryValue([(price: null, quantity: 2)]).total, isNull);
    expect(
      libraryValue([(price: 2.5, quantity: 3), (price: null, quantity: 1)]),
      (total: 7.5, missing: 1),
    );
  });
}
