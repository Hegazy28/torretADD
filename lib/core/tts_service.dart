import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

class TtsService extends ChangeNotifier {
  late FlutterTts _flutterTts;
  bool _isInitialized = false;

  // TTS state
  bool isPlaying = false;

  TtsService() {
    _initialize();
  }

  Future<void> _initialize() async {
    _flutterTts = FlutterTts();

    // Set Arabic Saudi Arabia
    await _flutterTts.setLanguage("ar-SA");

    // Set default parameters
    await _flutterTts.setVolume(1);
    await _flutterTts.setSpeechRate(0.7);
    await _flutterTts.setPitch(1.0);
    await _flutterTts.awaitSpeakCompletion(true);

    // Set handlers
    _flutterTts.setStartHandler(() {
      isPlaying = true;
      notifyListeners();
    });

    _flutterTts.setCompletionHandler(() {
      isPlaying = false;
      notifyListeners();
    });

    _flutterTts.setCancelHandler(() {
      isPlaying = false;
      notifyListeners();
    });

    _flutterTts.setErrorHandler((msg) {
      isPlaying = false;
      notifyListeners();

      print("TTS Error: $msg");
    });

    _isInitialized = true;
  }

  Future<void> speak(String text) async {
    if (!_isInitialized) await _initialize();
    if (text.isNotEmpty) {
      // isPlaying = true;
      // print("starting to speak: $text");
      await _flutterTts.speak(text);
      // isPlaying = false; // Reset playing state after speaking
      print("finished speaking: $text");
      //isPlaying = false; // Ensure state is reset after speaking
      notifyListeners();
    }
  }

  Future<void> stop() async {
    await _flutterTts.stop();
    //isPlaying = false;
    notifyListeners();
  }

  Future<void> pause() async {
    await _flutterTts.pause();
  }

  @override
  void dispose() {
    super.dispose();
    _flutterTts.stop();
  }
}
