import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

import 'card.dart';

class GradedPriceException implements Exception {
  final String message;
  const GradedPriceException(this.message);
  @override
  String toString() => message;
}

class GradeSale {
  final double? median;
  final int? count;
  final DateTime? lastSale;
  const GradeSale(this.median, this.count, this.lastSale);
  factory GradeSale.fromJson(Map<String, dynamic> json) {
    final price = json['medianPrice'];
    final count = json['count'];
    return GradeSale(
      price is num && price > 0 ? price.toDouble() : null,
      count is num ? count.toInt() : null,
      DateTime.tryParse(json['lastSaleDate']?.toString() ?? ''),
    );
  }
}

class GradedCandidate {
  final String id, name, setName, number, printing;
  final Map<int, GradeSale> sales;
  const GradedCandidate(
    this.id,
    this.name,
    this.setName,
    this.number,
    this.sales, {
    this.printing = '',
  });
  factory GradedCandidate.fromJson(Map<String, dynamic> json) {
    final ebay = json['ebay'];
    final grades = ebay is Map ? ebay['salesByGrade'] : null;
    return GradedCandidate(
      json['tcgPlayerId']?.toString() ?? '',
      json['name']?.toString() ?? '',
      json['setName']?.toString() ?? '',
      json['cardNumber']?.toString() ?? '',
      {
        if (grades is Map)
          for (final grade in [8, 9, 10])
            if (grades['psa$grade'] is Map)
              grade: GradeSale.fromJson(
                Map<String, dynamic>.from(grades['psa$grade'] as Map),
              ),
      },
      printing:
          (json['prices'] is Map
                  ? (json['prices'] as Map)['primaryPrinting']
                  : null)
              ?.toString() ??
          '',
    );
  }
}

String normalizedCardNumber(String number) => number
    .trim()
    .toUpperCase()
    .split('/')
    .first
    .replaceFirstMapped(
      RegExp(r'^([A-Z]*)(\d+)$'),
      (m) => '${m[1]}${int.parse(m[2]!)}',
    );

String _normalizedName(String value) =>
    value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

bool sameExpansion(String a, String b) {
  String normalize(String s) => _normalizedName(s.split(':').last);
  return normalize(a).isNotEmpty && normalize(a) == normalize(b);
}

List<GradedCandidate> matchingCandidates(
  List<GradedCandidate> candidates,
  Card card,
) =>
    candidates
        .where(
          (c) =>
              c.id.isNotEmpty &&
              normalizedCardNumber(c.number) ==
                  normalizedCardNumber(card.localId) &&
              _normalizedName(c.name) == _normalizedName(card.name),
        )
        .toList()
      ..sort((a, b) {
        final aa = sameExpansion(a.setName, card.setName) ? 0 : 1;
        final bb = sameExpansion(b.setName, card.setName) ? 0 : 1;
        return aa.compareTo(bb);
      });

abstract interface class GradedPriceProvider {
  Future<List<GradedCandidate>> find(Card englishCard, String apiKey);
}

abstract interface class GradedCache {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
}

class PokemonPriceTracker implements GradedPriceProvider {
  final http.Client client;
  final GradedCache cache;
  final DateTime Function() now;
  bool _busy = false;
  PokemonPriceTracker(this.client, this.cache, {DateTime Function()? now})
    : now = now ?? DateTime.now;

