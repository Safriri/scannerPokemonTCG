import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import 'core/card.dart' as model;
import 'core/tcgdex_client.dart';
import 'features/scanner_page.dart';

final navigatorKey = GlobalKey<NavigatorState>();

void main() => runApp(const ScannerApp());

class ScannerApp extends StatefulWidget {
  final bool initializeCamera;
  const ScannerApp({super.key, this.initializeCamera = true});
  @override
  State<ScannerApp> createState() => _ScannerAppState();
}

class _ScannerAppState extends State<ScannerApp> {
  late final catalog = TcgdexClient(http.Client());
  @override
  void dispose() {
    catalog.close();
    super.dispose();
  }

  Future<void> showCandidates(List<model.Card> cards) async {
    await navigatorKey.currentState!.push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('Cartas encontradas')),
          body: ListView(
            children: [
              for (final card in cards)
                ListTile(
                  title: Text(card.name),
                  subtitle: Text('Número ${card.localId}'),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    navigatorKey: navigatorKey,
    title: 'Biblioteca Pokémon',
    theme: ThemeData(colorSchemeSeed: const Color(0xffcf303b)),
    darkTheme: ThemeData(
      colorSchemeSeed: const Color(0xffcf303b),
      brightness: Brightness.dark,
    ),
    home: ScannerPage(
      catalog: catalog,
      onCandidates: showCandidates,
      initializeCamera: widget.initializeCamera,
    ),
  );
}
