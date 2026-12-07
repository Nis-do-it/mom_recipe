import 'package:flutter/material.dart';

import '../models/category.dart';
import '../services/meal_api.dart';
import '../widgets/loadable_view.dart';
import '../widgets/net_image.dart';
import 'meal_list_screen.dart';

/// Home tab: horizontal list of countries + grid of categories.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const _api = MealApi();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LoadableView<List<Category>>(
      loader: _api.fetchCategories,
      builder: (context, categories) {
        return CustomScrollView(
          // Needed so pull-to-refresh works even if the content is short.
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Text(
                  'What are you craving?',
                  style: theme.textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SliverToBoxAdapter(child: _AreaChips()),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text('Categories', style: theme.textTheme.titleMedium),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              sliver: SliverGrid.builder(
                // As many columns as fit, each at most 200 px wide.
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 200,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.95,
                ),
                itemCount: categories.length,
                itemBuilder: (context, i) =>
                    _CategoryCard(category: categories[i]),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// One tile of the category grid.
class _CategoryCard extends StatelessWidget {
  final Category category;
  const _CategoryCard({required this.category});

  void _showDescription(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(category.name,
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 12),
              Flexible(
                child: SingleChildScrollView(child: Text(category.description)),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => MealListScreen(
                title: category.name,
                loader: () => const MealApi().fetchMealsByCategory(category.name),
              ),
            ),
          );
        },
        onLongPress: () => _showDescription(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Container(
                color: scheme.secondaryContainer.withValues(alpha: 0.5),
                padding: const EdgeInsets.all(8),
                child: NetImage(url: category.thumb, fit: BoxFit.contain),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Text(
                category.name,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bonus feature: filter meals by country. Loads its own data and simply
/// hides itself if the request fails (categories already show the errors).
class _AreaChips extends StatefulWidget {
  const _AreaChips();

  @override
  State<_AreaChips> createState() => _AreaChipsState();
}

class _AreaChipsState extends State<_AreaChips> {
  static const _flags = {
    'American': '🇺🇸', 'British': '🇬🇧', 'Canadian': '🇨🇦', 'Chinese': '🇨🇳',
    'Croatian': '🇭🇷', 'Dutch': '🇳🇱', 'Egyptian': '🇪🇬', 'Filipino': '🇵🇭',
    'French': '🇫🇷', 'Greek': '🇬🇷', 'Indian': '🇮🇳', 'Irish': '🇮🇪',
    'Italian': '🇮🇹', 'Jamaican': '🇯🇲', 'Japanese': '🇯🇵', 'Kenyan': '🇰🇪',
    'Malaysian': '🇲🇾', 'Mexican': '🇲🇽', 'Moroccan': '🇲🇦', 'Polish': '🇵🇱',
    'Portuguese': '🇵🇹', 'Russian': '🇷🇺', 'Spanish': '🇪🇸', 'Thai': '🇹🇭',
    'Tunisian': '🇹🇳', 'Turkish': '🇹🇷', 'Ukrainian': '🇺🇦', 'Vietnamese': '🇻🇳',
  };

  late final Future<List<String>> _future = const MealApi().fetchAreas();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<String>>(
      future: _future,
      builder: (context, snapshot) {
        final areas = snapshot.data;
        if (areas == null || areas.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text('Explore by country',
                  style: Theme.of(context).textTheme.titleMedium),
            ),
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: areas.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final area = areas[i];
                  return ActionChip(
                    label: Text('${_flags[area] ?? '🍽️'} $area'),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MealListScreen(
                            title: '$area cuisine',
                            loader: () => const MealApi().fetchMealsByArea(area),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
