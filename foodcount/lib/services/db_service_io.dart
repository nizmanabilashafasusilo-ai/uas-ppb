import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/food.dart';

class DBService {
  static final DBService _instance = DBService._internal();
  factory DBService() => _instance;
  DBService._internal();

  static Database? _db;
  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'food_journey.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (database, version) async {
        await database.execute('''
          CREATE TABLE foods (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            category TEXT,
            note TEXT,
            imagePath TEXT,
            rating INTEGER,
            date TEXT,
            calories REAL,
            carbs REAL,
            protein REAL,
            fat REAL
          )
        ''');
      },
    );
  }

  Future<int> insertFood(Food f) async {
    final dbClient = await db;
    return await dbClient.insert('foods', f.toMap());
  }

  Future<List<Food>> getAllFoods() async {
    final dbClient = await db;
    final res = await dbClient.query('foods', orderBy: 'date DESC');
    return res.map((e) => Food.fromMap(e)).toList();
  }

  Future<int> updateFood(Food f) async {
    final dbClient = await db;
    return await dbClient
        .update('foods', f.toMap(), where: 'id = ?', whereArgs: [f.id]);
  }

  Future<int> deleteFood(int id) async {
    final dbClient = await db;
    return await dbClient.delete('foods', where: 'id = ?', whereArgs: [id]);
  }
}
