import 'package:chefkit/blocs/comfort/comfort_cubit.dart';
import 'package:chefkit/common/constants.dart';
import 'package:chefkit/domain/food_avoidance.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ComfortPage extends StatelessWidget {
  const ComfortPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.watch<ComfortCubit>();
    final comfort = cubit.state;
    Widget toggle(
      String title,
      String detail,
      bool value,
      Comfort Function(bool) change,
    ) => SwitchListTile(
      title: Text(title),
      subtitle: Text(detail, style: TextStyle(color: context.mutedText)),
      value: value,
      activeTrackColor: AppColors.brandDeep,
      activeThumbColor: Colors.white,
      onChanged: (value) => cubit.change(change(value)),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.makeItYours), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 12),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Semantics(
              header: true,
              child: Text(
                l10n.textSizeTitle,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          RadioGroup<TextSize>(
            groupValue: comfort.textSize,
            onChanged: (size) => cubit.change(comfort.copyWith(textSize: size)),
            child: Column(
              children: [
                for (final (size, label) in [
                  (TextSize.normal, l10n.textNormal),
                  (TextSize.large, l10n.textLarge),
                  (TextSize.veryLarge, l10n.textVeryLarge),
                ])
                  RadioListTile(
                    value: size,
                    title: Text(label),
                    activeColor: context.brandText,
                  ),
              ],
            ),
          ),
          const Divider(),
          toggle(
            l10n.highContrast,
            l10n.highContrastDetail,
            comfort.hasHighContrast,
            (value) => comfort.copyWith(hasHighContrast: value),
          ),
          toggle(
            l10n.lessMovement,
            l10n.lessMovementDetail,
            comfort.hasLessMovement,
            (value) => comfort.copyWith(hasLessMovement: value),
          ),
          toggle(
            l10n.timerFlash,
            l10n.timerFlashDetail,
            comfort.flashesWithTimer,
            (value) => comfort.copyWith(flashesWithTimer: value),
          ),
          toggle(
            l10n.simpleLayout,
            l10n.simpleLayoutDetail,
            comfort.hasSimpleLayout,
            (value) => comfort.copyWith(hasSimpleLayout: value),
          ),
          toggle(
            l10n.expertCook,
            l10n.expertCookDetail,
            comfort.isExpert,
            (value) => comfort.copyWith(isExpert: value),
          ),
          toggle(
            l10n.waveControl,
            l10n.waveControlDetail,
            comfort.usesWaves,
            (value) => comfort.copyWith(usesWaves: value),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    l10n.avoidTitle,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  l10n.avoidDetail,
                  style: TextStyle(color: context.mutedText),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final (food, label) in [
                      (AvoidedFood.meat, l10n.avoidMeat),
                      (AvoidedFood.poultry, l10n.avoidPoultry),
                      (AvoidedFood.fish, l10n.avoidFish),
                      (AvoidedFood.eggs, l10n.avoidEggs),
                      (AvoidedFood.dairy, l10n.avoidDairy),
                      (AvoidedFood.nuts, l10n.avoidNuts),
                      (AvoidedFood.gluten, l10n.avoidGluten),
                    ])
                      FilterChip(
                        label: Text(label),
                        selected: comfort.avoided.contains(food),
                        selectedColor: context.brandTint,
                        materialTapTargetSize: MaterialTapTargetSize.padded,
                        onSelected: (isOn) => cubit.change(
                          comfort.copyWith(
                            avoided: isOn
                                ? {...comfort.avoided, food}
                                : comfort.avoided.difference({food}),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
