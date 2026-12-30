import 'dart:async';

import 'package:chefkit/blocs/comfort/comfort_cubit.dart';
import 'package:chefkit/common/constants.dart';
import 'package:chefkit/domain/cooking/step_timer.dart';
import 'package:chefkit/views/widgets/recipe/step_timer_bar.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:chefkit/common/screen_awake.dart';
import 'package:chefkit/domain/cooking/cook_voice.dart';
import 'package:chefkit/domain/cooking/cooking_companion.dart';
import 'package:chefkit/domain/cooking/cooking_words.dart';
import 'package:chefkit/domain/cooking/hand_waves.dart';
import 'package:chefkit/domain/cooking/voice_command.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:chefkit/views/screens/recipe/companion_page.dart';
import 'package:flutter/material.dart';

/// One step at a time in large text, read aloud, moved by voice or by two big
/// buttons.
class CookingModePage extends StatefulWidget {
  final String title;
  final List<String> steps;
  final List<String> ingredients;
  final CookVoice? voice;
  final HandWaves? waves;
  final CookingCompanion? companion;

  /// The language the steps are written in, when it is not the app's: not
  /// every recipe is translated.
  final String? stepsLanguage;

  const CookingModePage({
    super.key,
    required this.title,
    required this.steps,
    this.ingredients = const [],
    this.voice,
    this.waves,
    this.companion,
    this.stepsLanguage,
  });

  @override
  State<CookingModePage> createState() => _CookingModePageState();
}

