import 'package:material_ui/material_ui.dart';

void main() => runApp(const ScannerApp());

class ScannerApp extends StatelessWidget {
  const ScannerApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Biblioteca Pokémon',
    theme: ThemeData(colorSchemeSeed: const Color(0xffcf303b)),
    darkTheme: ThemeData(
      colorSchemeSeed: const Color(0xffcf303b),
      brightness: Brightness.dark,
    ),
    home: const Scaffold(body: SafeArea(child: SizedBox.expand())),
  );
}
