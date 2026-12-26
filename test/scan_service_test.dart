import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:scanner_pokemon_tcg/core/scan_parser.dart';
import 'package:scanner_pokemon_tcg/core/tcgdex_client.dart';
import 'package:scanner_pokemon_tcg/features/scanner_page.dart';

void main() {
  test(
    'Recupera candidatas por número si el nombre OCR es incorrecto',
    () async {
      final queries = <Map<String, String>>[];
      final catalog = TcgdexClient(
        MockClient((request) async {
          final query = request.url.queryParameters;
          queries.add(query);
          if (query.containsKey('name')) return http.Response('[]', 200);
          return http.Response(
            jsonEncode([
              {'id': 'swsh3-136', 'localId': '136', 'name': 'Furret'},
            ]),
            200,
          );
        }),
      );
      final scanner = ScanService(catalog);
      final cards = await scanner.searchCandidates(
        const ParsedCardText(name: 'Furrrt', number: '136'),
      );
      expect(cards.single.id, 'swsh3-136');
      expect(queries.last, {'localId': '136'});
    },
  );
}
