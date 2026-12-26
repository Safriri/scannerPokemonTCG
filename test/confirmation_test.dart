import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scanner_pokemon_tcg/core/card.dart' as model;
import 'package:scanner_pokemon_tcg/core/tcgdex_client.dart';
import 'package:scanner_pokemon_tcg/features/confirmation_page.dart';

void main() {
  testWidgets('Solo confirma tras elegir la variante y pulsar confirmar', (
    tester,
  ) async {
    final catalog = TcgdexClient(
      MockClient(
        (_) async => http.Response(
          jsonEncode({
            'id': 'a',
            'name': 'Furret',
            'localId': '136',
            'set': {'id': 'swsh3', 'name': 'Fuego Oscuro'},
            'variants': {'normal': true, 'reverse': true},
          }),
          200,
        ),
      ),
    );
    ConfirmedCard? confirmed;
    await tester.pumpWidget(
      MaterialApp(
        home: ConfirmationPage(
          catalog: catalog,
          cards: const [model.Card(id: 'a', name: 'Furret', localId: '136')],
          onConfirmed: (value) => confirmed = value,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Fuego Oscuro · 136'), findsOneWidget);
    await tester.tap(find.text('Furret'));
    await tester.pumpAndSettle();
    expect(confirmed, isNull);
    await tester.tap(find.text('Normal').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reverse').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirmar carta').last);
    await tester.pumpAndSettle();
    expect(confirmed?.variant, model.CardVariant.reverse);
    catalog.close();
  });
}
