import 'package:flutter/material.dart';
import '../models/food.dart';
import '../services/db_service.dart';
import '../services/nutrition_service.dart';

class FoodProvider extends ChangeNotifier {
  final DBService _db = DBService();
  final NutritionService nutritionService;
  List<Food> foods = [];

  FoodProvider({required this.nutritionService});

  Future<void> init() async {
    await nutritionService.loadDb();
    await fetchAll();
  }

  Future<void> fetchAll() async {
    try {
      foods = await _db.getAllFoods();
    } catch (e, st) {
      // If running on a platform without sqflite (web), swallow the error
      // so the app can still start and show an empty list.
      print('DB fetchAll error: $e\n$st');
      foods = [];
    }
    notifyListeners();
  }

  Future<void> addFood(Food f) async {
    try {
      await _db.insertFood(f);
    } catch (e, st) {
      print('DB insert error: $e\n$st');
    }
    await fetchAll();
  }

  Future<void> updateFood(Food f) async {
    try {
      await _db.updateFood(f);
    } catch (e, st) {
      print('DB update error: $e\n$st');
    }
    await fetchAll();
  }

  Future<void> deleteFood(int id) async {
    try {
      await _db.deleteFood(id);
    } catch (e, st) {
      print('DB delete error: $e\n$st');
    }
    await fetchAll();
  }

  /// Given a selected name/category, return estimated nutrition map
  Map<String, dynamic> estimateNutrition({String? name, String? category}) {
    if (name != null) {
      final byName = nutritionService.findByName(name);
      if (byName != null) return byName;
      final fuzzy = nutritionService.fuzzySearch(name);
      if (fuzzy != null) return fuzzy;
    }
    if (category != null) {
      final byCat = nutritionService.findByCategory(category);
      if (byCat != null) return byCat;
    }
    return nutritionService.defaultNutrition();
  }
}
