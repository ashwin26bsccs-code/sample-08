import 'package:flutter/foundation.dart';

class VoiceReaderService extends ChangeNotifier {
  VoiceReaderService._();

  static final VoiceReaderService instance = VoiceReaderService._();

  bool _isSpeaking = false;
  String _lastSpokenText = '';
  double _speechRate = 1.0;

  bool get isSpeaking => _isSpeaking;
  String get lastSpokenText => _lastSpokenText;
  double get speechRate => _speechRate;

  void speak(String text) {
    final cleaned = text.trim();
    if (cleaned.isEmpty) return;

    _lastSpokenText = cleaned;
    _isSpeaking = true;
    notifyListeners();
  }

  void stop() {
    if (!_isSpeaking) return;
    _isSpeaking = false;
    notifyListeners();
  }

  void setSpeechRate(double rate) {
    _speechRate = rate.clamp(0.5, 2.0);
    notifyListeners();
  }
}
