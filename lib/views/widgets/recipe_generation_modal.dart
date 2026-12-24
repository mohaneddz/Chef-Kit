import 'package:chefkit/common/constants.dart';
import 'package:chefkit/common/recipe_text.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:chefkit/views/widgets/state_message.dart';
import 'package:flutter/material.dart';

/// The "What can I cook?" sheet: how much time, and which ingredients.
class RecipeGenerationModal extends StatefulWidget {
  /// Localized names shown to the user.
  final List<String> availableIngredients;
  final void Function(int? maxMinutes, List<String> selected) onProceed;
  final VoidCallback onChooseIngredients;

  const RecipeGenerationModal({
    super.key,
    required this.availableIngredients,
    required this.onProceed,
    required this.onChooseIngredients,
  });

  @override
  State<RecipeGenerationModal> createState() => _RecipeGenerationModalState();
}

class _RecipeGenerationModalState extends State<RecipeGenerationModal> {
  static const _timeChoices = [15, 30, 45, 60, 90, null];

  int? _maxMinutes = 60;
  late final Set<String> _selected = {...widget.availableIngredients};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final total = widget.availableIngredients.length;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: total == 0
              ? StateMessage(
                  icon: Icons.kitchen_outlined,
                  title: l10n.pantryEmptyTitle,
                  message: l10n.pantryEmptyMessage,
                  actionLabel: l10n.chooseIngredients,
                  onAction: () {
                    Navigator.pop(context);
                    widget.onChooseIngredients();
                  },
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.cookTitle,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Flexible(
                      child: SingleChildScrollView(
                        child: _choices(context, l10n, total),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (_selected.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          l10n.selectIngredientHint,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: context.brandText),
                        ),
                      ),
                    ElevatedButton.icon(
                      onPressed: _selected.isEmpty
                          ? null
                          : () {
                              Navigator.pop(context);
                              widget.onProceed(_maxMinutes, [
                                for (final name in widget.availableIngredients)
                                  if (_selected.contains(name)) name,
                              ]);
                            },
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                      ),
                      icon: const Icon(Icons.local_fire_department),
                      label: Text(l10n.findRecipes),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _choices(BuildContext context, AppLocalizations l10n, int total) {
    const heading = TextStyle(fontSize: 16, fontWeight: FontWeight.w600);
    final allSelected = _selected.length == total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Text(l10n.timeAvailable, style: heading),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          children: [
            for (final minutes in _timeChoices)
              ChoiceChip(
                label: Text(
                  minutes == null
                      ? l10n.anyTime
                      : formatDuration(l10n, minutes),
                ),
                selected: _maxMinutes == minutes,
                selectedColor: context.brandTint,
                materialTapTargetSize: MaterialTapTargetSize.padded,
                onSelected: (_) => setState(() => _maxMinutes = minutes),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.ingredientsToUse(_selected.length, total),
                style: heading,
              ),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: context.brandText),
              onPressed: () => setState(
                () => allSelected
                    ? _selected.clear()
                    : _selected.addAll(widget.availableIngredients),
              ),
              child: Text(allSelected ? l10n.clearAll : l10n.selectAll),
            ),
          ],
        ),
        Wrap(
          spacing: 8,
          children: [
            for (final name in widget.availableIngredients)
              FilterChip(
                label: Text(name),
                selected: _selected.contains(name),
                selectedColor: context.brandTint,
                checkmarkColor: context.brandText,
                materialTapTargetSize: MaterialTapTargetSize.padded,
                onSelected: (selected) => setState(
                  () => selected ? _selected.add(name) : _selected.remove(name),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
