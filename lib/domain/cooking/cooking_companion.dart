import 'dart:async';
import 'dart:convert';

import 'package:chefkit/common/config.dart';
import 'package:http/http.dart' as http;

enum CompanionProblem { offline, unavailable, busy, failed }

class CompanionFailure implements Exception {
  final CompanionProblem problem;

  const CompanionFailure(this.problem);
}

/// The recipe a question is about, and the step the cook is on, from zero.
class CompanionDish {
  final String title;
  final List<String> ingredients;
  final List<String> steps;
  final int step;

  const CompanionDish({
    required this.title,
    required this.ingredients,
    required this.steps,
    this.step = 0,
  });
}

/// Asks the ChefKit server, which holds the key of the AI service.
class CookingCompanion {
  final http.Client _client;
  final String? _baseUrl;
  final Duration timeout;

  CookingCompanion({
    http.Client? client,
    String? baseUrl,
    this.timeout = const Duration(seconds: 30),
  }) : _client = client ?? http.Client(),
       _baseUrl = baseUrl;

  /// Throws [CompanionFailure] when there is no answer.
  Future<String> ask({
    required CompanionDish dish,
    required String question,
    required String language,
  }) async {
    final http.Response response;
    try {
      response = await _client
          .post(
            Uri.parse('${_baseUrl ?? AppConfig.baseUrl}/api/companion'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'question': question,
              'lang': language,
              'recipe': {
                'title': dish.title,
                'ingredients': dish.ingredients,
                'steps': dish.steps,
              },
              'step': dish.step,
            }),
          )
          .timeout(timeout);
    } on TimeoutException {
      throw const CompanionFailure(CompanionProblem.offline);
    } on http.ClientException {
      throw const CompanionFailure(CompanionProblem.offline);
    }
    switch (response.statusCode) {
      case 200:
        final answer = _answerIn(response);
        if (answer != null) return answer;
        throw const CompanionFailure(CompanionProblem.failed);
      // A server without this route cannot answer either.
      case 404 || 503:
        throw const CompanionFailure(CompanionProblem.unavailable);
      case 429:
        throw const CompanionFailure(CompanionProblem.busy);
      default:
        throw const CompanionFailure(CompanionProblem.failed);
    }
  }

  String? _answerIn(http.Response response) {
    try {
      final body = jsonDecode(utf8.decode(response.bodyBytes));
      if (body case {'answer': final String answer}) {
        return answer.trim().isEmpty ? null : answer.trim();
      }
      return null;
    } on FormatException {
      return null;
    }
  }
}
