import 'card.dart';

class OcrLine {
  final String text;
  final double left, top, right, bottom;
  const OcrLine(
    this.text, {
    this.left = 0,
    this.top = 0,
    this.right = 0,
    this.bottom = 0,
  });
}

class ParsedCardText {
  final String? name, number, total;
  const ParsedCardText({this.name, this.number, this.total});
}

class ScanParser {
  static final _fraction = RegExp(
    r'\b([A-Z]{0,5}[0-9OIl]{1,4})\s*[/／]\s*([A-Z]{0,5}[0-9OIl]{1,4})\b',
    caseSensitive: false,
  );
  static final _promo = RegExp(
    r'\b([A-Z]{2,5})[- ]?(\d{1,4})\b',
    caseSensitive: false,
  );
  static final _ignore = RegExp(
    r'^(?:basic|básico|basico|stage\s*\d|fase\s*\d|ps\s*\d|hp\s*\d|pokémon|pokemon|trainer|entrenador|energía|energy)\b',
    caseSensitive: false,
  );
  static final _health = RegExp(
    r'\b(?:(?:HP|PS)\s*[:.]?\s*\d{1,3}|\d{1,3}\s*(?:HP|PS))\b',
    caseSensitive: false,
  );

  static String _number(String text) {
    final upper = text.toUpperCase();
    if (RegExp(r'^[0-9OIL]+$').hasMatch(upper)) {
      return upper
          .replaceAll('O', '0')
          .replaceAll(RegExp('[IL]'), '1')
          .replaceFirst(RegExp(r'^0+(?=\d)'), '');
    }
    final m = RegExp(r'^([A-Z]*?)([0-9OIL]+)$').firstMatch(upper);
    if (m == null) return upper;
    final digits = m
        .group(2)!
        .replaceAll('O', '0')
        .replaceAll(RegExp('[IL]'), '1');
    return (m.group(1)! + digits).replaceFirst(RegExp(r'^0+(?=\d)'), '');
  }

  ParsedCardText parse(List<OcrLine> lines) {
    final sorted = [...lines]
      ..sort((a, b) {
        final y = a.top.compareTo(b.top);
        return y == 0 ? a.left.compareTo(b.left) : y;
      });
    String? number, total;
    for (final line in sorted.reversed) {
      final m = _fraction.firstMatch(line.text);
      if (m != null) {
        number = _number(m.group(1)!);
        total = _number(m.group(2)!);
        break;
      }
    }
    if (number == null) {
      for (final line in sorted.reversed) {
        final m = _promo.firstMatch(line.text);
        if (m != null &&
            !['HP', 'PS', 'LV'].contains(m.group(1)!.toUpperCase())) {
          number = _number('${m.group(1)}${m.group(2)}');
          break;
        }
      }
    }
    String? name;
    for (final line in sorted) {
      final t = line.text.replaceAll(_health, ' ').trim();
      if (t.isEmpty ||
          _ignore.hasMatch(t) ||
          _fraction.hasMatch(t) ||
          _promo.hasMatch(t)) {
        continue;
      }
      if (RegExp(r"^[A-Za-zÀ-ÿ][A-Za-zÀ-ÿ .’'♀♂-]{1,35}$").hasMatch(t)) {
        name = t;
        break;
      }
    }
    return ParsedCardText(name: name, number: number, total: total);
  }

  List<Card> rank(ParsedCardText parsed, List<Card> cards) {
    String norm(String s) => s.toLowerCase().trim();
    int score(Card c) {
      var value = 0;
      if (parsed.number != null &&
          _number(c.localId) == _number(parsed.number!)) {
        value += 6;
      }
      if (parsed.total != null &&
          c.officialCount != null &&
          _number(c.officialCount.toString()) == _number(parsed.total!)) {
        value += 3;
      }
      if (parsed.name != null) {
        final a = norm(parsed.name!), b = norm(c.name);
        if (a == b) {
          value += 4;
        } else if (a.contains(b) || b.contains(a)) {
          value += 2;
        }
      }
      return value;
    }

    return [...cards]..sort((a, b) {
      final byScore = score(b).compareTo(score(a));
      return byScore != 0 ? byScore : a.id.compareTo(b.id);
    });
  }
}
