import 'dart:async';

import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/meal_card.dart';
import '../widgets/state_views.dart';

/// Search tab: type a meal name, see matching meals.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  static const _api = MealApi();
  static const _suggestions = ['Chicken', 'Pasta', 'Cake', 'Soup', 'Beef', 'Rice'];

  final _controller = TextEditingController();
  Timer? _debounce;

  List<Meal>? _results; // null = the user has not searched yet
  bool _loading = false;
  Object? _error;
  String _lastQuery = '';

  // Every search gets a number. If a slow old search finishes AFTER a newer
  // one, its number no longer matches and we ignore it.
  int _requestId = 0;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search(String raw) async {
    final query = raw.trim();
    _debounce?.cancel();

    if (query.isEmpty) {
      _requestId++; // cancels any search still running
      setState(() {
        _results = null;
        _error = null;
        _loading = false;
        _lastQuery = '';
      });
      return;
    }

    final requestId = ++_requestId;
    setState(() {
      _loading = true;
      _error = null;
      _lastQuery = query;
    });

    try {
      final meals = await _api.searchMeals(query);
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _results = meals;
        _loading = false;
      });
    } catch (e) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  /// Search automatically half a second after the user stops typing.
  void _onChanged(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () => _search(text));
    setState(() {}); // refresh the clear (X) button
  }

  void _clear() {
    _controller.clear();
    _search('');
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _controller,
            textInputAction: TextInputAction.search,
            onChanged: _onChanged,
            onSubmitted: _search,
            decoration: InputDecoration(
              hintText: 'Search meals, e.g. "pasta"',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _controller.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear',
                      icon: const Icon(Icons.close),
                      onPressed: _clear,
                    ),
              filled: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        Expanded(child: _buildBody()),
      ],
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const LoadingView(message: 'Searching...');
    }

    if (_error != null) {
      return ErrorView(
        message: friendlyError(_error!),
        onRetry: () => _search(_lastQuery),
      );
    }

    // Nothing typed yet: show some ideas.
    if (_results == null) {
      return EmptyView(
        icon: Icons.restaurant_menu,
        title: 'Find your next meal',
        subtitle: 'Type a name above, or try one of these:',
        action: Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            for (final word in _suggestions)
              ActionChip(
                label: Text(word),
                onPressed: () {
                  _controller.text = word;
                  _search(word);
                },
              ),
          ],
        ),
      );
    }

    // Searched, but the API returned "meals": null.
    if (_results!.isEmpty) {
      return EmptyView(
        icon: Icons.search_off,
        title: 'No meals found for "$_lastQuery"',
        subtitle: 'Check the spelling or try a different word.',
      );
    }

    final results = _results!;
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 16),
      itemCount: results.length,
      itemBuilder: (context, i) =>
          MealCard(meal: results[i], heroPrefix: 'search'),
    );
  }
}
