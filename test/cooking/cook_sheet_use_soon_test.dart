import 'package:chefkit/blocs/shopping/use_soon_cubit.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:chefkit/views/widgets/recipe_generation_modal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('use soon is saved under the English name', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final cubit = UseSoonCubit();
    addTearDown(cubit.close);
    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: MaterialApp(
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: RecipeGenerationModal(
              availableIngredients: const ['Lait'],
              englishNames: const {'Lait': 'Milk'},
              onProceed: (_, _) {},
              onChooseIngredients: () {},
            ),
          ),
        ),
      ),
    );

    final chip = find.byKey(const ValueKey('useSoon Lait'));
    await tester.ensureVisible(chip);
    await tester.tap(chip);
    await tester.pumpAndSettle();

    expect(cubit.state, {'Milk'});
  });
}
