import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:http/http.dart' as http;
import 'package:scanner_pokemon_tcg/core/tcgdex_client.dart';
import 'package:scanner_pokemon_tcg/features/scanner_page.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Una imagen real de una carta devuelve su candidata', (
    tester,
  ) async {
    final catalog = TcgdexClient(http.Client());
    final scanner = ScanService(catalog);
    final dir = await Directory.systemTemp.createTemp('tcg_scan_test');
    try {
      final image = await http.get(
        Uri.parse('https://assets.tcgdex.net/en/swsh/swsh3/136/high.png'),
      );
      expect(image.statusCode, 200);
      final file = File('${dir.path}/card.png');
      await file.writeAsBytes(image.bodyBytes);
      final cards = await scanner.identify(file.path);
      expect(cards.map((c) => c.id), contains('swsh3-136'));
    } finally {
      await scanner.close();
      catalog.close();
      await dir.delete(recursive: true);
    }
  }, timeout: const Timeout(Duration(minutes: 3)));
}
