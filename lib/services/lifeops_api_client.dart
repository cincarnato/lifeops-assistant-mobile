import 'dart:convert';
import 'package:http/http.dart' as http;
import 'lifeops_config_storage.dart';
import '../models/lifeops_config.dart';

class LifeOpsApiClient {
  final LifeOpsConfigStorage _configStorage;

  LifeOpsApiClient(this._configStorage);

  Future<http.Response> get(String path) async {
    final config = await _requireConfig();
    final url = _buildUri(config.baseUrl, path);
    return http.get(
      url,
      headers: _getHeaders(config.apiKey),
    ).timeout(const Duration(seconds: 120));
  }

  Future<http.Response> post(String path, dynamic body) async {
    final config = await _requireConfig();
    final url = _buildUri(config.baseUrl, path);
    return http.post(
      url,
      headers: _getHeaders(config.apiKey),
      body: jsonEncode(body),
    ).timeout(const Duration(seconds: 120));
  }

  Uri _buildUri(String baseUrl, String path) {
    // Eliminar barra final de baseUrl si existe
    String normalizedBase = baseUrl.endsWith('/') 
        ? baseUrl.substring(0, baseUrl.length - 1) 
        : baseUrl;
    
    // Asegurar que path comience con /
    String normalizedPath = path.startsWith('/') ? path : '/$path';
    
    return Uri.parse('$normalizedBase$normalizedPath');
  }

  Future<LifeOpsConfig> _requireConfig() async {
    final config = await _configStorage.getConfig();
    if (config == null || !config.isValid) {
      throw Exception('LifeOps not configured');
    }
    return config;
  }

  Map<String, String> _getHeaders(String apiKey) {
    return {
      'Content-Type': 'application/json',
      'authorization': apiKey,
    };
  }
}
