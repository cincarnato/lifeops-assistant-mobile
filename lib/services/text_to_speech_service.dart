import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

class TextToSpeechService {
  final FlutterTts _tts = FlutterTts();
  bool _isEnabled = true;
  bool _isSupported = true;

  TextToSpeechService() {
    _init();
  }

  Future<void> _init() async {
    try {
      await _tts.setLanguage('es-AR');
      await _tts.setSpeechRate(0.5);
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);
    } catch (e) {
      debugPrint('TTS no soportado en esta plataforma: $e');
      _isSupported = false;
    }
  }

  bool get isEnabled => _isEnabled && _isSupported;
  set isEnabled(bool value) => _isEnabled = value;

  Future<void> speak(String text) async {
    if (!isEnabled || !_isSupported) return;
    try {
      await _tts.speak(text);
    } catch (e) {
      debugPrint('Error al reproducir TTS: $e');
    }
  }

  Future<void> stop() async {
    if (!_isSupported) return;
    try {
      await _tts.stop();
    } catch (e) {
      debugPrint('Error al detener TTS: $e');
    }
  }

  void setCompletionHandler(Function() onComplete) {
    if (!_isSupported) return;
    _tts.setCompletionHandler(() => onComplete());
  }

  void setStartHandler(Function() onStart) {
    if (!_isSupported) return;
    _tts.setStartHandler(() => onStart());
  }

  void setErrorHandler(Function(dynamic) onError) {
    if (!_isSupported) return;
    _tts.setErrorHandler((msg) => onError(msg));
  }
}
