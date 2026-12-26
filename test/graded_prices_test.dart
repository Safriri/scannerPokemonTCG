import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:scanner_pokemon_tcg/core/card.dart' as model;
import 'package:scanner_pokemon_tcg/core/graded_prices.dart';

class MemoryCache implements GradedCache {
  final values = <String, String>{};
  @override
  Future<String?> read(String key) async => values[key];
  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }
}

void main() {
  test('Compara expansiones con prefijos de código', () {
    expect(sameExpansion('SWSH07: Evolving Skies', 'Evolving Skies'), isTrue);
    expect(sameExpansion('Base Set', 'Base Set 2'), isFalse);
    expect(sameExpansion('', ''), isFalse);
  });
  const card = model.Card(
    id: 'base1-4',
    name: 'Charizard',
    localId: '004',
    setName: 'Base Set',
  );
  Map<String, dynamic> sample(String set, String number) => {
    'tcgPlayerId': '123',
    'name': 'Charizard',
    'setName': set,
    'cardNumber': number,
    'prices': {'primaryPrinting': 'Holofoil'},
    'ebay': {
      'salesByGrade': {
        'psa10': {
          'count': 2,
          'medianPrice': 100,
          'lastSaleDate': '2026-01-02T00:00:00Z',
        },
      },
    },
  };
  test(
    'Consulta con autorización, filtra número y conserva caché 24 horas',
    () async {
      var calls = 0;
      var now = DateTime.utc(2026, 1, 3);
      final cache = MemoryCache();
      final client = MockClient((request) async {
        calls++;
        expect(request.url.path, '/api/v2/cards');
        expect(request.url.queryParameters['includeEbay'], 'true');
        expect(request.headers['Authorization'], 'Bearer test');
        return http.Response(
          jsonEncode({
            'data': [sample('Other Set', '5'), sample('Base Set', '4/102')],
            'metadata': {
              'apiCallsConsumed': {'total': 4},
            },
          }),
          200,
        );
      });
      final provider = PokemonPriceTracker(client, cache, now: () => now);
      final result = await provider.find(card, 'test');
      expect(result.single.setName, 'Base Set');
      expect(result.single.sales[10]!.median, 100);
      expect(result.single.sales[10]!.count, 2);
      expect(result.single.sales[10]!.lastSale, DateTime.utc(2026, 1, 2));
      await provider.find(card, 'test');
      expect(calls, 1);
      now = now.add(const Duration(hours: 24));
      await provider.find(card, 'test');
      expect(calls, 2);
    },
  );
  test('Informa límites y clave inválida', () async {
    final cache = MemoryCache();
    final provider = PokemonPriceTracker(
      MockClient((_) async => http.Response('', 429)),
      cache,
    );
    await expectLater(
      provider.find(card, 'test'),
      throwsA(isA<GradedPriceException>()),
    );
    final invalid = PokemonPriceTracker(
      MockClient((_) async => http.Response('', 401)),
      MemoryCache(),
    );
    await expectLater(
      invalid.find(card, 'test'),
      throwsA(isA<GradedPriceException>()),
    );
    final full = MemoryCache();
    full.values['graded.budget.${DateTime.now().toUtc().toIso8601String().substring(0, 10)}'] =
        '100';
    final blocked = PokemonPriceTracker(
      MockClient((_) async => throw StateError('No debe consultar')),
      full,
    );
    await expectLater(
      blocked.find(card, 'test'),
      throwsA(isA<GradedPriceException>()),
    );
  });
  test('Convierte USD con la fecha del BCE', () async {
    const xml =
        "<Envelope><Cube><Cube time='2026-01-02'><Cube currency='USD' rate='1.25'/></Cube></Cube></Envelope>";
    final rate = ExchangeRate.fromXml(xml);
    expect(rate.toEuro(125), 100);
    expect(rate.date, DateTime(2026, 1, 2));
    var calls = 0;
    final service = EcbExchangeService(
      MockClient((_) async {
        calls++;
        return http.Response(xml, 200);
      }),
      MemoryCache(),
    );
    expect((await service.getRate())!.usdPerEuro, 1.25);
    await service.getRate();
    expect(calls, 1);
  });
}
