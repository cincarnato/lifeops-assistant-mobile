import 'package:flutter/material.dart';
import '../models/agent_option.dart';
import '../models/chat_message.dart';
import '../models/lifeops_config.dart';
import '../services/lifeops_config_storage.dart';
import '../services/agent_service.dart';
import '../services/speech_service.dart';
import '../services/text_to_speech_service.dart';

enum AssistantState { idle, listening, processing, speaking, error }

class AssistantController extends ChangeNotifier {
  final LifeOpsConfigStorage _configStorage;
  final AgentService _agentService;
  final SpeechService _speechService;
  final TextToSpeechService _ttsService;

  AssistantController(
    this._configStorage,
    this._agentService,
    this._speechService,
    this._ttsService,
  ) {
    _init();
  }

  bool _isConfigured = false;
  bool get isConfigured => _isConfigured;

  LifeOpsConfig? _config;
  LifeOpsConfig? get config => _config;

  List<AgentOption> _agents = [];
  List<AgentOption> get agents => _agents;

  String? _selectedAgentIdentifier;
  String? get selectedAgentIdentifier => _selectedAgentIdentifier;

  String? _sessionId;
  String? get sessionId => _sessionId;

  final List<ChatMessage> _messages = [];
  List<ChatMessage> get messages => _messages;

  AssistantState _state = AssistantState.idle;
  AssistantState get state => _state;

  String _interimSpeech = '';
  String get interimSpeech => _interimSpeech;

  bool _navigationEnabled = true;
  bool get navigationEnabled => _navigationEnabled;

  bool get isTtsEnabled => _ttsService.isEnabled;

  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  Future<void> _init() async {
    _config = await _configStorage.getConfig();
    _isConfigured = _config != null && _config!.isValid;
    
    _ttsService.setStartHandler(() {
      _state = AssistantState.speaking;
      notifyListeners();
    });
    
    _ttsService.setCompletionHandler(() {
      _state = AssistantState.idle;
      notifyListeners();
    });

    if (_isConfigured) {
      await loadAgents();
    }
    notifyListeners();
  }

  Future<void> setConfig(LifeOpsConfig config) async {
    await _configStorage.saveConfig(config);
    _config = config;
    _isConfigured = true;
    await loadAgents();
    notifyListeners();
  }

  Future<void> loadAgents() async {
    _agents = await _agentService.getAgents();
    if (_agents.isNotEmpty && _selectedAgentIdentifier == null) {
      _selectedAgentIdentifier = _agents.first.identifier;
    }
    notifyListeners();
  }

  void selectAgent(String identifier) {
    _selectedAgentIdentifier = identifier;
    _sessionId = null;
    _messages.clear();
    _messages.add(ChatMessage(
      role: MessageRole.assistant,
      content: 'Hola. Decime qué tarea querés registrar y la guardo por vos.',
    ));
    notifyListeners();
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    final userMessage = ChatMessage(role: MessageRole.user, content: text);
    _messages.add(userMessage);
    _state = AssistantState.processing;
    notifyListeners();

    try {
      final response = await _agentService.sendMessage(
        message: text,
        sessionId: _sessionId,
        identifier: _selectedAgentIdentifier ?? 'default',
      );

      _sessionId = response.sessionId;
      final assistantMessage = ChatMessage(
        role: MessageRole.assistant,
        content: response.message,
      );
      _messages.add(assistantMessage);
      _state = AssistantState.idle;
      
      if (_ttsService.isEnabled) {
        await _ttsService.speak(response.message);
      }
      
      if (_navigationEnabled && response.navigationPath != null) {
        // TODO: Implement navigation logic
        print('Navigation requested to: ${response.navigationPath}');
      }
    } catch (e) {
      _state = AssistantState.error;
      _messages.add(ChatMessage(
        role: MessageRole.assistant,
        content: 'No pude procesar el pedido. Probá de nuevo en unos segundos.',
        status: MessageStatus.error,
      ));
    }
    notifyListeners();
  }

  Future<void> startListening() async {
    if (_state == AssistantState.processing || _state == AssistantState.speaking) return;
    
    await _ttsService.stop();
    bool available = await _speechService.init();
    if (available) {
      _state = AssistantState.listening;
      _interimSpeech = '';
      notifyListeners();
      
      await _speechService.startListening(
        onResult: (text) {
          _interimSpeech = text;
          notifyListeners();
        },
        onDone: () {
          if (_interimSpeech.isNotEmpty) {
            final textToSend = _interimSpeech;
            _interimSpeech = '';
            sendMessage(textToSend);
          } else {
             _state = AssistantState.idle;
             notifyListeners();
          }
        },
      );
    }
  }

  Future<void> stopListening() async {
    if (_state == AssistantState.listening) {
      await _speechService.stopListening();
    }
  }

  void toggleTts() {
    _ttsService.isEnabled = !_ttsService.isEnabled;
    if (!_ttsService.isEnabled) {
      _ttsService.stop();
    }
    notifyListeners();
  }

  void stopSpeaking() {
    _ttsService.stop();
    _state = AssistantState.idle;
    notifyListeners();
  }

  void toggleNavigation() {
    _navigationEnabled = !_navigationEnabled;
    notifyListeners();
  }
  
  Future<void> startNewSession() async {
    if (_selectedAgentIdentifier == null) return;
    try {
      final response = await _agentService.createSession(_selectedAgentIdentifier!);
      _sessionId = response.sessionId;
      _messages.clear();
      _messages.add(ChatMessage(
        role: MessageRole.assistant,
        content: 'Nueva sesión iniciada. ¿Qué tarea querés registrar?',
      ));
      notifyListeners();
    } catch (e) {
      // Handle error
    }
  }

  void toggleTheme() {
    if (_themeMode == ThemeMode.light) {
      _themeMode = ThemeMode.dark;
    } else {
      _themeMode = ThemeMode.light;
    }
    notifyListeners();
  }
}