class _CookingModePageState extends State<CookingModePage>
    with WidgetsBindingObserver {
  late final CookVoice _voice = widget.voice ?? DeviceCookVoice();
  late final HandWaves _waves = widget.waves ?? CameraHandWaves();
  bool _isWatching = false;
  late String _language;
  int _step = 0;
  bool _isListening = false;
  bool? _isReadingAloud;
  bool _isSpeaking = false;
  bool _isAsking = false;

  /// Counts readings, so that only the latest one reopens the microphone.
  int _reading = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(ScreenAwake.set(true));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _language = Localizations.localeOf(context).languageCode;
    if (_isReadingAloud != null) return;
    if (context.read<ComfortCubit?>()?.state.usesWaves ?? false) {
      unawaited(_watchForWaves());
    }
    // A screen reader already reads each step; two voices would overlap.
    _isReadingAloud = !MediaQuery.accessibleNavigationOf(context);
    unawaited(_read());
  }

  Future<void> _watchForWaves() async {
    final isWatching = await _waves.start(() {
      if (mounted && !_isAsking) _goTo(_step + 1);
    });
    if (!mounted) return;
    setState(() => _isWatching = isWatching);
    if (!isWatching) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.waveUnavailable)),
      );
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _isWatching && !_isAsking) {
      unawaited(_watchForWaves());
    }
    if (state != AppLifecycleState.paused) return;
    unawaited(_waves.stop());
    unawaited(_voice.hush());
    unawaited(_voice.stopListening());
    setState(() => _isListening = false);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_voice.hush());
    unawaited(_voice.stopListening());
    unawaited(ScreenAwake.set(false));
    unawaited(_waves.stop());
    super.dispose();
  }

  /// Reads the step with the microphone closed, so it does not hear itself.
  Future<void> _read() async {
    final reading = ++_reading;
    // First, so late words from the last step are dropped at once.
    final closed = _voice.stopListening();
    await _voice.hush();
    await closed;
    if (!mounted || reading != _reading) return;
    if (_isReadingAloud!) {
      setState(() => _isSpeaking = true);
      await _voice.speak(
        widget.steps[_step],
        widget.stepsLanguage ?? _language,
      );
    }
    if (!mounted || reading != _reading) return;
    setState(() => _isSpeaking = false);
    if (_isListening) await _openMicrophone();
  }

  Future<void> _openMicrophone() async {
    final canListen = await _voice.listen(_language, _onHeard);
    if (!mounted || canListen) return;
    setState(() => _isListening = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context)!.microphoneUnavailable),
      ),
    );
  }

  void _onHeard(String heard) {
    if (!mounted) return;
    switch (voiceCommandIn(heard, _language)) {
      case VoiceCommand.next:
        _goTo(_step + 1);
      case VoiceCommand.back:
        _goTo(_step - 1);
      case VoiceCommand.repeat:
        unawaited(_read());
      case VoiceCommand.finish:
        if (_step == widget.steps.length - 1) Navigator.pop(context);
      case VoiceCommand.stop:
        _toggleListening();
      case null:
        break;
    }
  }

  void _goTo(int step) {
    if (step < 0 || step >= widget.steps.length) return;
    setState(() => _step = step);
    unawaited(_read());
  }

  void _toggleListening() {
    setState(() => _isListening = !_isListening);
    unawaited(_isListening ? _openMicrophone() : _voice.stopListening());
  }

  void _toggleReading() {
    setState(() => _isReadingAloud = !_isReadingAloud!);
    unawaited(_read());
  }

  /// The step stays put and silent while a question is asked.
  Future<void> _askAssistant() async {
    _isAsking = true;
    _reading++;
    setState(() => _isSpeaking = false);
    unawaited(_voice.stopListening());
    unawaited(_voice.hush());
    unawaited(_waves.stop());
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => CompanionPage(
          companion: widget.companion,
          voice: _voice,
          dish: CompanionDish(
            title: widget.title,
            ingredients: widget.ingredients,
            steps: widget.steps,
            step: _step,
          ),
        ),
      ),
    );
    if (!mounted) return;
    _isAsking = false;
    if (_isWatching) unawaited(_watchForWaves());
    if (_isListening) unawaited(_openMicrophone());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isLast = _step == widget.steps.length - 1;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: l10n.askChefKit,
            onPressed: _askAssistant,
            icon: const Icon(Icons.chat_bubble_outline),
          ),
          IconButton(
            tooltip: _isReadingAloud! ? l10n.muteSteps : l10n.readStepsAloud,
            onPressed: _toggleReading,
            icon: Icon(
              _isReadingAloud! ? Icons.volume_up : Icons.volume_off_outlined,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              LinearProgressIndicator(
                value: (_step + 1) / widget.steps.length,
                color: context.brandText,
                backgroundColor: context.brandTint,
                minHeight: 6,
                borderRadius: BorderRadius.circular(3),
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Semantics(
                      liveRegion: true,
                      child: Column(
                        spacing: 16,
                        children: [
                          Text(
                            l10n.stepOf(_step + 1, widget.steps.length),
                            style: TextStyle(
                              fontSize: 16,
                              color: context.mutedText,
                            ),
                          ),
                          Text(
                            widget.steps[_step],
                            textAlign: TextAlign.center,
                            textDirection: widget.stepsLanguage == 'en'
                                ? TextDirection.ltr
                                : null,
                            style: const TextStyle(
                              fontSize: 26,
                              height: 1.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (!(context
                                  .watch<ComfortCubit?>()
                                  ?.state
                                  .isExpert ??
                              false))
                            for (final meaning in wordsExplainedIn(
                              widget.steps[_step],
                              widget.stepsLanguage ?? _language,
                            ))
                              Text(
                                meaning,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 16,
                                  color: context.mutedText,
                                ),
                              ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              OutlinedButton.icon(
                onPressed: _toggleListening,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                  backgroundColor: _isListening ? context.brandTint : null,
                ),
                icon: Icon(_isListening ? Icons.mic : Icons.mic_off_outlined),
                label: Text(
                  !_isListening
                      ? l10n.useVoice
                      : _isSpeaking
                      ? l10n.listeningSoon
                      : l10n.listeningHint,
                  textAlign: TextAlign.center,
                ),
              ),
              if (_isWatching)
                Text(
                  l10n.waveOn,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.mutedText),
                ),
              StepTimerBar(
                suggested: timerIn(widget.steps[_step]),
                flashes:
                    context.watch<ComfortCubit?>()?.state.flashesWithTimer ??
                    false,
                onDone: () =>
                    unawaited(_voice.speak(l10n.timerDone, _language)),
              ),
              Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _step > 0 ? () => _goTo(_step - 1) : null,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(72),
                      ),
                      child: Text(l10n.previousStep),
                    ),
                  ),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: isLast
                          ? () => Navigator.pop(context)
                          : () => _goTo(_step + 1),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(72),
                      ),
                      child: Text(isLast ? l10n.finishCooking : l10n.nextStep),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
