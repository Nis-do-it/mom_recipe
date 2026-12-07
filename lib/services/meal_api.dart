import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal.dart';

/// An error with a message that is safe to show to the user.
class ApiException implements Exception {
  final String message;
  const ApiException(this.message);

  @override
  String toString() => message;
}

/// ALL network calls live here (never inside widgets).
class MealApi {
  const MealApi();

  static const String _baseUrl = 'https://www.themealdb.com/api/json/v1/1';
  static const Duration _timeout = Duration(seconds: 15);

  /// Sends a GET request and returns the decoded JSON object.
  /// Every problem is converted to an ApiException with a readable message.
  Future<Map<String, dynamic>> _get(String path) async {
    try {
      final response =
          await http.get(Uri.parse('$_baseUrl/$path')).timeout(_timeout);

      if (response.statusCode != 200) {
        throw ApiException(
            'The server replied with error ${response.statusCode}. Please try again.');
      }
      return jsonDecode(response.body) as Map<String, dynamic>;
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(
          'The request took too long. Check your connection and try again.');
    } on FormatException {
      throw const ApiException('The server sent data the app could not read.');
    } catch (_) {
      // No internet, DNS failure, etc.
      throw const ApiException(
          'Could not connect. Please check your internet connection.');
    }
  }

  /// "meals" is null (not an empty list!) when nothing is found.
  List<Meal> _parseMeals(Map<String, dynamic> data) {
    final list = data['meals'];
    if (list is! List) return [];
    return list
        .map((json) => Meal.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<List<Category>> fetchCategories() async {
    final data = await _get('categories.php');
    final list = data['categories'];
    if (list is! List) return [];
    return list
        .map((json) => Category.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Returns names like "Italian", "Japanese" ... (for the area filter).
  Future<List<String>> fetchAreas() async {
    final data = await _get('list.php?a=list');
    final list = data['meals'];
    if (list is! List) return [];
    final areas = list
        .map((json) => (json as Map<String, dynamic>)['strArea'].toString())
        .where((area) => area.isNotEmpty && area != 'Unknown')
        .toList();
    areas.sort();
    return areas;
  }

  /// Partial meals (id, name, thumb only).
  Future<List<Meal>> fetchMealsByCategory(String category) async {
    final data =
        await _get('filter.php?c=${Uri.encodeQueryComponent(category)}');
    return _parseMeals(data);
  }

  /// Partial meals (id, name, thumb only).
  Future<List<Meal>> fetchMealsByArea(String area) async {
    final data = await _get('filter.php?a=${Uri.encodeQueryComponent(area)}');
    return _parseMeals(data);
  }

  /// Full meal with ingredients and instructions.
  Future<Meal> lookupMeal(String id) async {
    final data = await _get('lookup.php?i=$id');
    final meals = _parseMeals(data);
    if (meals.isEmpty) throw const ApiException('This recipe was not found.');
    return meals.first;
  }

  /// Full meals whose name contains [query]. Empty list when nothing found.
  Future<List<Meal>> searchMeals(String query) async {
    final data = await _get('search.php?s=${Uri.encodeQueryComponent(query)}');
    return _parseMeals(data);
  }

  Future<Meal> randomMeal() async {
    final data = await _get('random.php');
    final meals = _parseMeals(data);
    if (meals.isEmpty) throw const ApiException('No random recipe received.');
    return meals.first;
  }
}
