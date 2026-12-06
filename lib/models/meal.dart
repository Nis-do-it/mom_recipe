/// One ingredient with its measure, e.g. "soy sauce" + "3/4 cup".
class Ingredient {
  final String name;
  final String measure;

  const Ingredient({required this.name, required this.measure});

  /// TheMealDB serves a small picture for every ingredient name.
  String get imageUrl =>
      'https://www.themealdb.com/images/ingredients/${Uri.encodeComponent(name)}-Small.png';
}

/// One meal / recipe.
///
/// filter.php returns only id, name and thumb ("partial" meal).
/// lookup.php and search.php return everything ("full" meal).
class Meal {
  final String id;
  final String name;
  final String thumb;
  final String category;
  final String area;
  final String instructions;
  final String youtube;
  final List<Ingredient> ingredients;

  const Meal({
    required this.id,
    required this.name,
    required this.thumb,
    this.category = '',
    this.area = '',
    this.instructions = '',
    this.youtube = '',
    this.ingredients = const [],
  });

  /// True when we already have the full recipe (no extra lookup needed).
  bool get hasDetails => instructions.isNotEmpty;

  factory Meal.fromJson(Map<String, dynamic> json) {
    // Reads a field and turns null into '' so the UI never sees null.
    String text(String key) => (json[key] ?? '').toString().trim();

    // The API gives 20 separate ingredient/measure fields.
    // Loop through them and keep only the non-empty ones.
    final ingredients = <Ingredient>[];
    for (int i = 1; i <= 20; i++) {
      final name = text('strIngredient$i');
      final measure = text('strMeasure$i');
      if (name.isNotEmpty) {
        ingredients.add(Ingredient(name: name, measure: measure));
      }
    }

    return Meal(
      id: text('idMeal'),
      name: text('strMeal'),
      thumb: text('strMealThumb'),
      category: text('strCategory'),
      area: text('strArea'),
      instructions: text('strInstructions'),
      youtube: text('strYoutube'),
      ingredients: ingredients,
    );
  }

  /// Used to save a favorite. Uses the same keys as the API,
  /// so Meal.fromJson can read it back.
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'idMeal': id,
      'strMeal': name,
      'strMealThumb': thumb,
      'strCategory': category,
      'strArea': area,
      'strInstructions': instructions,
      'strYoutube': youtube,
    };
    for (int i = 0; i < ingredients.length; i++) {
      map['strIngredient${i + 1}'] = ingredients[i].name;
      map['strMeasure${i + 1}'] = ingredients[i].measure;
    }
    return map;
  }
}
