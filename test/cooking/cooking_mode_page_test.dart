import 'dart:convert';

import 'package:chefkit/domain/cooking/cook_voice.dart';
import 'package:chefkit/domain/cooking/cooking_companion.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:chefkit/views/screens/recipe/cooking_mode_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _FakeVoice implements CookVoice {
  final spoken = <String>[];
  final bool canListen;
  void Function(String)? onHeard;

  _FakeVoice({this.canListen = true});

  @override
  Future<void> speak(String text, String language) async => spoken.add(text);

  @override
  Future<void> hush() async {}

  @override
  Future<bool> listen(String language, void Function(String) onHeard) async {
    this.onHeard = canListen ? onHeard : null;
    return canListen;
  }

  @override
  Future<void> stopListening() async => onHeard = null;
}

Future<void> _open(
  WidgetTester tester,
  _FakeVoice voice, {
  CookingCompanion? companion,
  Locale locale = const Locale('en'),
}) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: CookingModePage(
        title: 'Soup',
        steps: const ['Chop the onion.', 'Boil the water.'],
        ingredients: const ['1 onion'],
        voice: voice,
        companion: companion,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('reads each step and moves on by voice', (tester) async {
    final voice = _FakeVoice();
    await _open(tester, voice);
    expect(voice.spoken, ['Chop the onion.']);
    expect(voice.onHeard, isNull);

    await tester.tap(find.text('Use my voice'));
    await tester.pumpAndSettle();
    voice.onHeard!('next');
    await tester.pumpAndSettle();

    expect(find.text('Step 2 of 2'), findsOneWidget);
    expect(voice.spoken.last, 'Boil the water.');
    expect(voice.onHeard, isNotNull);

    voice.onHeard!('repeat');
    await tester.pumpAndSettle();
    expect(voice.spoken.where((s) => s == 'Boil the water.'), hasLength(2));

    voice.onHeard!('stop');
    await tester.pumpAndSettle();
    expect(voice.onHeard, isNull);
  });

  testWidgets('the buttons work without the microphone', (tester) async {
    final voice = _FakeVoice(canListen: false);
    await _open(tester, voice);

    await tester.tap(find.text('Use my voice'));
    await tester.pump();
    expect(find.textContaining('microphone is not available'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Boil the water.'), findsOneWidget);
    expect(find.text('Finish'), findsOneWidget);
  });

  testWidgets('asks about the step on screen and keeps the place', (
    tester,
  ) async {
    final voice = _FakeVoice();
    final sent = <Map<String, dynamic>>[];
    await _open(
      tester,
      voice,
      companion: _companion((request) async {
        sent.add(jsonDecode(request.body) as Map<String, dynamic>);
        return http.Response('{"answer": "About ten minutes."}', 200);
      }),
    );
    await tester.tap(find.text('Next'));
    await tester.tap(find.text('Use my voice'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Ask ChefKit'));
    await tester.pumpAndSettle();
    expect(voice.onHeard, isNull, reason: 'commands are off while asking');

    await tester.enterText(find.byType(TextField), 'How long?');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();

    expect(find.text('About ten minutes.'), findsOneWidget);
    expect(sent.single['step'], 1);
    expect(sent.single['recipe']['ingredients'], ['1 onion']);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Step 2 of 2'), findsOneWidget);
    expect(voice.onHeard, isNotNull);
  });

  testWidgets('a spoken question is answered aloud', (tester) async {
    final voice = _FakeVoice();
    await _open(
      tester,
      voice,
      companion: _companion(
        (_) async => http.Response('{"answer": "About ten minutes."}', 200),
      ),
    );
    await tester.tap(find.text('Use my voice'));
    await tester.tap(find.byTooltip('Ask ChefKit'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Ask by voice'));
    await tester.pump();
    voice.onHeard!('how long');
    await tester.tap(find.byTooltip('Send'));
    await tester.pumpAndSettle();

    expect(find.text('how long'), findsOneWidget);
    expect(voice.spoken.last, 'About ten minutes.');
    expect(voice.onHeard, isNull);

    await tester.tap(find.byTooltip('Ask by voice'));
    await tester.pump();
    await tester.pageBack();
    await tester.pumpAndSettle();
    voice.onHeard!('next');
    await tester.pumpAndSettle();
    expect(
      find.text('Step 2 of 2'),
      findsOneWidget,
      reason: 'cooking mode has the microphone back',
    );
  });

  testWidgets('a typed question stays quiet, and no microphone is explained', (
    tester,
  ) async {
    final voice = _FakeVoice(canListen: false);
    await _open(
      tester,
      voice,
      companion: _companion(
        (_) async => http.Response('{"answer": "Yes."}', 200),
      ),
    );
    await tester.tap(find.byTooltip('Ask ChefKit'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Ask by voice'));
    await tester.pump();
    expect(find.textContaining('type your question'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Salt?');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();
    expect(voice.spoken, ['Chop the onion.']);
  });

  testWidgets('says why there is no answer, in Arabic and right to left', (
    tester,
  ) async {
    var calls = 0;
    await _open(
      tester,
      _FakeVoice(),
      locale: const Locale('ar'),
      companion: _companion((_) async {
        if (++calls == 1) throw http.ClientException('offline');
        return http.Response('{"problem": "off"}', 503);
      }),
    );
    final l10n = lookupAppLocalizations(const Locale('ar'));

    await tester.tap(find.byTooltip(l10n.askChefKit));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'كم من الوقت؟');
    await tester.tap(find.byTooltip(l10n.askSend));
    await tester.pumpAndSettle();

    expect(find.text(l10n.askOffline), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(TextField))),
      TextDirection.rtl,
    );

    await tester.tap(find.text(l10n.askRetry));
    await tester.pumpAndSettle();
    expect(find.text(l10n.askUnavailable), findsOneWidget);
    expect(find.text(l10n.askRetry), findsNothing);
  });
}

CookingCompanion _companion(MockClientHandler handler) =>
    CookingCompanion(client: MockClient(handler), baseUrl: 'http://server');
