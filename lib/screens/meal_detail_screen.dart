import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/meal.dart';
import '../services/favorites_storage.dart';
import '../services/meal_api.dart';
import '../widgets/net_image.dart';
import '../widgets/state_views.dart';

/// Full recipe: image, category, country, ingredients, instructions.
class MealDetailScreen extends StatefulWidget {
  final Meal meal; // may be partial (only id, name, thumb)
  final String heroTag;

  const MealDetailScreen({super.key, required this.meal, required this.heroTag});

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  static const _api = MealApi();
  late Future<Meal> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  /// Search results are already complete. Category lists are not,
  /// so for those we call lookup.php.
  Future<Meal> _load() async {
    if (widget.meal.hasDetails) return widget.meal;
    return _api.lookupMeal(widget.meal.id);
  }

  Future<void> _toggleFavorite(Meal meal) async {
    final messenger = ScaffoldMessenger.of(context);
    final wasFavorite = FavoritesStorage.instance.isFavorite(meal.id);
    await FavoritesStorage.instance.toggle(meal);
    messenger
      ..clearSnackBars()
      ..showSnackBar(SnackBar(
        content: Text(wasFavorite ? 'Removed from favorites' : 'Saved to favorites'),
        duration: const Duration(seconds: 2),
      ));
  }

  Future<void> _openVideo(String url) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final ok = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
      if (!ok) {
        messenger.showSnackBar(
            const SnackBar(content: Text('Could not open the video.')));
      }
    } catch (_) {
      messenger.showSnackBar(
          const SnackBar(content: Text('Could not open the video.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<Meal>(
        future: _future,
        initialData: widget.meal.hasDetails ? widget.meal : null,
        builder: (context, snapshot) {
          final meal = snapshot.data;

          return CustomScrollView(
            slivers: [
              _buildAppBar(context, meal),
              if (snapshot.hasError)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: ErrorView(
                    message: friendlyError(snapshot.error!),
                    onRetry: () => setState(() => _future = _load()),
                  ),
                )
              else if (meal == null)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: LoadingView(),
                )
              else
                ..._buildContent(context, meal),
            ],
          );
        },
      ),
    );
  }

  /// Big collapsing image on top, with the heart button.
  Widget _buildAppBar(BuildContext context, Meal? meal) {
    final scheme = Theme.of(context).colorScheme;
    final shown = meal ?? widget.meal;

    return SliverAppBar(
      pinned: true,
      expandedHeight: 300,
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
      title: Text(shown.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      actions: [
        if (meal != null)
          ListenableBuilder(
            listenable: FavoritesStorage.instance,
            builder: (context, _) {
              final isFav = FavoritesStorage.instance.isFavorite(meal.id);
              return IconButton.filled(
                tooltip: isFav ? 'Remove from favorites' : 'Add to favorites',
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.red,
                ),
                onPressed: () => _toggleFavorite(meal),
                icon: Icon(isFav ? Icons.favorite : Icons.favorite_border),
              );
            },
          ),
        const SizedBox(width: 8),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            Hero(
              tag: widget.heroTag,
              child: NetImage(url: shown.thumb, fit: BoxFit.cover),
            ),
            // Dark gradient at the top so the buttons stay readable.
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.black54, Colors.transparent],
                  stops: [0, 0.4],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildContent(BuildContext context, Meal meal) {
    final theme = Theme.of(context);

    // Instructions come as one long text with line breaks.
    final steps = meal.instructions
        .split(RegExp(r'\r?\n'))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        sliver: SliverList(
          delegate: SliverChildListDelegate([
            Text(
              meal.name,
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (meal.category.isNotEmpty)
                  Chip(
                    avatar: const Icon(Icons.category_outlined, size: 18),
                    label: Text(meal.category),
                  ),
                if (meal.area.isNotEmpty)
                  Chip(
                    avatar: const Icon(Icons.public, size: 18),
                    label: Text(meal.area),
                  ),
                Chip(
                  avatar: const Icon(Icons.shopping_basket_outlined, size: 18),
                  label: Text('${meal.ingredients.length} ingredients'),
                ),
              ],
            ),
                    const SizedBox(height: 16),
            FilledButton.tonalIcon(
              onPressed: () => _openVideo(
                meal.youtube.isNotEmpty
                    ? meal.youtube
                    : 'https://www.youtube.com/results?search_query=${Uri.encodeQueryComponent('${meal.name} recipe')}',
              ),
              icon: const Icon(Icons.play_circle_outline),
              label: Text(
                meal.youtube.isNotEmpty
                    ? 'Watch video tutorial'
                    : 'Find video on YouTube',
              ),
            ),
            const SizedBox(height: 24),
            Text('Ingredients', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Card(
              margin: EdgeInsets.zero,
              child: Column(
                children: [
                  for (final ingredient in meal.ingredients)
                    _IngredientRow(ingredient: ingredient),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text('Instructions', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            for (final step in steps)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  step,
                  style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
                ),
              ),
          ]),
        ),
      ),
    ];
  }
}

class _IngredientRow extends StatelessWidget {
  final Ingredient ingredient;
  const _IngredientRow({required this.ingredient});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: NetImage(
              url: ingredient.imageUrl,
              width: 44,
              height: 44,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(ingredient.name, style: theme.textTheme.titleSmall)),
          const SizedBox(width: 8),
          Text(
            ingredient.measure,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
