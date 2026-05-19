class AgentMessageResponse {
  final String? agentIdentifier;
  final String sessionId;
  final String message;
  final String? navigationPath;

  AgentMessageResponse({
    this.agentIdentifier,
    required this.sessionId,
    required this.message,
    this.navigationPath,
  });

  factory AgentMessageResponse.fromJson(Map<String, dynamic> json) {
    return AgentMessageResponse(
      agentIdentifier: json['agentIdentifier'],
      sessionId: json['sessionId'] ?? '',
      message: json['message'] ?? '',
      navigationPath: json['navigationPath'],
    );
  }
}
