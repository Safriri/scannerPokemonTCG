import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:scanner_pokemon_tcg/core/tcgdex_client.dart';

void main() {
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
