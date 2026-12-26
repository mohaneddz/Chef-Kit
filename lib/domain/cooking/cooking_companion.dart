import 'dart:async';
import 'dart:convert';

import 'package:chefkit/domain/fridge_scanner/fridge_scanner_config.dart';
import 'package:http/http.dart' as http;

/// Answers questions about the dish being cooked, using Google Gemini.
class CookingCompanion {
  final http.Client _client;

  CookingCompanion({http.Client? client}) : _client = client ?? http.Client();

  /// Null when no model gave an answer.
  Future<String?> ask({
    required String apiKey,
    required String dish,
    required List<String> ingredients,
    required List<String> steps,
    required String question,
    required String language,
  }) async {
    final body = jsonEncode({
      'systemInstruction': {
        'parts': [
          {
            'text':
                'You help someone cook one recipe. Answer in the language with '
                'code "$language", in at most three short sentences. Only answer '
                'about cooking. If food safety or an allergy is involved, say '
                'what to check and do not guarantee anything.\n'
                'Recipe: $dish\nIngredients: ${ingredients.join('; ')}\n'
                'Steps: ${steps.join(' ')}',
          },
        ],
      },
      'contents': [
        {
          'role': 'user',
          'parts': [
            {'text': question},
          ],
        },
      ],
    });
    for (final model in FridgeScannerConfig.geminiModels) {
      try {
        final response = await _client
            .post(
              Uri.https(
                'generativelanguage.googleapis.com',
                '/v1beta/models/$model:generateContent',
              ),
              headers: {
                'Content-Type': 'application/json',
                'x-goog-api-key': apiKey,
              },
              body: body,
            )
            .timeout(const Duration(seconds: 30));
        if (response.statusCode != 200) continue;
        final parts =
            jsonDecode(
                  utf8.decode(response.bodyBytes),
                )['candidates'][0]['content']['parts']
                as List;
        final answer = [
          for (final part in parts)
            if (part['thought'] != true) part['text'] ?? '',
        ].join().trim();
        if (answer.isNotEmpty) return answer;
      } on TimeoutException {
        continue;
      } on http.ClientException {
        return null;
      } on FormatException {
        continue;
      }
    }
    return null;
  }
}
