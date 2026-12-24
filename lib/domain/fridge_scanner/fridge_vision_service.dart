import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:chefkit/domain/fridge_scanner/detected_ingredient.dart';
import 'package:chefkit/domain/fridge_scanner/fridge_scanner_config.dart';
import 'package:chefkit/domain/fridge_scanner/ingredient_normalizer.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;

enum FridgeVisionErrorCode {
  apiKeyMissing,
  networkError,
  unauthorized,
  rateLimited,
  invalidResponse,
  timeout,
}

class FridgeVisionException implements Exception {
  final FridgeVisionErrorCode code;
  final String message;

  const FridgeVisionException(this.code, this.message);

  @override
  String toString() => 'FridgeVisionException($code): $message';
}

/// Abstract vision backend contract so cloud VLMs, on-device ONNX models,
/// or offline demo providers can be swapped without modifying UI code.
abstract class FridgeVisionService {
  Future<FridgeScanResult> analyzeImage({
    required Uint8List imageBytes,
    required List<Map<String, String>> catalog,
    required Set<String> existingInventoryKeys,
    bool isSampleDemo = false,
  });
}

/// Primary production backend powered by Gemini 2.5 Flash structured 2D spatial grounding.
class GeminiFridgeVisionService implements FridgeVisionService {
  final http.Client _httpClient;
  final Future<String?> Function() _apiKeyProvider;
  final String modelName;

  GeminiFridgeVisionService({
    http.Client? httpClient,
    Future<String?> Function()? apiKeyProvider,
    this.modelName = FridgeScannerConfig.defaultGeminiModel,
  }) : _httpClient = httpClient ?? http.Client(),
       _apiKeyProvider = apiKeyProvider ?? FridgeScannerConfig.loadGeminiApiKey;

  @override
  Future<FridgeScanResult> analyzeImage({
    required Uint8List imageBytes,
    required List<Map<String, String>> catalog,
    required Set<String> existingInventoryKeys,
    bool isSampleDemo = false,
  }) async {
    final stopwatch = Stopwatch()..start();

    if (isSampleDemo) {
      return DemoFridgeVisionService().analyzeImage(
        imageBytes: imageBytes,
        catalog: catalog,
        existingInventoryKeys: existingInventoryKeys,
        isSampleDemo: true,
      );
    }

    final apiKey = await _apiKeyProvider();
    if (apiKey == null || apiKey.trim().isEmpty) {
      throw const FridgeVisionException(
        FridgeVisionErrorCode.apiKeyMissing,
        'No Gemini API key configured. Add a free Google AI Studio key in scanner settings, try the sample fridge demo, or enter ingredients manually.',
      );
    }

    final optimizedJpeg = _compressForUpload(imageBytes);
    final base64Image = base64Encode(optimizedJpeg);

    final catalogNames = catalog
        .map((e) => e['name_en'] ?? e['key'] ?? '')
        .where((s) => s.isNotEmpty)
        .toList();

    final prompt = _buildPrompt(catalogNames);

    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$modelName:generateContent?key=${Uri.encodeQueryComponent(apiKey.trim())}',
    );

    final body = jsonEncode({
      'contents': [
        {
          'parts': [
            {'text': prompt},
            {
              'inline_data': {'mime_type': 'image/jpeg', 'data': base64Image},
            },
          ],
        },
      ],
      'generationConfig': {
        'temperature': 0.1,
        'responseMimeType': 'application/json',
      },
    });

    http.Response response;
    try {
      response = await _httpClient
          .post(
            uri,
            headers: const {'Content-Type': 'application/json'},
            body: body,
          )
          .timeout(const Duration(seconds: 25));
    } on TimeoutException {
      throw const FridgeVisionException(
        FridgeVisionErrorCode.timeout,
        'The scan timed out. Check your connection and try again.',
      );
    } catch (e) {
      throw FridgeVisionException(
        FridgeVisionErrorCode.networkError,
        'Could not reach the vision service. Check your internet connection or use manual entry.',
      );
    }

