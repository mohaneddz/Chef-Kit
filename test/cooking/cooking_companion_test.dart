import 'dart:convert';

import 'package:bloc_test/bloc_test.dart';
import 'package:chefkit/blocs/companion/companion_cubit.dart';
import 'package:chefkit/domain/cooking/cooking_companion.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _dish = CompanionDish(
  title: 'Soup',
  ingredients: ['1 onion'],
  steps: ['Chop.', 'Boil.'],
  step: 1,
);

CookingCompanion _companion(MockClientHandler handler, {Duration? timeout}) =>
    CookingCompanion(
      client: MockClient(handler),
      baseUrl: 'http://server',
      timeout: timeout ?? const Duration(seconds: 1),
    );

http.Response _json(Object body, int status) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  status,
  headers: {'content-type': 'application/json'},
);

Future<String> _ask(CookingCompanion companion) =>
    companion.ask(dish: _dish, question: 'How long?', language: 'ar');

Matcher _fails(CompanionProblem problem) => throwsA(
  isA<CompanionFailure>().having((f) => f.problem, 'problem', problem),
);

void main() {
  test('sends the recipe and step to the server, with no key', () async {
    late http.Request sent;
    final answer = await _ask(
      _companion((request) async {
        sent = request;
        return _json({'answer': ' عشر دقائق. '}, 200);
      }),
    );

    expect(answer, 'عشر دقائق.');
    expect(sent.url.toString(), 'http://server/api/companion');
    expect(sent.headers.keys, isNot(contains('authorization')));
    expect(jsonDecode(sent.body), {
      'question': 'How long?',
      'lang': 'ar',
      'recipe': {
        'title': 'Soup',
        'ingredients': ['1 onion'],
        'steps': ['Chop.', 'Boil.'],
      },
      'step': 1,
    });
  });

  for (final (status, problem) in [
    (503, CompanionProblem.unavailable),
    (404, CompanionProblem.unavailable),
    (429, CompanionProblem.busy),
    (400, CompanionProblem.failed),
    (502, CompanionProblem.failed),
  ]) {
    test('status $status means ${problem.name}', () async {
      final companion = _companion((_) async => _json({}, status));
      await expectLater(_ask(companion), _fails(problem));
    });
  }

  test('an unreadable or empty answer is a failure', () async {
    for (final body in ['<html>', '{"answer": "  "}']) {
      final companion = _companion((_) async => http.Response(body, 200));
      await expectLater(_ask(companion), _fails(CompanionProblem.failed));
    }
  });

  test('no network and a silent server both read as offline', () async {
    final unreachable = _companion(
      (_) async => throw http.ClientException('no route'),
    );
    await expectLater(_ask(unreachable), _fails(CompanionProblem.offline));

    final silent = _companion(
      (_) => Future.delayed(
        const Duration(milliseconds: 200),
        () => _json({'answer': 'late'}, 200),
      ),
      timeout: const Duration(milliseconds: 10),
    );
    await expectLater(_ask(silent), _fails(CompanionProblem.offline));
  });

  var calls = 0;
  blocTest<CompanionCubit, CompanionState>(
    'keeps the question after a failure and sends it again on retry',
    setUp: () => calls = 0,
    build: () => CompanionCubit(
      companion: _companion(
        (_) async => ++calls == 1
            ? _json({'problem': 'busy'}, 429)
            : _json({'answer': 'Ten minutes.'}, 200),
      ),
      dish: _dish,
    ),
    act: (cubit) async {
      await cubit.ask('  How long? ', 'en');
      await cubit.retry();
    },
    expect: () => const [
      CompanionState(
        lines: [(text: 'How long?', isMine: true)],
        isAsking: true,
      ),
      CompanionState(
        lines: [(text: 'How long?', isMine: true)],
        problem: CompanionProblem.busy,
      ),
      CompanionState(
        lines: [(text: 'How long?', isMine: true)],
        isAsking: true,
      ),
      CompanionState(
        lines: [
          (text: 'How long?', isMine: true),
          (text: 'Ten minutes.', isMine: false),
        ],
      ),
    ],
  );

  blocTest<CompanionCubit, CompanionState>(
    'ignores an empty question',
    build: () => CompanionCubit(
      companion: _companion((_) async => _json({}, 500)),
      dish: _dish,
    ),
    act: (cubit) => cubit.ask('   ', 'en'),
    expect: () => const <CompanionState>[],
  );
}