  @override
  Future<List<GradedCandidate>> find(Card card, String apiKey) async {
    final key = 'graded.v1.${card.id}';
    final timestamp = now().toUtc();
    try {
      final stored = await cache.read(key);
      if (stored != null) {
        final entry = jsonDecode(stored) as Map<String, dynamic>;
        final age = timestamp.difference(DateTime.parse(entry['at'] as String));
        if (!age.isNegative && age < const Duration(hours: 24)) {
          return matchingCandidates(
            (entry['data'] as List)
                .map(
                  (e) => GradedCandidate.fromJson(
                    Map<String, dynamic>.from(e as Map),
                  ),
                )
                .toList(),
            card,
          );
        }
      }
    } catch (_) {
      // Una entrada de caché dañada se sustituye en la siguiente consulta.
    }
    if (apiKey.trim().isEmpty) {
      throw const GradedPriceException('Añade tu clave en Ajustes.');
    }
    if (_busy) {
      throw const GradedPriceException('Ya hay una consulta en curso.');
    }
    _busy = true;
    try {
      final day = timestamp.toIso8601String().substring(0, 10);
      final budgetKey = 'graded.budget.$day';
      final spent = int.tryParse(await cache.read(budgetKey) ?? '') ?? 0;
      // limit=5: hasta 10 créditos con datos de eBay.
      if (spent + 10 > 100) {
        throw const GradedPriceException(
          'Presupuesto local diario agotado. Inténtalo mañana.',
        );
      }
      await cache.write(budgetKey, '${spent + 10}');
      final uri = Uri.https('www.pokemonpricetracker.com', '/api/v2/cards', {
        'search': card.name,
        'set': card.setName,
        'limit': '5',
        'includeEbay': 'true',
      });
      late http.Response response;
      try {
        response = await client
            .get(uri, headers: {'Authorization': 'Bearer ${apiKey.trim()}'})
            .timeout(const Duration(seconds: 20));
      } on Exception {
        throw const GradedPriceException(
          'Sin conexión con PokemonPriceTracker.',
        );
      }
      if (response.statusCode == 401 || response.statusCode == 403) {
        throw const GradedPriceException(
          'Clave inválida o acceso no permitido. Revisa Ajustes.',
        );
      }
      if (response.statusCode == 429) {
        throw const GradedPriceException(
          'Límite de créditos o de peticiones agotado. Inténtalo más tarde.',
        );
      }
      if (response.statusCode != 200) {
        throw const GradedPriceException(
          'El servicio de precios no está disponible.',
        );
      }
      try {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        final raw = body['data'] as List;
        final metadata = body['metadata'];
        final consumed = metadata is Map ? metadata['apiCallsConsumed'] : null;
        final actual = consumed is Map ? consumed['total'] : consumed;
        if (actual is num && actual >= 0 && actual <= 10) {
          await cache.write(budgetKey, '${spent + actual.toInt()}');
        }
        final remaining = int.tryParse(
          response.headers['x-ratelimit-daily-remaining'] ?? '',
        );
        if (remaining != null && remaining < 2) {
          await cache.write(budgetKey, '100');
        }
        final result = raw
            .map(
              (e) =>
                  GradedCandidate.fromJson(Map<String, dynamic>.from(e as Map)),
            )
            .toList();
        await cache.write(
          key,
          jsonEncode({'at': timestamp.toIso8601String(), 'data': raw}),
        );
        return matchingCandidates(result, card);
      } on FormatException {
        throw const GradedPriceException('Respuesta de precios no válida.');
      } on TypeError {
        throw const GradedPriceException('Respuesta de precios no válida.');
      }
    } finally {
      _busy = false;
    }
  }
}

class ExchangeRate {
  final double usdPerEuro;
  final DateTime date;
  const ExchangeRate(this.usdPerEuro, this.date);
  double toEuro(double usd) => usd / usdPerEuro;
  factory ExchangeRate.fromXml(String xml) {
    final doc = XmlDocument.parse(xml);
    final cubes = doc.descendants.whereType<XmlElement>().where(
      (e) => e.name.local == 'Cube',
    );
    final date = cubes
        .firstWhere((e) => e.getAttribute('time') != null)
        .getAttribute('time');
    final usd = cubes
        .firstWhere((e) => e.getAttribute('currency') == 'USD')
        .getAttribute('rate');
    final rate = double.parse(usd!);
    if (!rate.isFinite || rate <= 0) {
      throw const FormatException('Tipo de cambio inválido');
    }
    return ExchangeRate(rate, DateTime.parse(date!));
  }
}

class EcbExchangeService {
  final http.Client client;
  final GradedCache cache;
  final DateTime Function() now;
  EcbExchangeService(this.client, this.cache, {DateTime Function()? now})
    : now = now ?? DateTime.now;
  Future<ExchangeRate?> getRate() async {
    try {
      final cached = await cache.read('ecb.daily');
      if (cached != null) {
        final data = jsonDecode(cached) as Map<String, dynamic>;
        final age = now().difference(DateTime.parse(data['at'] as String));
        if (!age.isNegative && age < const Duration(hours: 6)) {
          return ExchangeRate.fromXml(data['xml'] as String);
        }
      }
      final response = await client
          .get(
            Uri.parse(
              'https://www.ecb.europa.eu/stats/eurofxref/eurofxref-daily.xml',
            ),
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) return null;
      final rate = ExchangeRate.fromXml(response.body);
      await cache.write(
        'ecb.daily',
        jsonEncode({'at': now().toIso8601String(), 'xml': response.body}),
      );
      return rate;
    } catch (_) {
      return null;
    }
  }
}
