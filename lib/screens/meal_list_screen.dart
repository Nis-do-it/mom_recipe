import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../widgets/loadable_view.dart';
import '../widgets/meal_card.dart';
import '../widgets/state_views.dart';

/// Shows a list of meals. It does not care WHERE the meals come from:
/// the caller passes a [loader] function (by category or by country).
class MealListScreen extends StatelessWidget {
  final String title;
  final Future<List<Meal>> Function() loader;

  const MealListScreen({super.key, required this.title, required this.loader});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: LoadableView<List<Meal>>(
        loader: loader,
        builder: (context, meals) {
          if (meals.isEmpty) {
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(height: 120),
                EmptyView(
                  icon: Icons.no_meals,
                  title: 'No recipes here yet',
                ),
              ],
            );
          }

          return ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 16),
            itemCount: meals.length + 1, // +1 for the header line
            itemBuilder: (context, i) {
              if (i == 0) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                  child: Text(
                    '${meals.length} recipes',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                );
              }
              return MealCard(meal: meals[i - 1], heroPrefix: 'list');
            },
          );
        },
      ),
    );
  }
}
