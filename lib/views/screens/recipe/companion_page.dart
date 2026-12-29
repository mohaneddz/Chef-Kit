import 'dart:async';

import 'package:chefkit/blocs/companion/companion_cubit.dart';
import 'package:chefkit/common/constants.dart';
import 'package:chefkit/domain/cooking/cook_voice.dart';
import 'package:chefkit/domain/cooking/cooking_companion.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CompanionPage extends StatefulWidget {
  final CompanionDish dish;
  final CookingCompanion? companion;
  final CookVoice? voice;

  const CompanionPage({
    super.key,
    required this.dish,
    this.companion,
    this.voice,
  });

  @override
  State<CompanionPage> createState() => _CompanionPageState();
}

class _CompanionPageState extends State<CompanionPage>
    with WidgetsBindingObserver {
  late final _cubit = CompanionCubit(
    companion: widget.companion ?? CookingCompanion(),
    dish: widget.dish,
  );
  late final CookVoice _voice = widget.voice ?? DeviceCookVoice();
  final _question = TextEditingController();
  final _scroll = ScrollController();
  bool _isListening = false;
  bool _isReading = false;
  bool _isLeaving = false;

  /// A spoken question gets a spoken answer.
  bool _wasSpoken = false;
  bool _readsAnswer = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.paused) return;
    _silence();
    setState(() {});
  }

  /// Closes the microphone and stops reading, if either is on. The voice may
  /// be shared with cooking mode, which takes it back as this page closes.
  void _silence() {
    if (_isListening) unawaited(_voice.stopListening());
    if (_isReading) unawaited(_voice.hush());
    _isListening = false;
    _isReading = false;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _silence();
    unawaited(_cubit.close());
    _question.dispose();
    _scroll.dispose();
    super.dispose();
  }

  String get _language => Localizations.localeOf(context).languageCode;

  void _ask() {
    final question = _question.text.trim();
    if (question.isEmpty || _cubit.state.isAsking) return;
    _question.clear();
    setState(_silence);
    _readsAnswer = _wasSpoken;
    _wasSpoken = false;
    unawaited(_read(_cubit.ask(question, _language)));
  }

  Future<void> _read(Future<String?> pending) async {
    final answer = await pending;
    if (answer == null || !mounted || _isLeaving || !_readsAnswer) return;
    // A screen reader already announces the answer.
    if (_isListening || MediaQuery.accessibleNavigationOf(context)) return;
    final language = _language;
    setState(() => _isReading = true);
    await _voice.speak(answer, language);
    if (mounted) setState(() => _isReading = false);
  }

  Future<void> _toggleVoice() async {
    if (_isListening || _isReading) {
      setState(_silence);
      return;
    }
    setState(() => _isListening = true);
    final canListen = await _voice.listen(_language, (heard) {
      if (!mounted || !_isListening || heard.isEmpty) return;
      _question.text = heard;
      _wasSpoken = true;
    });
    if (!mounted || canListen) return;
    setState(() => _isListening = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.askMicUnavailable)),
    );
  }

  void _showLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      final end = _scroll.position.maxScrollExtent;
      if (MediaQuery.disableAnimationsOf(context)) {
        _scroll.jumpTo(end);
      } else {
        unawaited(
          _scroll.animateTo(
            end,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) return;
        _isLeaving = true;
        _silence();
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.askChefKit), centerTitle: true),
        body: SafeArea(
          child: BlocConsumer<CompanionCubit, CompanionState>(
            bloc: _cubit,
            listener: (_, _) => _showLatest(),
            builder: (context, state) => Column(
              children: [
                Expanded(
                  child: ListView(
                    controller: _scroll,
                    padding: const EdgeInsets.all(16),
                    children: [
                      Text(
                        l10n.askPrivacy,
                        style: TextStyle(
                          fontSize: 13,
                          color: context.mutedText,
                        ),
                      ),
                      for (final line in state.lines) _Bubble(line),
                      if (state.isAsking)
                        Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: Center(
                            child: CircularProgressIndicator(
                              semanticsLabel: l10n.askThinking,
                            ),
                          ),
                        ),
                      if (state.problem case final problem?)
                        _ProblemNotice(
                          problem,
                          onRetry: () => unawaited(_read(_cubit.retry())),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 8, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _question,
                          maxLength: 300,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _ask(),
                          onChanged: (_) => _wasSpoken = false,
                          decoration: InputDecoration(
                            labelText: l10n.askHint,
                            counterText: '',
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: _isReading
                            ? l10n.askStopReading
                            : _isListening
                            ? l10n.askStopListening
                            : l10n.askSpeak,
                        color: context.brandText,
                        isSelected: _isListening,
                        style: IconButton.styleFrom(
                          backgroundColor: _isListening
                              ? context.brandTint
                              : null,
                        ),
                        onPressed: _toggleVoice,
                        icon: Icon(
                          _isReading
                              ? Icons.stop_circle_outlined
                              : _isListening
                              ? Icons.mic
                              : Icons.mic_none,
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.askSend,
                        color: context.brandText,
                        onPressed: state.isAsking ? null : _ask,
                        icon: const Icon(Icons.send),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final CompanionLine line;

  const _Bubble(this.line);

  @override
  Widget build(BuildContext context) => Align(
    alignment: line.isMine
        ? AlignmentDirectional.centerEnd
        : AlignmentDirectional.centerStart,
    child: Semantics(
      liveRegion: !line.isMine,
      child: Container(
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: line.isMine ? context.brandTint : context.cardSurface,
          border: Border.all(color: Theme.of(context).dividerColor),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(line.text),
      ),
    ),
  );
}

class _ProblemNotice extends StatelessWidget {
  final CompanionProblem problem;
  final VoidCallback onRetry;

  const _ProblemNotice(this.problem, {required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (icon, message) = switch (problem) {
      CompanionProblem.offline => (Icons.wifi_off, l10n.askOffline),
      CompanionProblem.unavailable => (Icons.cloud_off, l10n.askUnavailable),
      CompanionProblem.busy => (Icons.hourglass_empty, l10n.askBusy),
      CompanionProblem.failed => (Icons.error_outline, l10n.askFailed),
    };
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Column(
          spacing: 8,
          children: [
            Icon(icon, color: context.mutedText),
            Text(message, textAlign: TextAlign.center),
            if (problem != CompanionProblem.unavailable)
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: Text(l10n.askRetry),
              ),
          ],
        ),
      ),
    );
  }
}
