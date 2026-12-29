import 'package:flutter/services.dart';

/// Silences the beep the phone plays each time it starts or stops listening.
/// Android only.
class ListeningCues {
  static const _channel = MethodChannel('chefkit/audio');

  static Future<void> mute(bool isMuted) async {
    try {
      await _channel.invokeMethod<void>('muteCues', isMuted);
    } on MissingPluginException {
      // Other platforms have no listening beep to silence.
    }
  }
}
