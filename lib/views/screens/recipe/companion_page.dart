import 'package:chefkit/common/constants.dart';
import 'package:chefkit/domain/cooking/cooking_companion.dart';
import 'package:chefkit/domain/fridge_scanner/fridge_scanner_config.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class CompanionPage extends StatefulWidget {
  final String dish;
  final List<String> ingredients;
  final List<String> steps;
  final CookingCompanion? companion;

  const CompanionPage({
    super.key,
    required this.dish,
    required this.ingredients,
    required this.steps,
    this.companion,
  });

  @override
  State<CompanionPage> createState() => _CompanionPageState();
}

class _CompanionPageState extends State<CompanionPage> {
  late final _companion = widget.companion ?? CookingCompanion();
  final _question = TextEditingController();
  final _talk = <({String text, bool isMine})>[];
  bool _isAsking = false;

  @override
  void dispose() {
    _question.dispose();
    super.dispose();
  }

  Future<void> _ask() async {
    final question = _question.text.trim();
    if (question.isEmpty || _isAsking) return;
    final l10n = AppLocalizations.of(context)!;
    final language = Localizations.localeOf(context).languageCode;
    setState(() {
      _isAsking = true;
      _talk.add((text: question, isMine: true));
      _question.clear();
    });
    final key = await FridgeScannerConfig.loadGeminiApiKey();
    final answer = key == null
        ? l10n.askNeedsKey
        : await _companion.ask(
                apiKey: key,
                dish: widget.dish,
                ingredients: widget.ingredients,
                steps: widget.steps,
                question: question,
                language: language,
              ) ??
              l10n.askFailed;
    if (!mounted) return;
    setState(() {
      _isAsking = false;
      _talk.add((text: answer, isMine: false));
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.askChefKit), centerTitle: true),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    l10n.askPrivacy,
                    style: TextStyle(fontSize: 13, color: context.mutedText),
                  ),
                  for (final line in _talk)
                    Align(
                      alignment: line.isMine
                          ? AlignmentDirectional.centerEnd
                          : AlignmentDirectional.centerStart,
                      child: Semantics(
                        liveRegion: !line.isMine,
                        child: Container(
                          margin: const EdgeInsets.only(top: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: line.isMine
                                ? context.brandTint
                                : context.cardSurface,
                            border: Border.all(
                              color: Theme.of(context).dividerColor,
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(line.text),
                        ),
                      ),
                    ),
                  if (_isAsking)
                    const Padding(
                      padding: EdgeInsets.only(top: 16),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 8, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _question,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _ask(),
                      decoration: InputDecoration(labelText: l10n.askHint),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.askSend,
                    color: context.brandText,
                    onPressed: _isAsking ? null : _ask,
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
