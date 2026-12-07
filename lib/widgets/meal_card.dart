import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../screens/meal_detail_screen.dart';
import 'net_image.dart';

/// One row in a list of meals: thumbnail, name, and category/area if known.
class MealCard extends StatelessWidget {
  final Meal meal;

  /// Makes the hero animation tag unique per screen
  /// (the same meal can be visible in two tabs at once).
  final String heroPrefix;

  final Widget? trailing;

  const MealCard({
    super.key,
    required this.meal,
    required this.heroPrefix,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final heroTag = '$heroPrefix-${meal.id}';
    final subtitle =
        [meal.category, meal.area].where((s) => s.isNotEmpty).join(' • ');

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => MealDetailScreen(meal: meal, heroTag: heroTag),
            ),
          );
        },
        child: Row(
          children: [
            Hero(
              tag: heroTag,
              child: NetImage(url: meal.thumb, width: 96, height: 96),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meal.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(subtitle, style: theme.textTheme.bodySmall),
                    ],
                  ],
                ),
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}
