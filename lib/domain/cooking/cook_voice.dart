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

/// The recogniser is busy for a moment after a session ends, and its closing
/// beep comes after it reports done.
const _restartPause = Duration(milliseconds: 300);
const _closingBeep = Duration(milliseconds: 400);

class DeviceCookVoice implements CookVoice {
  final _tts = FlutterTts();
  final _speech = SpeechToText();
  ({String language, void Function(String) onHeard})? _wanted;
  Timer? _restart;
  Future<void> _released = Future.value();

  @override
  Future<void> speak(String text, String language) async {
    // The microphone is shut while the phone talks: it would hear itself, and
    // the muted beep would mute the voice too.
    final interrupted = _wanted;
    if (interrupted != null) await stopListening();
    await _released;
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
    await _released;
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
  Future<void> stopListening() {
    if (_wanted == null) return _released;
    _wanted = null;
    _restart?.cancel();
    return _released = () async {
      await _speech.cancel();
      await Future<void>.delayed(_closingBeep);
      await ListeningCues.mute(false);
    }();
  }
}
