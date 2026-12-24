import 'dart:async';
import 'dart:convert';

import 'package:chefkit/domain/fridge_scanner/detected_ingredient.dart';
import 'package:chefkit/domain/fridge_scanner/fridge_scanner_config.dart';
import 'package:chefkit/domain/fridge_scanner/ingredient_normalizer.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;

enum FridgeVisionErrorCode {
  apiKeyMissing,
  unauthorized,
  networkError,
  rateLimited,
  timeout,
  invalidResponse,
}

class FridgeVisionException implements Exception {
  final FridgeVisionErrorCode code;

  const FridgeVisionException(this.code);

  @override
  String toString() => 'FridgeVisionException($code)';
}

/// Finds ingredients in a photo. The UI only knows this interface, so another
/// model can replace Gemini.
abstract class FridgeVisionService {
  Future<FridgeScanResult> analyzeImage({
    required Uint8List imageBytes,
    required List<Map<String, String>> catalog,
    required Set<String> existingInventoryKeys,
  });
}

class GeminiFridgeVisionService implements FridgeVisionService {
  final http.Client _client;
  final Future<String?> Function() _apiKeyProvider;

  GeminiFridgeVisionService({
    http.Client? httpClient,
    Future<String?> Function()? apiKeyProvider,
  }) : _client = httpClient ?? http.Client(),
       _apiKeyProvider = apiKeyProvider ?? FridgeScannerConfig.loadGeminiApiKey;

  @override
  Future<FridgeScanResult> analyzeImage({
    required Uint8List imageBytes,
    required List<Map<String, String>> catalog,
    required Set<String> existingInventoryKeys,
  }) async {
    final apiKey = await _apiKeyProvider();
    if (apiKey == null) {
      throw const FridgeVisionException(FridgeVisionErrorCode.apiKeyMissing);
    }

    final photo = await compute(prepareForUpload, imageBytes);
    final body = jsonEncode({
      'contents': [
        {
          'parts': [
            {
              'inlineData': {
                'mimeType': 'image/jpeg',
                'data': base64Encode(photo),
              },
            },
            {
              'text': _prompt([for (final item in catalog) item['name_en']!]),
            },
          ],
        },
      ],
      'generationConfig': {
        'responseMimeType': 'application/json',
        'thinkingConfig': {'thinkingLevel': 'LOW'},
      },
    });

    late http.Response response;
    for (final model in FridgeScannerConfig.geminiModels) {
      response = await _post(model, apiKey, body);
      final isUnavailable =
          response.statusCode == 404 ||
          response.statusCode == 429 ||
          response.statusCode >= 500;
      if (!isUnavailable) break;
    }

    return FridgeScanResult(
      detections: IngredientNormalizer.normalizeAndGroup(
        rawDetections: parseGeminiResponse(_checked(response)),
        catalog: catalog,
        existingInventoryKeys: existingInventoryKeys,
      ),
    );
  }

  Future<http.Response> _post(String model, String apiKey, String body) async {
    try {
      return await _client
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
    } on TimeoutException {
      throw const FridgeVisionException(FridgeVisionErrorCode.timeout);
    } catch (_) {
      throw const FridgeVisionException(FridgeVisionErrorCode.networkError);
    }
  }

  static String _checked(http.Response response) {
    final body = utf8.decode(response.bodyBytes, allowMalformed: true);
    final code = switch (response.statusCode) {
      200 => null,
      401 || 403 => FridgeVisionErrorCode.unauthorized,
      // Gemini answers 400, not 401, when the key is malformed.
      400 when body.contains('API_KEY') || body.contains('API key') =>
        FridgeVisionErrorCode.unauthorized,
      429 => FridgeVisionErrorCode.rateLimited,
      _ => FridgeVisionErrorCode.invalidResponse,
    };
    if (code != null) throw FridgeVisionException(code);
    return body;
  }

  @visibleForTesting
  static List<RawIngredientDetection> parseGeminiResponse(String body) {
    try {
      final parts = jsonDecode(body)['candidates'][0]['content']['parts'];
      final text = [
        for (final part in parts as List)
          if (part['thought'] != true) part['text'] ?? '',
      ].join();
      final start = text.indexOf('[');
      final entries = jsonDecode(
        text.substring(start, text.lastIndexOf(']') + 1),
      );
      return [
        for (final entry in entries as List)
          if ('${entry['label'] ?? ''}'.trim().isNotEmpty)
            RawIngredientDetection(
              label: '${entry['label']}'.trim(),
              isCertain: entry['certain'] == true,
              box: _box(entry['box_2d']),
            ),
      ];
    } catch (_) {
      throw const FridgeVisionException(FridgeVisionErrorCode.invalidResponse);
    }
  }

  static NormalizedBoundingBox? _box(Object? raw) {
    if (raw is! List || raw.length != 4 || raw.any((e) => e is! num)) {
      return null;
    }
    final box = NormalizedBoundingBox.fromGemini(raw.cast<num>());
    return box.isValid ? box : null;
  }

  static String _prompt(List<String> catalogNames) =>
      '''
Detect every food ingredient you can see in this photo of a fridge or kitchen.
Use a name from this list whenever one fits: ${catalogNames.join(', ')}.
If none fits, use a short English name.
Read packaging labels when they are legible. Ignore shelves, empty containers and people.
Return a JSON array with one object per visible item:
- "label": the ingredient name
- "certain": true only if the item or its packaging is clearly recognisable; false if it is hidden, blurry or a guess
- "box_2d": [ymin, xmin, ymax, xmax] normalized to 0-1000
Return [] if there is no food.
''';
}

/// Shrinks the photo and applies its rotation tag, so the boxes that come back
/// line up with the upright photo shown on screen.
@visibleForTesting
Uint8List prepareForUpload(Uint8List bytes) {
  const maxEdge = 1280;
  img.Image? photo;
  try {
    photo = img.decodeImage(bytes);
  } catch (_) {
    photo = null;
  }
  if (photo == null) return bytes;
  var upright = img.bakeOrientation(photo);
  if (upright.width > maxEdge || upright.height > maxEdge) {
    upright = upright.width >= upright.height
        ? img.copyResize(upright, width: maxEdge)
        : img.copyResize(upright, height: maxEdge);
  }
  return img.encodeJpg(upright, quality: 85);
}

/// Hand-placed labels for `assets/images/sample_fridge.jpg`, so the review step
/// can be tried without a key or a connection. No model runs here.
class SampleFridgeVisionService implements FridgeVisionService {
  static const _labels = [
    ('Tomato', true, [518, 685, 580, 865]),
    ('Lemon', true, [566, 640, 616, 728]),
    ('Carrot', true, [646, 608, 745, 780]),
    ('Cheddar Cheese', true, [432, 650, 466, 788]),
    ('Eggs', false, [212, 208, 275, 420]),
    ('Milk', false, [265, 212, 468, 404]),
  ];

  @override
  Future<FridgeScanResult> analyzeImage({
    required Uint8List imageBytes,
    required List<Map<String, String>> catalog,
    required Set<String> existingInventoryKeys,
  }) async => FridgeScanResult(
    isSample: true,
    detections: IngredientNormalizer.normalizeAndGroup(
      rawDetections: [
        for (final (label, isCertain, box) in _labels)
          RawIngredientDetection(
            label: label,
            isCertain: isCertain,
            box: NormalizedBoundingBox.fromGemini(box),
          ),
      ],
      catalog: catalog,
      existingInventoryKeys: existingInventoryKeys,
    ),
  );
}
