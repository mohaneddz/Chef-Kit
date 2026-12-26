import 'package:cached_network_image/cached_network_image.dart';
import 'package:chefkit/domain/models/recipe.dart';
import 'package:chefkit/views/widgets/recipe/recipe_cover.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _show(WidgetTester tester, String name, {String imageUrl = ''}) =>
    tester.pumpWidget(
      MaterialApp(
        home: RecipeCover(
          recipe: Recipe.fromJson({
            'recipe_name': name,
            'recipe_image_url': imageUrl,
          }),
        ),
      ),
    );

void main() {
  testWidgets('a dish without its own photo shows the bundled one', (
    tester,
  ) async {
    await _show(tester, 'Lamb Couscous');

    final image = tester.widget<Image>(find.byType(Image));
    expect(
      (image.image as AssetImage).assetName,
      'assets/images/dishes/couscous.jpg',
    );
    expect(find.byType(CachedNetworkImage), findsNothing);
  });

  testWidgets('a recipe keeps its own photo', (tester) async {
    const own = 'https://example.com/couscous.jpg';
    await _show(tester, 'Lamb Couscous', imageUrl: own);

    final image = tester.widget<CachedNetworkImage>(
      find.byType(CachedNetworkImage),
    );
    expect(image.imageUrl, own);
  });
}
