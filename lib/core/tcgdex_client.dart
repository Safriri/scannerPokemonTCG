import 'dart:convert';
import 'dart:async';

import 'package:http/http.dart' as http;

import 'card.dart';
import 'price_provider.dart';

enum CatalogError { offline, notFound, invalidResponse }

class CatalogException implements Exception {
  final CatalogError type;
  const CatalogException(this.type);
  @override
  String toString() => switch (type) {
    CatalogError.offline => 'Sin conexión con TCGdex.',
    CatalogError.notFound => 'Carta no encontrada.',
    CatalogError.invalidResponse => 'Respuesta de TCGdex no válida.',
  };
}

class TcgdexClient implements PriceProvider {
  final http.Client client;
  final Duration cacheDuration;
  final _cache = <Uri, (DateTime, dynamic)>{};
  TcgdexClient(this.client, {this.cacheDuration = const Duration(minutes: 5)});

  Future<dynamic> _get(Uri uri, {bool refresh = false}) async {
    final hit = _cache[uri];
    if (!refresh &&
        hit != null &&
        DateTime.now().difference(hit.$1) < cacheDuration) {
      return hit.$2;
    }
    late http.Response response;
    try {
      response = await client.get(uri).timeout(const Duration(seconds: 15));
    } on Exception {
      throw const CatalogException(CatalogError.offline);
    }
    if (response.statusCode == 404) {
      throw const CatalogException(CatalogError.notFound);
    }
    if (response.statusCode != 200) {
      throw const CatalogException(CatalogError.invalidResponse);
    }
    try {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      _cache[uri] = (DateTime.now(), data);
      return data;
    } on FormatException {
      throw const CatalogException(CatalogError.invalidResponse);
    }
  }

  static String normalizeNumber(String s) =>
      s.trim().toUpperCase().replaceFirst(RegExp(r'^0+(?=\d)'), '');

  Future<List<Card>> search({String? name, String? number}) async {
    final n = name?.trim() ?? '';
    final id = number?.trim() ?? '';
    if (n.isEmpty && id.isEmpty) return [];
    for (final language in ['es', 'en']) {
      final uri = Uri.https('api.tcgdex.net', '/v2/$language/cards', {
        if (n.isNotEmpty) 'name': n,
        if (id.isNotEmpty) 'localId': normalizeNumber(id),
      });
      try {
        final data = await _get(uri);
        if (data is! List) throw const FormatException();
        final cards = data
            .map((e) => Card.fromJson(e as Json))
            .where(
              (c) =>
                  id.isEmpty ||
                  normalizeNumber(c.localId) == normalizeNumber(id),
            )
            .toList();
        if (cards.isNotEmpty) return cards;
      } on TypeError {
        throw const CatalogException(CatalogError.invalidResponse);
      } on FormatException {
        throw const CatalogException(CatalogError.invalidResponse);
      }
    }
    return [];
  }

  // La lista de expansiones incluye cardCount.official y se reutiliza para
  // todas las candidatas, evitando una petición de detalle por carta.
  Future<List<Card>> withSetCounts(List<Card> cards) async {
    if (cards.isEmpty || cards.every((c) => c.officialCount != null)) {
      return cards;
    }
    final data = await _get(Uri.https('api.tcgdex.net', '/v2/es/sets'));
    if (data is! List) {
      throw const CatalogException(CatalogError.invalidResponse);
    }
    final sets = <String, (String, int?)>{};
    for (final entry in data) {
      if (entry is! Map) continue;
      final id = entry['id'];
      final name = entry['name'];
      final count = entry['cardCount'];
      if (id is String && name is String && count is Map) {
        final official = count['official'];
        sets[id] = (name, official is int ? official : null);
      }
    }
    return [for (final card in cards) _withSet(card, sets)];
  }

  Card _withSet(Card card, Map<String, (String, int?)> sets) {
    if (card.officialCount != null) return card;
    final suffix = '-${card.localId}';
    final separator = card.id.endsWith(suffix)
        ? card.id.length - suffix.length
        : card.id.lastIndexOf('-');
    final setId = card.setId.isNotEmpty
        ? card.setId
        : separator > 0
        ? card.id.substring(0, separator)
        : '';
    final set = sets[setId];
    if (set == null) return card;
    return card.withSetMetadata(id: setId, name: set.$1, officialCount: set.$2);
  }

  Future<Card> detail(
    String id, {
    String language = 'es',
    bool refresh = false,
  }) async {
    dynamic data;
    try {
      data = await _get(
        Uri.https('api.tcgdex.net', '/v2/$language/cards/$id'),
        refresh: refresh,
      );
    } on CatalogException catch (e) {
      if (language == 'es' && e.type == CatalogError.notFound) {
        return detail(id, language: 'en', refresh: refresh);
      }
      rethrow;
    }
    try {
      return Card.fromJson(data as Json);
    } on TypeError {
      throw const CatalogException(CatalogError.invalidResponse);
    }
  }

  @override
  Future<CardPrice?> getPrice(
    String cardId, {
    String language = 'es',
    bool refresh = false,
  }) async =>
      (await detail(cardId, language: language, refresh: refresh)).price;

  void close() => client.close();
}
