import 'package:chefkit/blocs/shopping/use_soon_cubit.dart';
import 'package:chefkit/common/constants.dart';
import 'package:chefkit/common/recipe_text.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:chefkit/views/widgets/state_message.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The "What can I cook?" sheet: how much time, and which ingredients.
class RecipeGenerationModal extends StatefulWidget {
  /// Localized names shown to the user.
  final List<String> availableIngredients;
  final void Function(int? maxMinutes, List<String> selected) onProceed;
  final VoidCallback onChooseIngredients;

  /// Display name to English name, which "use soon" is saved under.
  final Map<String, String> englishNames;

  const RecipeGenerationModal({
    super.key,
    required this.availableIngredients,
    required this.onProceed,
    required this.onChooseIngredients,
    this.englishNames = const {},
  });

  @override
  State<RecipeGenerationModal> createState() => _RecipeGenerationModalState();
}

class _RecipeGenerationModalState extends State<RecipeGenerationModal> {
  /// The slider's stops. The last one means no time limit, and one hour sits
  /// in the middle.
  static const _stops = [15, 30, 45, 60, 90, 120, null];

  int _stop = 3;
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
                  art: StateArt.emptyKitchen,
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

  int? get _maxMinutes => _stops[_stop];

  String _timeLabel(AppLocalizations l10n, int? minutes) =>
      minutes == null ? l10n.anyTime : formatDuration(l10n, minutes);

  Widget _timeSlider(BuildContext context, AppLocalizations l10n) => Column(
    children: [
      SliderTheme(
        data: SliderTheme.of(context).copyWith(trackHeight: 8),
        child: Slider(
          value: _stop.toDouble(),
          max: _stops.length - 1,
          divisions: _stops.length - 1,
          activeColor: context.brandText,
          inactiveColor: context.brandTint,
          semanticFormatterCallback: (value) =>
              _timeLabel(l10n, _stops[value.round()]),
          onChanged: (value) => setState(() => _stop = value.round()),
        ),
      ),
      // The slider already reads its value out.
      ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final minutes in [_stops.first, _stops[3], _stops.last])
                Text(
                  _timeLabel(l10n, minutes),
                  style: TextStyle(fontSize: 12, color: context.mutedText),
                ),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _choices(BuildContext context, AppLocalizations l10n, int total) {
    const heading = TextStyle(fontSize: 16, fontWeight: FontWeight.w600);
    final allSelected = _selected.length == total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: Text(l10n.timeAvailable, style: heading)),
            Text(
              _timeLabel(l10n, _maxMinutes),
              style: heading.copyWith(color: context.brandText),
            ),
          ],
        ),
        _timeSlider(context, l10n),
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
        _useSoon(context, l10n),
      ],
    );
  }

  /// Which of the chosen ingredients should be cooked before they spoil.
  Widget _useSoon(BuildContext context, AppLocalizations l10n) {
    final chosen = context.watch<UseSoonCubit?>()?.state;
    final names = [
      for (final name in widget.availableIngredients)
        if (_selected.contains(name) && widget.englishNames[name] != null) name,
    ];
    if (chosen == null || names.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Text(
          l10n.useSoonTitle,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          children: [
            for (final name in names)
              FilterChip(
                key: ValueKey('useSoon $name'),
                avatar: chosen.contains(widget.englishNames[name])
                    ? null
                    : const Icon(Icons.schedule, size: 18),
                label: Text(name),
                selected: chosen.contains(widget.englishNames[name]),
                selectedColor: context.brandTint,
                checkmarkColor: context.brandText,
                materialTapTargetSize: MaterialTapTargetSize.padded,
                onSelected: (_) => context.read<UseSoonCubit>().toggle(
                  widget.englishNames[name]!,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
