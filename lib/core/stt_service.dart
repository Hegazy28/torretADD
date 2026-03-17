import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_recognition_error.dart';

class SttService extends ChangeNotifier {
  final SpeechToText _speechToText = SpeechToText();

  bool _isInitialized = false;
  bool _isListening = false;
  String _lastWords = '';
  String _partialWords = '';
  SpeechRecognitionError? _lastError;

  // ---------- Getters ----------
  bool get isInitialized => _isInitialized;
  bool get isListening => _isListening;
  String get lastWords => _lastWords;
  String get partialWords => _partialWords;
  SpeechRecognitionError? get lastError => _lastError;

  /// Initialize the STT service with mic permission check.
  Future<bool> initialize() async {
    if (_isInitialized) return true;

    // Request microphone permission (required on Windows 10)
    final micStatus = await Permission.microphone.request();
    if (!micStatus.isGranted) {
      _lastError =
          SpeechRecognitionError('microphone_permission_denied', false);
      notifyListeners();
      return false;
    }

    _isInitialized = await _speechToText.initialize(
      onError: _handleError,
      onStatus: _handleStatus,
      debugLogging: true, // set to false in production
    );

    notifyListeners();
    return _isInitialized;
  }

  /// Start listening for speech.
  Future<void> startListening({
    String localeId = '',
    Duration listenFor = const Duration(seconds: 30),
    Duration pauseFor = const Duration(seconds: 3),
    bool partialResults = true,
  }) async {
    if (!_isInitialized) {
      final initialized = await initialize();
      if (!initialized) return;
    }

    if (_isListening) return;

    _lastWords = '';
    _partialWords = '';
    _lastError = null;

    await _speechToText.listen(
      onResult: _handleResult,
      listenFor: listenFor,
      pauseFor: pauseFor,
      partialResults: partialResults,
      localeId: localeId.isEmpty ? null : localeId,
      cancelOnError: true,
      listenMode: ListenMode.confirmation,
    );

    _isListening = true;
    notifyListeners();
  }

  /// Stop listening.
  Future<void> stopListening() async {
    if (!_isListening) return;
    await _speechToText.stop();
    _isListening = false;
    notifyListeners();
  }

  /// Cancel listening without returning a result.
  Future<void> cancelListening() async {
    if (!_isListening) return;
    await _speechToText.cancel();
    _isListening = false;
    _partialWords = '';
    notifyListeners();
  }

  /// Returns available locales on the device.
  Future<List<LocaleName>> getAvailableLocales() async {
    if (!_isInitialized) await initialize();
    return await _speechToText.locales();
  }

  /// Returns the system's default locale.
  Future<LocaleName?> getSystemLocale() async {
    if (!_isInitialized) await initialize();
    return await _speechToText.systemLocale();
  }

  /// Clear last recognized words.
  void clearWords() {
    _lastWords = '';
    _partialWords = '';
    notifyListeners();
  }

  // ---------- Private Handlers ----------

  void _handleResult(SpeechRecognitionResult result) {
    if (result.finalResult) {
      _lastWords = result.recognizedWords;
      _partialWords = '';
    } else {
      _partialWords = result.recognizedWords;
    }
    notifyListeners();
  }

  void _handleError(SpeechRecognitionError error) {
    _lastError = error;
    _isListening = false;
    notifyListeners();
  }

  void _handleStatus(String status) {
    if (status == 'done' || status == 'notListening') {
      _isListening = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _speechToText.cancel();
    super.dispose();
  }
}
