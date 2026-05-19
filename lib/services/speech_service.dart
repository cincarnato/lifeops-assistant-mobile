import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:permission_handler/permission_handler.dart';

class SpeechService {
  final SpeechToText _speech = SpeechToText();
  bool _isInitialized = false;
  bool _isSupported = true;

  Future<bool> init() async {
    if (_isInitialized) return true;
    if (!_isSupported) return false;
    
    try {
      // Check and request permission
      var status = await Permission.microphone.status;
      if (!status.isGranted) {
        status = await Permission.microphone.request();
        if (!status.isGranted) return false;
      }

      _isInitialized = await _speech.initialize(
        onError: (error) => debugPrint('Error STT: $error'),
        onStatus: (status) => debugPrint('Status STT: $status'),
      );
      return _isInitialized;
    } catch (e) {
      debugPrint('STT no soportado en esta plataforma: $e');
      _isSupported = false;
      return false;
    }
  }

  bool get isListening => _speech.isListening;
  bool get isAvailable => _isInitialized && _isSupported;

  Future<void> startListening({
    required Function(String) onResult,
    required Function() onDone,
    String localeId = 'es-AR',
  }) async {
    if (!_isSupported) return;
    
    if (!_isInitialized) {
      bool ok = await init();
      if (!ok) return;
    }

    try {
      await _speech.listen(
        onResult: (result) {
          onResult(result.recognizedWords);
          if (result.finalResult) {
            Future.delayed(const Duration(milliseconds: 500), onDone);
          }
        },
        localeId: localeId,
        cancelOnError: true,
        listenMode: ListenMode.confirmation,
      );
    } catch (e) {
      debugPrint('Error al iniciar escucha: $e');
    }
  }

  Future<void> stopListening() async {
    if (!_isSupported) return;
    try {
      await _speech.stop();
    } catch (e) {
      debugPrint('Error al detener escucha: $e');
    }
  }

  Future<void> cancelListening() async {
    if (!_isSupported) return;
    try {
      await _speech.cancel();
    } catch (e) {
      debugPrint('Error al cancelar escucha: $e');
    }
  }
}
