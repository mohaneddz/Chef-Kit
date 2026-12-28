import 'dart:async';

import 'package:chefkit/common/listening_cues.dart';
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

/// The recogniser is busy for a moment after a session ends.
const _restartPause = Duration(milliseconds: 300);

/// The closing beep starts after the session is cancelled and lasts most of a
/// second.
const _closingBeep = Duration(milliseconds: 1500);

class DeviceCookVoice implements CookVoice {
  final _tts = FlutterTts();
  final _speech = SpeechToText();
  ({String language, void Function(String) onHeard})? _wanted;
  Timer? _restart;
  Timer? _unmute;

  @override
  Future<void> speak(String text, String language) async {
    // The microphone is shut while the phone talks: it would hear itself.
    final interrupted = _wanted;
    if (interrupted != null) await stopListening();
    await _tts.awaitSpeakCompletion(true);
    await _tts.setLanguage(language == 'ar' ? 'ar' : _locales[language]!);
    await _tts.speak(text);
    if (interrupted != null && _wanted == null) {
      await listen(interrupted.language, interrupted.onHeard);
    }
  }

  @override
  Future<void> hush() async => _tts.stop();

  @override
  Future<bool> listen(
    String language,
    void Function(String heard) onHeard,
  ) async {
    final wanted = (language: language, onHeard: onHeard);
    _wanted = wanted;
    final isReady = await _speech.initialize();
    if (!isReady || _wanted != wanted) return isReady;
    // The recogniser is shared by the whole app and keeps the first listeners
    // it was given, so take them over on every listen.
    _speech.statusListener = (status) {
      if (status == SpeechToText.doneStatus) _listenAgain();
    };
    _speech.errorListener = (_) => _listenAgain();
    _unmute?.cancel();
    await ListeningCues.mute(true);
    if (_wanted == wanted) await _startSession();
    return true;
  }

  /// Phones end a session after a short silence, so start another.
  void _listenAgain() {
    _restart?.cancel();
    if (_wanted == null) return;
    _restart = Timer(_restartPause, () => unawaited(_startSession()));
  }

  Future<void> _startSession() async {
    final wanted = _wanted;
    if (wanted == null || _speech.isListening) return;
    await _speech.listen(
      onResult: (result) {
        if (_wanted == wanted) wanted.onHeard(result.recognizedWords);
      },
      listenOptions: SpeechListenOptions(
        localeId: _locales[wanted.language],
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 8),
        partialResults: true,
      ),
    );
  }

  @override
  Future<void> stopListening() async {
    if (_wanted == null) return;
    _wanted = null;
    _restart?.cancel();
    await _speech.cancel();
    _unmute = Timer(_closingBeep, () => unawaited(ListeningCues.mute(false)));
  }
}
