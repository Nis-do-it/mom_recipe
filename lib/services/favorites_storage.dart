import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/meal.dart';

/// Keeps the favorite meals in memory AND on the device.
///
/// It extends ChangeNotifier, so any widget wrapped in a ListenableBuilder
/// rebuilds automatically when favorites change (heart icons, the
/// Favorites tab, the badge on the tab icon ...).
class FavoritesStorage extends ChangeNotifier {
  FavoritesStorage._();
  static final FavoritesStorage instance = FavoritesStorage._();

  static const String _key = 'favorite_meals';

  final List<Meal> _meals = [];

  List<Meal> get meals => List.unmodifiable(_meals);

  bool isFavorite(String id) => _meals.any((meal) => meal.id == id);

  /// Called once in main() before the app starts.
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_key) ?? [];

    _meals.clear();
    for (final item in saved) {
      try {
        _meals.add(Meal.fromJson(jsonDecode(item) as Map<String, dynamic>));
      } catch (_) {
        // Skip a broken entry instead of crashing the app.
      }
    }
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = _meals.map((meal) => jsonEncode(meal.toJson())).toList();
    await prefs.setStringList(_key, encoded);
  }

  Future<void> add(Meal meal) async {
    if (isFavorite(meal.id)) return;
    _meals.insert(0, meal); // newest first
    notifyListeners();
    await _save();
  }

  Future<void> remove(String id) async {
    _meals.removeWhere((meal) => meal.id == id);
    notifyListeners();
    await _save();
  }

  Future<void> toggle(Meal meal) async {
    if (isFavorite(meal.id)) {
      await remove(meal.id);
    } else {
      await add(meal);
    }
  }
}
