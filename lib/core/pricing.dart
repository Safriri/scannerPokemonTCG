import 'card.dart';

String formatEuro(double? value) => value == null
    ? 'Sin datos'
    : '${value.toStringAsFixed(2).replaceAll('.', ',')} €';

class PriceComparison {
  final PriceMetrics? metrics;
  final DateTime? updated;
  final double? saved;
  const PriceComparison({this.metrics, this.updated, this.saved});

  factory PriceComparison.forCard(
    Card card,
    CardVariant variant, {
    double? saved,
  }) {
    final specific = card.variantPrices[variant.name];
    final source = specific != null && specific.normal.hasData
        ? specific
        : card.price;
    final metrics = source?.currency == 'EUR' ? card.pricesFor(variant) : null;
    return PriceComparison(
      metrics: metrics,
      updated: metrics == null ? null : source?.updated,
      saved: saved,
    );
  }

  double? get current => metrics?.trend ?? metrics?.avg;
  double? get differenceFromSaved => _difference(saved);
  double? get percentFromSaved => _percent(saved);
  double? get differenceFromMonth => _difference(metrics?.avg30);
  double? get percentFromMonth => _percent(metrics?.avg30);
  double? _difference(double? baseline) =>
      current == null || baseline == null ? null : current! - baseline;
  double? _percent(double? baseline) =>
      baseline == null || baseline <= 0 || current == null
      ? null
      : (current! - baseline) / baseline * 100;
}

({double? total, int missing}) libraryValue(
  Iterable<({double? price, int quantity})> entries,
) {
  double total = 0;
  int known = 0, missing = 0;
  for (final entry in entries) {
    if (entry.price == null) {
      missing += entry.quantity;
    } else {
      total += entry.price! * entry.quantity;
      known += entry.quantity;
    }
  }
  return (total: known == 0 ? null : total, missing: missing);
}
