import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scanner_pokemon_tcg/main.dart';

void main() {
  testWidgets('La aplicación inicia con una pantalla vacía', (tester) async {
    await tester.pumpWidget(const ScannerApp());
    expect(find.byType(Scaffold), findsOneWidget);
  });
}
