import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import 'core/card.dart' as model;
import 'core/tcgdex_client.dart';
import 'data/library_database.dart';
import 'features/confirmation_page.dart';
import 'features/card_detail_page.dart';
import 'features/library_page.dart';
import 'features/scanner_page.dart';

void main() => runApp(const ScannerApp());

class ScannerApp extends StatefulWidget {
  final bool initializeCamera;
  final LibraryDatabase? database;
  const ScannerApp({super.key, this.initializeCamera = true, this.database});
  @override
  State<ScannerApp> createState() => _ScannerAppState();
}

class _ScannerAppState extends State<ScannerApp> {
  final navigatorKey = GlobalKey<NavigatorState>();
  final messengerKey = GlobalKey<ScaffoldMessengerState>();
  late final catalog = TcgdexClient(http.Client());
  late final database = widget.database ?? LibraryDatabase();

  @override
  void dispose() {
    catalog.close();
    if (widget.database == null) database.close();
    super.dispose();
  }

  void openScanner() {
    navigatorKey.currentState!.push(
      MaterialPageRoute<void>(
        builder: (_) => ScannerPage(
          catalog: catalog,
          initializeCamera: widget.initializeCamera,
          onCandidates: showCandidates,
        ),
      ),
    );
  }

  Future<void> showCandidates(List<model.Card> cards) async {
    final nav = navigatorKey.currentState!;
    final result = await nav.push<ConfirmedCard>(
      MaterialPageRoute<ConfirmedCard>(
        builder: (context) => ConfirmationPage(
          cards: cards,
          catalog: catalog,
          onConfirmed: (value) => Navigator.of(context).pop(value),
        ),
      ),
    );
    if (result == null || !mounted) return;
    try {
      await database.addCard(result.card, result.variant);
      if (!mounted) return;
      nav.pop();
      messengerKey.currentState?.showSnackBar(
        const SnackBar(content: Text('Carta guardada en la biblioteca.')),
      );
    } catch (_) {
      if (mounted) {
        messengerKey.currentState?.showSnackBar(
          const SnackBar(content: Text('No se pudo guardar la carta.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    navigatorKey: navigatorKey,
    scaffoldMessengerKey: messengerKey,
    title: 'Biblioteca Pokémon',
    theme: ThemeData(colorSchemeSeed: const Color(0xffcf303b)),
    darkTheme: ThemeData(
      colorSchemeSeed: const Color(0xffcf303b),
      brightness: Brightness.dark,
    ),
    home: LibraryPage(
      database: database,
      onScan: openScanner,
      onOpen: (item) {
        navigatorKey.currentState!.push(
          MaterialPageRoute<void>(
            builder: (_) => CardDetailPage(
              item: item,
              database: database,
              catalog: catalog,
            ),
          ),
        );
      },
    ),
  );
}
