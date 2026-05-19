import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/lifeops_config.dart';

class LifeOpsConfigStorage {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );
  
  static const _keyBaseUrl = 'lifeops_base_url';
  static const _keyApiKey = 'lifeops_api_key';

  Future<void> saveConfig(LifeOpsConfig config) async {
    try {
      await _storage.write(key: _keyBaseUrl, value: config.baseUrl.trim());
      await _storage.write(key: _keyApiKey, value: config.apiKey.trim());
    } catch (e) {
      debugPrint('Error al guardar configuración (posible falta de soporte en esta plataforma): $e');
    }
  }

  Future<LifeOpsConfig?> getConfig() async {
    try {
      final baseUrl = await _storage.read(key: _keyBaseUrl);
      final apiKey = await _storage.read(key: _keyApiKey);

      if (baseUrl == null || apiKey == null) return null;

      return LifeOpsConfig(baseUrl: baseUrl, apiKey: apiKey);
    } catch (e) {
      debugPrint('Error al leer configuración (posible falta de soporte en esta plataforma): $e');
      return null;
    }
  }

  Future<void> clearConfig() async {
    try {
      await _storage.delete(key: _keyBaseUrl);
      await _storage.delete(key: _keyApiKey);
    } catch (e) {
      debugPrint('Error al limpiar configuración: $e');
    }
  }
}
