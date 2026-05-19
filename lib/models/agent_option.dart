class AgentOption {
  final String identifier;
  final String description;

  AgentOption({
    required this.identifier,
    this.description = '',
  });

  factory AgentOption.fromJson(Map<String, dynamic> json) {
    return AgentOption(
      identifier: json['identifier'] ?? '',
      description: json['description'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'identifier': identifier,
      'description': description,
    };
  }
}
