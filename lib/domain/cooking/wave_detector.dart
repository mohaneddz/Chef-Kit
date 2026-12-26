/// Notices a hand passing over the camera: the picture darkens sharply, then
/// brightens again shortly after.
class WaveDetector {
  static const _darkShare = 0.6;
  static const _longest = Duration(milliseconds: 1200);
  static const _restAfter = Duration(milliseconds: 1200);

  /// Too dim to tell a hand from the room.
  static const _minimumLight = 30.0;

  double? _usual;
  DateTime? _darkSince;
  DateTime? _lastWave;

  /// Feed the average brightness (0 to 255) of each frame. True on a wave.
  bool add(double brightness, DateTime at) {
    final usual = _usual ?? brightness;
    final isDark = usual > _minimumLight && brightness < usual * _darkShare;
    if (isDark) {
      _darkSince ??= at;
      // A light switched off is not a wave: accept the new level.
      if (at.difference(_darkSince!) > _longest) {
        _usual = brightness;
        _darkSince = null;
      }
      return false;
    }
    _usual = usual * 0.9 + brightness * 0.1;
    if (_darkSince == null) return false;
    _darkSince = null;
    if (_lastWave != null && at.difference(_lastWave!) < _restAfter) {
      return false;
    }
    _lastWave = at;
    return true;
  }
}
