import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:scanner_pokemon_tcg/core/scan_parser.dart';
import 'package:scanner_pokemon_tcg/core/tcgdex_client.dart';

void main() {
  test(
    'Ordena resúmenes por el total oficial sin pedir cada detalle',
    () async {
      final paths = <String>[];
      final client = TcgdexClient(
        MockClient((request) async {
          paths.add(request.url.path);
          if (request.url.path.endsWith('/sets')) {
            return http.Response(
              jsonEncode([
                {
                  'id': 'a',
                  'name': 'A',
                  'cardCount': {'official': 100, 'total': 189},
                },
                {
                  'id': 'b',
                  'name': 'B',
                  'cardCount': {'official': 189, 'total': 200},
                },
              ]),
              200,
            );
          }
          return http.Response(
            jsonEncode([
              {'id': 'a-136', 'localId': '136', 'name': 'Furret'},
              {'id': 'b-136', 'localId': '136', 'name': 'Furret'},
            ]),
            200,
          );
        }),
      );
      final summaries = await client.search(name: 'Furret', number: '136');
      final enriched = await client.withSetCounts(summaries);
      final ranked = ScanParser().rank(
        const ParsedCardText(name: 'Furret', number: '136', total: '189'),
        enriched,
      );
      expect(ranked.first.id, 'b-136');
      expect(ranked.first.officialCount, 189);
      expect(ranked.first.setName, 'B');
      await client.withSetCounts(summaries);
      expect(paths, ['/v2/es/cards', '/v2/es/sets']);
    },
  );
  test('Recupera el detalle en inglés si falta en español', () async {
    final catalog = TcgdexClient(
      MockClient((request) async {
        if (request.url.path.contains('/es/')) {
          return http.Response('', 404);
        }
        return http.Response('{"id":"a","name":"A","localId":"1"}', 200);
      }),
    );
    expect((await catalog.detail('a')).id, 'a');
  });
  test(
    'Busca en español, usa inglés si no hay resultados y almacena en caché',
    () async {
      var calls = 0;
      final client = TcgdexClient(
        MockClient((request) async {
          calls++;
          if (request.url.path.contains('/es/')) {
            return http.Response('[]', 200);
          }
          expect(request.url.queryParameters['localId'], '4');
          return http.Response(
            jsonEncode([
              {'id': 'base1-4', 'name': 'Charizard', 'localId': '4'},
            ]),
            200,
          );
        }),
      );
      expect(
        (await client.search(name: 'Charizard', number: '004')).single.id,
        'base1-4',
      );
      await client.search(name: 'Charizard', number: '004');
      expect(calls, 2);
    },
  );
  test('Distingue errores de red, formato y carta inexistente', () async {
    final offline = TcgdexClient(
      MockClient((_) async => throw http.ClientException('offline')),
    );
    await expectLater(
      offline.detail('x'),
      throwsA(
        isA<CatalogException>().having(
          (e) => e.type,
          'tipo',
          CatalogError.offline,
        ),
      ),
    );
    final invalid = TcgdexClient(
      MockClient((_) async => http.Response('{', 200)),
    );
    await expectLater(
      invalid.detail('x'),
      throwsA(
        isA<CatalogException>().having(
          (e) => e.type,
          'tipo',
          CatalogError.invalidResponse,
        ),
      ),
    );
    final missing = TcgdexClient(
      MockClient((_) async => http.Response('', 404)),
    );
    await expectLater(
      missing.detail('x'),
      throwsA(
        isA<CatalogException>().having(
          (e) => e.type,
          'tipo',
          CatalogError.notFound,
        ),
      ),
    );
  });
  test('Actualiza el detalle cuando se solicita', () async {
    var calls = 0;
    final client = TcgdexClient(
      MockClient((_) async {
        calls++;
        return http.Response('{"id":"a","name":"A","localId":"1"}', 200);
      }),
    );
    await client.getPrice('a');
    await client.getPrice('a');
    await client.getPrice('a', refresh: true);
    expect(calls, 2);
  });
}
