import 'package:chefkit/common/pantry_store.dart';
import 'package:chefkit/domain/repositories/ingredients/ingredient_repo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'inventory_event.dart';
import 'inventory_state.dart';

class InventoryBloc extends Bloc<InventoryEvent, InventoryState> {
  final PantryStore store;

  InventoryBloc({this.store = const PantryStore()})
    : super(
        InventoryState(
          available: [], // list of the user's current available ingredients
          browse: [],
          searchTerm: '',
        ),
      ) {
    on<AddIngredientEvent>((event, emit) async {
      final ing = event.ingredient;
      final alreadyExists = state.available.any((i) => i["key"] == ing["key"]);
      if (alreadyExists) return;
      emit(
        state.copyWith(
          available: [...state.available, ing],
          browse: state.browse.where((i) => i["key"] != ing["key"]).toList(),
        ),
      );
      await _remember();
    });

    on<RemoveIngredientEvent>((event, emit) async {
      final ing = event.ingredient;

      emit(
        state.copyWith(
          available: state.available
              .where((i) => i["key"] != ing["key"])
              .toList(),
          browse: [...state.browse, ing],
        ),
      );
      await _remember();
    });

    on<LoadInventoryEvent>((event, emit) async {
      final repo = IngredientsRepo.getInstance();
      final results = await repo.getAllIngredients();
      final lang = event.langCode; // "en", "fr", "ar"

      final ingredients = [
        for (final e in results)
          {
            // The English name is the key the backend expects.
            "key": e["name_en"].toString(),
            "name_en": e["name_en"].toString(),
            "name_fr": e["name_fr"].toString(),
            "name_ar": e["name_ar"].toString(),
            "type_en": e["type_en"].toString(),
            "type_fr": e["type_fr"].toString(),
            "type_ar": e["type_ar"].toString(),
            "imageUrl": e["image_path"].toString(),
          },
      ];

      final ownedKeys = {
        ...state.available.map((e) => e["key"]),
        ...await store.read(),
      };

      emit(
        state.copyWith(
          browse: [
            for (final item in ingredients)
              if (!ownedKeys.contains(item["key"])) item,
          ],
          available: [
            for (final item in ingredients)
              if (ownedKeys.contains(item["key"])) item,
          ],
          currentLang: lang,
        ),
      );
    });

    on<SearchInventoryEvent>((event, emit) {
      emit(state.copyWith(searchTerm: event.searchTerm));
    });
  }

  Future<void> _remember() =>
      store.write(state.available.map((e) => e["key"]!));
}
