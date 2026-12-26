import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:scanner_pokemon_tcg/core/tcgdex_client.dart';
import 'package:scanner_pokemon_tcg/features/scanner_page.dart';

void main() {
  testWidgets('Muestra las opciones del escáner', (tester) async {
    final catalog = TcgdexClient(http.Client());
    await tester.pumpWidget(
      MaterialApp(
        home: ScannerPage(
          catalog: catalog,
          initializeCamera: false,
          onCandidates: (_) async {},
        ),
      ),
    );
    expect(find.text('Escanear carta'), findsOneWidget);
    expect(find.text('Galería'), findsOneWidget);
    expect(find.text('Buscar manualmente'), findsOneWidget);
    catalog.close();
  });
}
