import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Where the scanner finds its Gemini key, and whether the user has agreed to
/// send photos. No key is ever committed.
class FridgeScannerConfig {
  static const _keyPreference = 'chefkit_gemini_api_key';
  static const _onDevicePreference = 'chefkit_scanner_on_device';
  static const _consentPreference = 'chefkit_scanner_photo_consent';

  /// Tried in order: the second is used when the first is busy or retired.
  static const geminiModels = ['gemini-3.8-flash', 'gemini-3.5-flash-lite'];

  static Future<String?> loadGeminiApiKey() async {
    const fromBuild = String.fromEnvironment('GEMINI_API_KEY');
    final fromEnv = dotenv.isInitialized ? dotenv.env['GEMINI_API_KEY'] : null;
    final preferences = await SharedPreferences.getInstance();
    for (final candidate in [
      preferences.getString(_keyPreference),
      fromBuild,
      fromEnv,
    ]) {
      final key = candidate?.trim() ?? '';
      if (key.isNotEmpty) return key;
    }
    return null;
  }

  static Future<void> saveGeminiApiKey(String apiKey) async {
    final preferences = await SharedPreferences.getInstance();
    final key = apiKey.trim();
    if (key.isEmpty) {
      await preferences.remove(_keyPreference);
    } else {
      await preferences.setString(_keyPreference, key);
    }
  }

  /// Whether photos are scanned on the phone. Until the user chooses, that is
  /// the case when there is no key for the online model.
  static Future<bool> scansOnDevice() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_onDevicePreference) ??
        await loadGeminiApiKey() == null;
  }

  static Future<void> setScansOnDevice(bool value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_onDevicePreference, value);
  }

  static Future<bool> hasPhotoConsent() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_consentPreference) ?? false;
  }

  static Future<void> rememberPhotoConsent() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_consentPreference, true);
  }
}
