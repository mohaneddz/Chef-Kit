import 'package:chefkit/domain/cooking/cook_voice.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:chefkit/views/screens/recipe/cooking_mode_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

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

Future<void> _open(WidgetTester tester, _FakeVoice voice) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: CookingModePage(
        title: 'Soup',
        steps: const ['Chop the onion.', 'Boil the water.'],
        voice: voice,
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
}
