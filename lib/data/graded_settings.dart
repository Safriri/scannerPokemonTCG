import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/graded_prices.dart';

class PreferencesGradedCache implements GradedCache {
  @override
  Future<String?> read(String key) async =>
      (await SharedPreferences.getInstance()).getString(key);
  @override
  Future<void> write(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setString(key, value)) {
      throw StateError('No se pudo guardar la caché.');
    }
  }
}

class GradedSettings {
  static const _storage = FlutterSecureStorage();
  static const _key = 'pokemon_price_tracker_api_key';
  Future<String?> readKey() => _storage.read(key: _key);
  Future<void> saveKey(String key) =>
      _storage.write(key: _key, value: key.trim());
  Future<void> deleteKey() => _storage.delete(key: _key);
}
