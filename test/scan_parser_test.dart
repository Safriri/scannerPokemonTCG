import 'package:flutter_test/flutter_test.dart';
import 'package:scanner_pokemon_tcg/core/card.dart';
import 'package:scanner_pokemon_tcg/core/scan_parser.dart';

void main() {
  final parser = ScanParser();
  final cases = <(String, String?, String?)>[
    ('136/189', '136', '189'),
    ('004/102', '4', '102'),
    ('TG12/TG30', 'TG12', 'TG30'),
    ('tg01 / tg30', 'TG01', 'TG30'),
    ('O04/1O2', '4', '102'),
    ('I36/189', '136', '189'),
    ('136 ／ 189', '136', '189'),
    ('SVP 001', 'SVP001', null),
    ('SWSH020', 'SWSH020', null),
    ('SVP-012', 'SVP012', null),
    ('HP120', null, null),
    ('sin número', null, null),
    ('123/200', '123', '200'),
    ('GG05/GG70', 'GG05', 'GG70'),
    ('001/001', '1', '1'),
    ('  9 / 99  ', '9', '99'),
    ('SM123', 'SM123', null),
    ('I/1', '1', '1'),
  ];
  for (final (text, number, total) in cases) {
    test('Lee $text', () {
      final result = parser.parse([OcrLine(text, top: 10)]);
      expect(result.number, number);
      expect(result.total, total);
    });
  }
  test('Usa posiciones para elegir el nombre', () {
    final p = parser.parse([
      const OcrLine('136/189', top: 90),
      const OcrLine('Charizard', top: 10),
      const OcrLine('PS 120', top: 15),
    ]);
    expect(p.name, 'Charizard');
  });
  for (final (line, name) in [
    ('Furret HP110', 'Furret'),
    ('Furret PS 110', 'Furret'),
    ('HP110 Furret', 'Furret'),
    ('110 PS Furret', 'Furret'),
    ('PS110', null),
    ('HP 110', null),
  ]) {
    test('Lee el nombre junto a los puntos de salud en $line', () {
      expect(parser.parse([OcrLine(line)]).name, name);
    });
  }
  test('Ordena por número, total y nombre', () {
    const a = Card(
      id: 'a',
      name: 'Charizard',
      localId: '4',
      officialCount: 102,
    );
    const b = Card(
      id: 'b',
      name: 'Charizard',
      localId: '4',
      officialCount: 100,
    );
    expect(
      parser
          .rank(
            const ParsedCardText(name: 'Charizard', number: '4', total: '102'),
            [b, a],
          )
          .first
          .id,
      'a',
    );
  });
}
