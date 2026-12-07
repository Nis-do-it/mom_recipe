import 'package:flutter/material.dart';

import '../constants.dart';
import '../services/favorites_storage.dart';
import '../services/meal_api.dart';
import '../services/settings_storage.dart';
import '../widgets/state_views.dart';
import 'about_screen.dart';
import 'favorites_screen.dart';
import 'home_screen.dart';
import 'meal_detail_screen.dart';
import 'search_screen.dart';

/// The main shell: app bar + bottom navigation bar with 3 tabs.
class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  static const _api = MealApi();
  static const _titles = [appName, 'Search recipes', 'My favorites'];

  // IndexedStack keeps every tab alive, so the search text and scroll
  // position are not lost when you switch tabs.
  final _pages = const [HomeScreen(), SearchScreen(), FavoritesScreen()];

  int _index = 0;
  bool _loadingRandom = false;

  /// Bonus feature: open a random recipe.
  Future<void> _surpriseMe() async {
    setState(() => _loadingRandom = true);
    try {
      final meal = await _api.randomMeal();
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              MealDetailScreen(meal: meal, heroTag: 'random-${meal.id}'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(friendlyError(e))));
    } finally {
      if (mounted) setState(() => _loadingRandom = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index]),
        actions: [
          IconButton(
            tooltip: 'Surprise me',
            onPressed: _loadingRandom ? null : _surpriseMe,
            icon: _loadingRandom
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: scheme.onPrimary,
                    ),
                  )
                : const Icon(Icons.casino_outlined),
          ),
          IconButton(
            tooltip: isDark ? 'Light mode' : 'Dark mode',
            onPressed: () => SettingsStorage.instance.setDarkMode(!isDark),
            icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
          ),
          IconButton(
            tooltip: 'About',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AboutScreen()),
              );
            },
            icon: const Icon(Icons.info_outline),
          ),
        ],
      ),
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.search),
            selectedIcon: Icon(Icons.search),
            label: 'Search',
          ),
          NavigationDestination(
            icon: _FavoritesIcon(selected: false),
            selectedIcon: _FavoritesIcon(selected: true),
            label: 'Favorites',
          ),
        ],
      ),
    );
  }
}

/// Heart icon with a small badge showing how many favorites are saved.
class _FavoritesIcon extends StatelessWidget {
  final bool selected;
  const _FavoritesIcon({required this.selected});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: FavoritesStorage.instance,
      builder: (context, _) {
        final count = FavoritesStorage.instance.meals.length;
        return Badge(
          isLabelVisible: count > 0,
          label: Text('$count'),
          child: Icon(selected ? Icons.favorite : Icons.favorite_border),
        );
      },
    );
  }
}
