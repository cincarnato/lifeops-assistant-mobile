class LifeOpsConfig {
  final String baseUrl;
  final String apiKey;

  LifeOpsConfig({
    required this.baseUrl,
    required this.apiKey,
  });

  bool get isValid => baseUrl.isNotEmpty && apiKey.isNotEmpty;

  Map<String, String> toJson() {
    return {
      'baseUrl': baseUrl,
      'apiKey': apiKey,
    };
  }

  factory LifeOpsConfig.fromJson(Map<String, dynamic> json) {
    return LifeOpsConfig(
      baseUrl: json['baseUrl'] ?? '',
      apiKey: json['apiKey'] ?? '',
    );
  }
}
