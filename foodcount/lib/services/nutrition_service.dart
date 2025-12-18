import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

class NutritionService {
  List<dynamic> _db = [];

  Future<void> loadDb() async {
    final jsonStr = await rootBundle.loadString('assets/nutrition_db.json');
    _db = json.decode(jsonStr) as List<dynamic>;
  }

  /// Simple find by name (case-insensitive)
  Map<String, dynamic>? findByName(String name) {
    final lower = name.toLowerCase();
    for (final e in _db) {
      if ((e['name'] as String).toLowerCase() == lower)
        return e as Map<String, dynamic>;
    }
    return null;
  }

  /// Fallback: find by category
  Map<String, dynamic>? findByCategory(String category) {
    final lower = category.toLowerCase();
    for (final e in _db) {
      if ((e['category'] as String).toLowerCase() == lower)
        return e as Map<String, dynamic>;
    }
    return null;
  }

  /// If no exact match, do a simple contains search and return first hit
  Map<String, dynamic>? fuzzySearch(String query) {
    final q = query.toLowerCase();
    for (final e in _db) {
      final name = (e['name'] as String).toLowerCase();
      if (name.contains(q)) return e as Map<String, dynamic>;
    }
    return null;
  }

  /// Returns default nutrition structure if nothing matches
  Map<String, dynamic> defaultNutrition() {
    return {"calories": 250, "carbs": 30, "protein": 8, "fat": 10};
  }
}
