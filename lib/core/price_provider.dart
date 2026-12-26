import 'card.dart';

abstract interface class PriceProvider {
  Future<CardPrice?> getPrice(
    String cardId, {
    String language = 'es',
    bool refresh = false,
  });
}
