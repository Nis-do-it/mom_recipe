import 'package:flutter_test/flutter_test.dart';
import 'package:mom_receipe/models/meal.dart';

void main() {
  group('Meal.fromJson', () {
    test('keeps only non-empty ingredients and trims measures', () {
      mom_receipe = Meal.fromJson({
        'idMeal': '52772',
        'strMeal': 'Teriyaki Chicken Casserole',
        'strIngredient1': 'soy sauce',
        'strMeasure1': '3/4 cup',
        'strIngredient2': 'water',
        'strMeasure2': ' 1/2 cup ',
        'strIngredient3': '',
        'strMeasure3': '',
        'strIngredient4': null,
        'strMeasure4': null,
      });

      expect(meal.ingredients.length, 2);
      expect(meal.ingredients[1].measure, '1/2 cup');
    });

    test('works with partial data from filter.php (no null crash)', () {
      final meal = Meal.fromJson({
        'idMeal': '1',
        'strMeal': 'Soup',
        'strMealThumb': 'https://example.com/a.jpg',
      });

      expect(meal.hasDetails, false);
      expect(meal.category, '');
      expect(meal.ingredients, isEmpty);
    });

    test('toJson -> fromJson keeps the data (favorites storage)', () {
      final original = Meal.fromJson({
        'idMeal': '7',
        'strMeal': 'Pie',
        'strInstructions': 'Bake it.',
        'strIngredient1': 'flour',
        'strMeasure1': '2 cups',
      });

      final copy = Meal.fromJson(original.toJson());

      expect(copy.id, '7');
      expect(copy.instructions, 'Bake it.');
      expect(copy.ingredients.first.name, 'flour');
    });
  });
}
