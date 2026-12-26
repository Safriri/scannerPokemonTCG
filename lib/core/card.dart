typedef Json = Map<String, dynamic>;

enum CardVariant { normal, holo, reverse }

class PriceMetrics {
  final double? avg, low, trend, avg1, avg7, avg30;
  const PriceMetrics({
    this.avg,
    this.low,
    this.trend,
    this.avg1,
    this.avg7,
    this.avg30,
  });

  bool get hasData =>
      [avg, low, trend, avg1, avg7, avg30].any((v) => v != null);

  factory PriceMetrics.fromJson(Json json, {String suffix = ''}) {
    double? value(String key) => (json['$key$suffix'] as num?)?.toDouble();
    return PriceMetrics(
      avg: value('avg'),
      low: value('low'),
      trend: value('trend'),
      avg1: value('avg1'),
      avg7: value('avg7'),
      avg30: value('avg30'),
    );
  }

  Json toJson({String suffix = ''}) => {
    'avg$suffix': avg,
    'low$suffix': low,
    'trend$suffix': trend,
    'avg1$suffix': avg1,
    'avg7$suffix': avg7,
    'avg30$suffix': avg30,
  };
}

class CardPrice {
  final String? currency;
  final DateTime? updated;
  final PriceMetrics normal, holo;
  const CardPrice({
    this.currency,
    this.updated,
    this.normal = const PriceMetrics(),
    this.holo = const PriceMetrics(),
  });

  factory CardPrice.fromJson(Json json) => CardPrice(
    currency: json['unit'] as String?,
    updated: DateTime.tryParse(json['updated'] as String? ?? ''),
    normal: PriceMetrics.fromJson(json),
    holo: PriceMetrics.fromJson(json, suffix: '-holo'),
  );

  Json toJson() => {
    'unit': currency,
    'updated': updated?.toIso8601String(),
    ...normal.toJson(),
    ...holo.toJson(suffix: '-holo'),
  };
}

class Card {
  final String id, name, localId, setId, setName;
  final int? officialCount;
  final String? rarity, image;
  final Map<String, bool> variants;
  final CardPrice? price;
  final Map<String, CardPrice> variantPrices;

  const Card({
    required this.id,
    required this.name,
    required this.localId,
    this.setId = '',
    this.setName = '',
    this.officialCount,
    this.rarity,
    this.image,
    this.variants = const {},
    this.price,
    this.variantPrices = const {},
  });

  Card withSetMetadata({
    required String id,
    required String name,
    int? officialCount,
  }) => Card(
    id: this.id,
    name: this.name,
    localId: localId,
    setId: id,
    setName: name,
    officialCount: officialCount,
    rarity: rarity,
    image: image,
    variants: variants,
    price: price,
    variantPrices: variantPrices,
  );

  factory Card.fromJson(Json json) {
    final set = json['set'] as Json? ?? {};
    final count = set['cardCount'] as Json? ?? {};
    final pricing = json['pricing'] as Json?;
    final market = pricing?['cardmarket'] as Json?;
    final detailed = <String, CardPrice>{};
    final priorities = <String, int>{};
    for (final item in (json['variants_detailed'] as List? ?? const [])) {
      if (item is! Json) continue;
      final type = item['type'] as String?;
      final cm = (item['pricing'] as Json?)?['cardmarket'] as Json?;
      if (type != null && cm != null) {
        // Prefer the standard, unstamped printing when several editions share a type.
        final stamps = item['stamp'] as List? ?? const [];
        final subtype = item['subtype'] as String?;
        final priority =
            (stamps.isEmpty ? 2 : 0) +
            (subtype == null || subtype == 'unlimited' ? 1 : 0);
        if (!priorities.containsKey(type) || priority > priorities[type]!) {
          priorities[type] = priority;
          detailed[type] = CardPrice.fromJson(cm);
        }
      }
    }
    return Card(
      id: json['id'] as String,
      name: json['name'] as String,
      localId: json['localId'] as String,
      setId: set['id'] as String? ?? '',
      setName: set['name'] as String? ?? '',
      officialCount: count['official'] as int?,
      rarity: json['rarity'] as String?,
      image: json['image'] as String?,
      variants: (json['variants'] as Json? ?? {}).map(
        (k, v) => MapEntry(k, v == true),
      ),
      price: market == null ? null : CardPrice.fromJson(market),
      variantPrices: detailed,
    );
  }

  PriceMetrics? pricesFor(CardVariant variant) {
    final specific = variantPrices[variant.name];
    if (specific != null && specific.normal.hasData) return specific.normal;
    return switch (variant) {
      CardVariant.normal => price?.normal,
      CardVariant.holo => price?.holo,
      CardVariant.reverse => null,
    };
  }

  Json toJson() => {
    'id': id,
    'name': name,
    'localId': localId,
    'rarity': rarity,
    'image': image,
    'set': {
      'id': setId,
      'name': setName,
      'cardCount': {'official': officialCount},
    },
    'variants': variants,
    'pricing': {'cardmarket': price?.toJson()},
    'variants_detailed': [
      for (final e in variantPrices.entries)
        {
          'type': e.key,
          'pricing': {'cardmarket': e.value.toJson()},
        },
    ],
  };
}
