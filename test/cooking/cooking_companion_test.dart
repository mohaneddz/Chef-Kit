import 'dart:convert';

import 'package:chefkit/domain/cooking/cooking_companion.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  Future<String?> ask(MockClient client) =>
      CookingCompanion(client: client).ask(
        apiKey: 'test',
        dish: 'Soup',
        ingredients: ['1 onion'],
        steps: ['Boil.'],
        question: 'How long?',
        language: 'en',
      );

  test('sends the key in a header and returns the answer', () async {
    late http.Request sent;
    final answer = await ask(
      MockClient((request) async {
        sent = request;
        return http.Response(
          jsonEncode({
            'candidates': [
              {
                'content': {
                  'parts': [
                    {'text': 'Ten minutes.'},
                  ],
                },
              },
            ],
          }),
          200,
        );
      }),
    );

    expect(answer, 'Ten minutes.');
    expect(sent.headers['x-goog-api-key'], 'test');
    expect(sent.url.query, isEmpty);
  });

  test('gives no answer when every model refuses', () async {
    expect(await ask(MockClient((_) async => http.Response('', 429))), isNull);
  });
}