    if (response.statusCode == 401 || response.statusCode == 403) {
      throw const FridgeVisionException(
        FridgeVisionErrorCode.unauthorized,
        'Your Gemini API key was rejected. Please verify it in scanner settings.',
      );
    }
    if (response.statusCode == 429) {
      throw const FridgeVisionException(
        FridgeVisionErrorCode.rateLimited,
        'API rate limit reached. Wait a few seconds and retry, or add ingredients manually.',
      );
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw FridgeVisionException(
        FridgeVisionErrorCode.invalidResponse,
        'Vision API returned HTTP ${response.statusCode}.',
      );
    }

    final rawDetections = parseGeminiResponse(response.body);
    final normalized = IngredientNormalizer.normalizeAndGroup(
      rawDetections: rawDetections,
      catalog: catalog,
      existingInventoryKeys: existingInventoryKeys,
    );

    stopwatch.stop();
    return FridgeScanResult(
      detections: normalized,
      engineName: 'Gemini 2.5 Flash',
      latencyMs: stopwatch.elapsedMilliseconds,
      isDemoMode: false,
    );
  }

  /// Parses Gemini `generateContent` JSON envelope into [RawIngredientDetection]s.
  static List<RawIngredientDetection> parseGeminiResponse(String responseBody) {
    try {
      final decoded = jsonDecode(responseBody) as Map<String, dynamic>;
      final candidates = decoded['candidates'] as List<dynamic>?;
      if (candidates == null || candidates.isEmpty) return const [];

      final content = candidates.first['content'] as Map<String, dynamic>?;
      final parts = content?['parts'] as List<dynamic>?;
      if (parts == null || parts.isEmpty) return const [];

      var text = (parts.first['text'] as String? ?? '').trim();
      if (text.isEmpty) return const [];

      // Strip accidental markdown code fences if present
      if (text.startsWith('```')) {
        text = text
            .replaceFirst(RegExp(r'^```[a-zA-Z]*\s*'), '')
            .replaceFirst(RegExp(r'\s*```$'), '')
            .trim();
      }

      final dynamic parsed = jsonDecode(text);
      final List<dynamic> list = parsed is List
          ? parsed
          : (parsed is Map && parsed['ingredients'] is List
                ? parsed['ingredients'] as List<dynamic>
                : const []);

      final results = <RawIngredientDetection>[];
      for (final entry in list) {
        if (entry is! Map<String, dynamic>) continue;
        final label = (entry['label'] ?? entry['name'] ?? '').toString().trim();
        if (label.isEmpty) continue;

        final confRaw = entry['confidence'];
        final double conf = confRaw is num
            ? confRaw.toDouble().clamp(0.0, 1.0)
            : 0.75;

        NormalizedBoundingBox? box;
        final boxRaw = entry['box_2d'];
        if (boxRaw is List && boxRaw.length == 4) {
          final nums = boxRaw.whereType<num>().toList();
          if (nums.length == 4) {
            box = NormalizedBoundingBox.fromGeminiBox2d(nums);
          }
        }

        results.add(
          RawIngredientDetection(label: label, confidence: conf, box: box),
        );
      }
      return results;
    } catch (_) {
      throw const FridgeVisionException(
        FridgeVisionErrorCode.invalidResponse,
        'Could not parse detections from the vision model response.',
      );
    }
  }

  static Uint8List _compressForUpload(Uint8List bytes) {
    try {
      final decoded = img.decodeImage(bytes);
      if (decoded == null) return bytes;
      const maxEdge = 1024;
      img.Image resized = decoded;
      if (decoded.width > maxEdge || decoded.height > maxEdge) {
        resized = decoded.width >= decoded.height
            ? img.copyResize(decoded, width: maxEdge)
            : img.copyResize(decoded, height: maxEdge);
      }
      return Uint8List.fromList(img.encodeJpg(resized, quality: 82));
    } catch (_) {
      return bytes;
    }
  }

  static String _buildPrompt(List<String> catalogNames) {
    final vocab = catalogNames.join(', ');
    return '''
You are an ingredient detector for the ChefKit mobile app.
Inspect this refrigerator or kitchen photo and detect every visible food ingredient.
Prefer canonical names from this ChefKit catalog when applicable: [$vocab].
Ignore non-food objects (shelves, fridge door, empty bowls, people).
Read visible packaging labels (e.g., Milk, Yogurt, Ketchup, Mustard, Mayonnaise, Soy Sauce, Butter) when legible.
For each visible ingredient instance, return a JSON object with:
- "label": concise ingredient name in English
- "confidence": number between 0.0 and 1.0 reflecting visual certainty (use < 0.65 if partially occluded, blurry, or ambiguous)
- "box_2d": [ymin, xmin, ymax, xmax] integer coordinates normalized to 0..1000.

Return ONLY a JSON array. If no food ingredients are visible, return [].
''';
  }
}

