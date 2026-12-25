import 'package:chefkit/domain/cooking/swaps.dart';
import 'package:chefkit/views/widgets/inventory/voice_add_button.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const items = [
    {'key': 'Eggs', 'name_en': 'Eggs', 'name_ar': 'بيض'},
    {'key': 'Milk', 'name_en': 'Milk', 'name_ar': 'حليب'},
    {'key': 'Rice', 'name_en': 'Rice', 'name_ar': 'أرز'},
  ];

  List<String?> keys(String heard, String language) => [
    for (final item in ingredientsNamedIn(heard, items, language)) item['key'],
  ];

  test('picks every ingredient out of a spoken sentence', () {
    expect(keys('I have an egg and some milk', 'en'), ['Eggs', 'Milk']);
    expect(keys('عندي البيض وحليب', 'ar'), ['Eggs', 'Milk']);
    expect(keys('nothing today', 'en'), isEmpty);
  });

  test('offers a stand-in for the right ingredient', () {
    expect(swapFor('2 tbsp tomato paste', 'en'), 'tomatoes, cooked down');
    expect(swapFor('1 cup milk', 'fr'), 'de l’eau avec une cuillère de yaourt');
    expect(swapFor('3 carrots', 'en'), isNull);
  });
}
