import 'package:flutter_test/flutter_test.dart';
import 'package:scanner_pokemon_tcg/main.dart';

void main() {
  testWidgets('Muestra las opciones del escáner', (tester) async {
    await tester.pumpWidget(const ScannerApp(initializeCamera: false));
    expect(find.text('Escanear carta'), findsOneWidget);
    expect(find.text('Galería'), findsOneWidget);
    expect(find.text('Buscar manualmente'), findsOneWidget);
  });
}
