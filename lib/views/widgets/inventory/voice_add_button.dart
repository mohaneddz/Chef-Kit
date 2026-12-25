import 'dart:async';

import 'package:chefkit/common/constants.dart';
import 'package:chefkit/domain/cooking/cook_voice.dart';
import 'package:chefkit/domain/recipe_matcher.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// The pantry entries named in [heard], in the language of [names].
List<Map<String, String>> ingredientsNamedIn(
  String heard,
  Iterable<Map<String, String>> items,
  String language,
) {
  // "والبيض" is "and the eggs": drop the joined "and" and "the".
  final spoken = language == 'ar'
      ? heard.replaceAll(RegExp(r'(^|\s)(و)?(ال)?'), ' ')
      : heard;
  return [
    for (final item in items)
      if (lineUsesIngredient(
        spoken,
        item['name_$language'] ?? item['name_en']!,
      ))
        item,
  ];
}

/// Say what you have, and it goes into the kitchen.
class VoiceAddButton extends StatefulWidget {
  final List<Map<String, String>> missing;
  final String language;
  final ValueChanged<Map<String, String>> onAdd;
  final CookVoice? voice;

  const VoiceAddButton({
    super.key,
    required this.missing,
    required this.language,
    required this.onAdd,
    this.voice,
  });

  @override
  State<VoiceAddButton> createState() => _VoiceAddButtonState();
}

class _VoiceAddButtonState extends State<VoiceAddButton> {
  late final CookVoice _voice = widget.voice ?? DeviceCookVoice();
  final _added = <String>{};
  bool _isListening = false;

  Future<void> _toggle() async {
    setState(() => _isListening = !_isListening);
    if (!_isListening) {
      await _voice.stopListening();
      return;
    }
    _added.clear();
    final l10n = AppLocalizations.of(context)!;
    _say(l10n.sayIngredients);
    final canListen = await _voice.listen(widget.language, _onHeard);
    if (!mounted || canListen) return;
    setState(() => _isListening = false);
    _say(l10n.microphoneUnavailable);
  }

  void _onHeard(String heard) {
    if (!mounted) return;
    for (final item in ingredientsNamedIn(
      heard,
      widget.missing,
      widget.language,
    )) {
      if (!_added.add(item['key']!)) continue;
      widget.onAdd(item);
      _say(
        AppLocalizations.of(
          context,
        )!.ingredientAdded(item['name_${widget.language}'] ?? item['name_en']!),
      );
    }
  }

  void _say(String message) => ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(SnackBar(content: Text(message)));

  @override
  void dispose() {
    if (_isListening) unawaited(_voice.stopListening());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return IconButton.outlined(
      tooltip: _isListening ? l10n.stopListening : l10n.addByVoice,
      isSelected: _isListening,
      color: context.brandText,
      onPressed: _toggle,
      icon: const Icon(Icons.mic_none),
      selectedIcon: const Icon(Icons.stop_circle),
    );
  }
}