/// Offline / Zero-API-Key sample fridge service with calibrated bounding boxes
/// matching `assets/images/sample_fridge.jpg` (Wikimedia Commons CC BY-SA 4.0).
class DemoFridgeVisionService implements FridgeVisionService {
  @override
  Future<FridgeScanResult> analyzeImage({
    required Uint8List imageBytes,
    required List<Map<String, String>> catalog,
    required Set<String> existingInventoryKeys,
    bool isSampleDemo = true,
  }) async {
    final stopwatch = Stopwatch()..start();
    // Brief realistic processing delay so loading state is clearly observable
    await Future<void>.delayed(const Duration(milliseconds: 550));

    final sampleRaw = <RawIngredientDetection>[
      // Tomatoes in bowl on middle-right shelf
      RawIngredientDetection(
        label: 'Tomato',
        confidence: 0.94,
        box: NormalizedBoundingBox.fromGeminiBox2d(const [518, 685, 580, 865]),
      ),
      // Lemons left of tomato bowl
      RawIngredientDetection(
        label: 'Lemon',
        confidence: 0.89,
        box: NormalizedBoundingBox.fromGeminiBox2d(const [566, 640, 616, 728]),
      ),
      // Carrots inside translucent crisper drawer
      RawIngredientDetection(
        label: 'Carrot',
        confidence: 0.86,
        box: NormalizedBoundingBox.fromGeminiBox2d(const [646, 608, 745, 780]),
      ),
      // Round wheel of cheese on upper-middle shelf
      RawIngredientDetection(
        label: 'Cheddar Cheese',
        confidence: 0.82,
        box: NormalizedBoundingBox.fromGeminiBox2d(const [432, 650, 466, 788]),
      ),
      // Eggs on top door rack (partially occluded -> lower confidence!)
      RawIngredientDetection(
        label: 'Eggs',
        confidence: 0.61,
        box: NormalizedBoundingBox.fromGeminiBox2d(const [212, 208, 275, 420]),
      ),
      // Ambiguous light-colored bottles on upper door rack -> uncertain Milk?
      RawIngredientDetection(
        label: 'Milk',
        confidence: 0.52,
        box: NormalizedBoundingBox.fromGeminiBox2d(const [265, 212, 468, 404]),
      ),
    ];

    final normalized = IngredientNormalizer.normalizeAndGroup(
      rawDetections: sampleRaw,
      catalog: catalog,
      existingInventoryKeys: existingInventoryKeys,
    );

    stopwatch.stop();
    return FridgeScanResult(
      detections: normalized,
      engineName: 'Offline Sample Demo',
      latencyMs: stopwatch.elapsedMilliseconds,
      isDemoMode: true,
      notice:
          'Showing calibrated sample detections. Add a free Gemini API key in settings to scan your own fridge photos live.',
    );
  }
}
