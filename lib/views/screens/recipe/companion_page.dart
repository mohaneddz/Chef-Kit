import 'dart:async';

import 'package:chefkit/blocs/companion/companion_cubit.dart';
import 'package:chefkit/common/constants.dart';
import 'package:chefkit/domain/cooking/cooking_companion.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CompanionPage extends StatefulWidget {
  final CompanionDish dish;
  final CookingCompanion? companion;

  const CompanionPage({super.key, required this.dish, this.companion});

  @override
  State<CompanionPage> createState() => _CompanionPageState();
}

class _CompanionPageState extends State<CompanionPage> {
  late final _cubit = CompanionCubit(
    companion: widget.companion ?? CookingCompanion(),
    dish: widget.dish,
  );
  final _question = TextEditingController();
  final _scroll = ScrollController();

  @override
  void dispose() {
    unawaited(_cubit.close());
    _question.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _ask() {
    final question = _question.text.trim();
    if (question.isEmpty || _cubit.state.isAsking) return;
    _question.clear();
    unawaited(
      _cubit.ask(question, Localizations.localeOf(context).languageCode),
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
    return Scaffold(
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
                      style: TextStyle(fontSize: 13, color: context.mutedText),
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
                        onRetry: () => unawaited(_cubit.retry()),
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
                        maxLength: 500,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _ask(),
                        decoration: InputDecoration(
                          labelText: l10n.askHint,
                          counterText: '',
                        ),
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
