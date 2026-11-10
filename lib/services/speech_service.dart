import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

class SpeechService extends ChangeNotifier {
  final SpeechToText _speech = SpeechToText();

  bool _ready = false;
  bool _listening = false;
  bool _isFinal = false;
  String _words = '';
  String? _error;

  bool get listening => _listening;
  bool get isFinal => _isFinal;
  String get words => _words;
  String? get error => _error;

  Future<void> toggle() => _listening ? stop() : start();

  Future<void> start() async {
    if (!_ready) {
      _ready = await _speech.initialize(onStatus: _onStatus, onError: _onError);
      if (!_ready) {
        _error = 'Speech recognition is not available on this phone';
        notifyListeners();
        return;
      }
    }

    _words = '';
    _error = null;
    _isFinal = false;
    _listening = true;
    notifyListeners();

    await _speech.listen(
      onResult: _onResult,
      listenFor: const Duration(seconds: 60),
      pauseFor: const Duration(seconds: 3),
      listenOptions: SpeechListenOptions(
        partialResults: true,
        cancelOnError: true,
        listenMode: ListenMode.dictation,
      ),
    );
  }

  Future<void> stop() async {
    await _speech.stop();
    _listening = false;
    notifyListeners();
  }

  void _onResult(SpeechRecognitionResult result) {
    _words = result.recognizedWords;
    _isFinal = result.finalResult;
    notifyListeners();
  }

  void _onStatus(String status) {
    if (status == 'done' || status == 'notListening') {
      _listening = false;
      notifyListeners();
    }
  }

  void _onError(SpeechRecognitionError error) {
    _listening = false;
    final msg = error.errorMsg;
    _error = (msg.contains('no_match') || msg.contains('timeout'))
        ? 'Didn’t catch that. Try again.'
        : 'Microphone problem ($msg)';
    notifyListeners();
  }

  @override
  void dispose() {
    _speech.cancel();
    super.dispose();
  }
}
