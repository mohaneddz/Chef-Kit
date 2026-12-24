import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Resolves optional Gemini API configuration for the Smart Fridge Scanner
/// without hardcoding secrets in source control.
class FridgeScannerConfig {
  static const String _prefsApiKey = 'chefkit_gemini_api_key';
  static const String defaultGeminiModel = 'gemini-2.5-flash';

  static Future<String?> loadGeminiApiKey() async {
    const fromDefine = String.fromEnvironment('GEMINI_API_KEY');
    if (fromDefine.trim().isNotEmpty) return fromDefine.trim();

    try {
      final fromEnv = (dotenv.env['GEMINI_API_KEY'] ?? '').trim();
      if (fromEnv.isNotEmpty) return fromEnv;
    } catch (_) {
      // dotenv may not be initialized in unit/widget tests
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = (prefs.getString(_prefsApiKey) ?? '').trim();
      if (saved.isNotEmpty) return saved;
    } catch (_) {
      // SharedPreferences unavailable
    }

    return null;
  }

  static Future<void> saveGeminiApiKey(String apiKey) async {
    final prefs = await SharedPreferences.getInstance();
    final trimmed = apiKey.trim();
    if (trimmed.isEmpty) {
      await prefs.remove(_prefsApiKey);
    } else {
      await prefs.setString(_prefsApiKey, trimmed);
    }
  }
}
