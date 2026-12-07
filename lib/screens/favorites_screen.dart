import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/favorites_storage.dart';
import '../widgets/meal_card.dart';
import '../widgets/state_views.dart';

/// Favorites tab. Rebuilds by itself whenever FavoritesStorage changes.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  /// Removes a favorite and offers UNDO.
  void _remove(BuildContext context, Meal meal) {
    final messenger = ScaffoldMessenger.of(context);
    FavoritesStorage.instance.remove(meal.id);
    messenger
      ..clearSnackBars()
      ..showSnackBar(SnackBar(
        content: Text('${meal.name} removed'),
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () => FavoritesStorage.instance.add(meal),
        ),
      ));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: FavoritesStorage.instance,
      builder: (context, _) {
        final meals = FavoritesStorage.instance.meals;

        if (meals.isEmpty) {
          return const EmptyView(
            icon: Icons.favorite_border,
            title: 'No favorites yet',
            subtitle: 'Tap the heart on a recipe to save it here.',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.only(top: 8, bottom: 16),
          itemCount: meals.length,
          itemBuilder: (context, i) {
            final meal = meals[i];
            // Swipe left to delete.
            return Dismissible(
              key: ValueKey(meal.id),
              direction: DismissDirection.endToStart,
              onDismissed: (_) => _remove(context, meal),
              background: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                padding: const EdgeInsets.only(right: 24),
                alignment: Alignment.centerRight,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.delete_outline),
              ),
              child: MealCard(
                meal: meal,
                heroPrefix: 'fav',
                trailing: IconButton(
                  tooltip: 'Remove',
                  icon: const Icon(Icons.favorite, color: Colors.red),
                  onPressed: () => _remove(context, meal),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
