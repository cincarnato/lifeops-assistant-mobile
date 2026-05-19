import 'dart:convert';
import 'lifeops_api_client.dart';
import '../models/agent_option.dart';
import '../models/agent_session_response.dart';
import '../models/agent_message_response.dart';

class AgentService {
  final LifeOpsApiClient _apiClient;

  AgentService(this._apiClient);

  Future<List<AgentOption>> getAgents() async {
    try {
      final response = await _apiClient.get('/api/ai/agent');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List agentsList = data['agents'] ?? [];
        return agentsList.map((json) => AgentOption.fromJson(json)).toList();
      }
    } catch (e) {
      // Log error
    }
    // Return default agent if empty or error
    return [AgentOption(identifier: 'default', description: 'Default Agent')];
  }

  Future<AgentSessionResponse> createSession(String identifier) async {
    final response = await _apiClient.post('/api/ai/agent/session', {
      'identifier': identifier,
    });

    if (response.statusCode == 200) {
      return AgentSessionResponse.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to create session: ${response.statusCode}');
    }
  }

  Future<AgentMessageResponse> sendMessage({
    required String message,
    String? sessionId,
    required String identifier,
  }) async {
    final body = {
      'message': message,
      'identifier': identifier,
    };
    if (sessionId != null) {
      body['sessionId'] = sessionId;
    }

    final response = await _apiClient.post('/api/ai/agent/message', body);

    if (response.statusCode == 200) {
      return AgentMessageResponse.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to send message: ${response.statusCode}');
    }
  }
}
