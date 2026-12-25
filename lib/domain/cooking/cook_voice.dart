import 'dart:async';

import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Reads steps aloud and hears commands.
abstract class CookVoice {
  /// Completes once the text has been read or [hush] is called.
  Future<void> speak(String text, String language);

  Future<void> hush();

  /// Listens until [stopListening]. False when the phone cannot, or the
  /// microphone was refused.
  Future<bool> listen(String language, void Function(String heard) onHeard);

  Future<void> stopListening();
}

const _locales = {'en': 'en_US', 'fr': 'fr_FR', 'ar': 'ar_DZ'};

class DeviceCookVoice implements CookVoice {
  final _tts = FlutterTts();
  final _speech = SpeechToText();
  bool _isWanted = false;
  bool _isReady = false;
  void Function()? _restart;

  @override
  Future<void> speak(String text, String language) async {
    await _tts.awaitSpeakCompletion(true);
    await _tts.setLanguage(language == 'ar' ? 'ar' : _locales[language]!);
    await _tts.speak(text);
  }

  @override
  Future<void> hush() async => _tts.stop();

  @override
  Future<bool> listen(
    String language,
    void Function(String heard) onHeard,
  ) async {
    _isWanted = true;
    _isReady =
        _isReady ||
        await _speech.initialize(
          // Phones end a session after a short silence, so start another.
          onStatus: (status) {
            if (status == SpeechToText.doneStatus && _isWanted) {
              _restart?.call();
            }
          },
          onError: (_) {},
        );
    if (!_isReady || !_isWanted) return _isReady;
    _restart = () => unawaited(
      _speech.listen(
        onResult: (result) {
          if (_isWanted) onHeard(result.recognizedWords);
        },
        listenOptions: SpeechListenOptions(
          localeId: _locales[language],
          listenFor: const Duration(seconds: 30),
          pauseFor: const Duration(seconds: 8),
          partialResults: true,
        ),
      ),
    );
    _restart!();
    return true;
  }

  @override
  Future<void> stopListening() async {
    _isWanted = false;
    await _speech.cancel();
  }
}
