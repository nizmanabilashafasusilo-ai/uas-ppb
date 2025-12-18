import 'dart:convert';
import 'dart:html' as html;
import '../models/food.dart';

class DBService {
  static final DBService _instance = DBService._internal();
  factory DBService() => _instance;
  DBService._internal();

  static const _storageKey = 'food_journey_db';

  Future<List<Food>> getAllFoods() async {
    try {
      // Read stored JSON from localStorage
      final raw = _readFromStorage();
      // debug
      // ignore: avoid_print
      print(
          '[DBWEB] getAllFoods raw=${raw == null ? '<null>' : raw.length.toString() + " chars"}');
      if (raw == null || raw.isEmpty) return [];
      final list = json.decode(raw) as List<dynamic>;
      return list
          .map((e) => Food.fromMap(Map<String, dynamic>.from(e)))
          .toList();
    } catch (e) {
      // ignore: avoid_print
      print('[DBWEB] getAllFoods error: $e');
      return [];
    }
  }

  Future<int> insertFood(Food f) async {
    final entries = await getAllFoods();
    final nextId = (entries.isEmpty)
        ? 1
        : (entries.map((e) => e.id ?? 0).reduce((a, b) => a > b ? a : b) + 1);
    f.id = nextId;
    entries.insert(0, f);
    _writeToStorage(entries);
    // ignore: avoid_print
    print(
        '[DBWEB] insertFood id=${f.id} name=${f.name} entries=${entries.length}');
    return f.id!;
  }

  Future<int> updateFood(Food f) async {
    final entries = await getAllFoods();
    final idx = entries.indexWhere((e) => e.id == f.id);
    if (idx >= 0) entries[idx] = f;
    _writeToStorage(entries);
    return 1;
  }

  Future<int> deleteFood(int id) async {
    final entries = await getAllFoods();
    entries.removeWhere((e) => e.id == id);
    _writeToStorage(entries);
    return 1;
  }

  String? _readFromStorage() {
    try {
      final v = html.window.localStorage[_storageKey];
      // ignore: avoid_print
      print(
          '[DBWEB] _readFromStorage -> ${v == null ? '<null>' : v.length.toString() + " chars"}');
      return v;
    } catch (e) {
      // ignore: avoid_print
      print('[DBWEB] _readFromStorage error: $e');
      return null;
    }
  }

  void _writeToStorage(List<Food> entries) {
    try {
      final encoded = json.encode(entries.map((e) => e.toMap()).toList());
      html.window.localStorage[_storageKey] = encoded;
      // ignore: avoid_print
      print('[DBWEB] _writeToStorage wrote ${encoded.length} chars');
    } catch (e) {
      // ignore write errors
      // ignore: avoid_print
      print('[DBWEB] _writeToStorage error: $e');
    }
  }
}
