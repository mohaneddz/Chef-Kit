import 'package:flutter/services.dart';

/// Stops the screen from turning off while someone cooks. Android only.
class ScreenAwake {
  static const _channel = MethodChannel('chefkit/screen');

  static Future<void> set(bool isOn) async {
    try {
      await _channel.invokeMethod<void>('keepOn', isOn);
    } on MissingPluginException {
      // Other platforms keep their usual screen timeout.
    }
  }
}
