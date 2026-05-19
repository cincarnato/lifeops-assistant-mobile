class AgentSessionResponse {
  final String? agentIdentifier;
  final String sessionId;

  AgentSessionResponse({
    this.agentIdentifier,
    required this.sessionId,
  });

  factory AgentSessionResponse.fromJson(Map<String, dynamic> json) {
    return AgentSessionResponse(
      agentIdentifier: json['agentIdentifier'],
      sessionId: json['sessionId'] ?? '',
    );
  }
}
