//lib/databse/db_helper.dart
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../data/default_foods.dart';
import '../models/daily_summary.dart';
import '../models/food_item.dart';
import '../models/meal_log.dart';
import '../models/user_profile.dart';

class DbHelper {
  static final DbHelper instance = DbHelper._init();
  static Database? _database;

  DbHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('calorie_tracker.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      onOpen: (db) async {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS settings (
            key TEXT PRIMARY KEY,
            value TEXT NOT NULL
          )
        ''');
        await _ensureCategoryColumn(db);
      },
    );
  }

  Future<void> _ensureCategoryColumn(Database db) async {
    final columns = await db.rawQuery('PRAGMA table_info(foods)');
    final hasCategory = columns.any((col) => col['name'] == 'category');
    if (!hasCategory) {
      await db.execute(
        "ALTER TABLE foods ADD COLUMN category TEXT NOT NULL DEFAULT 'Makanan Berat'",
      );
      await db.update(
        'foods',
        {'category': 'Makanan Ringan'},
        where: 'name = ?',
        whereArgs: ['Pisang'],
      );
      await db.update(
        'foods',
        {'category': 'Minuman'},
        where: 'name IN (?, ?)',
        whereArgs: ['Susu Full Cream', 'Kopi Hitam Tanpa Gula'],
      );
    }
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _ensureCategoryColumn(db);
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE foods (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        category TEXT NOT NULL DEFAULT 'Makanan Berat',
        calories_per_100g REAL NOT NULL,
        protein_per_100g REAL NOT NULL,
        carbs_per_100g REAL NOT NULL,
        fat_per_100g REAL NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE meal_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        food_name TEXT NOT NULL,
        meal_type TEXT NOT NULL,
        gram REAL NOT NULL,
        calories REAL NOT NULL,
        protein REAL NOT NULL,
        carbs REAL NOT NULL,
        fat REAL NOT NULL,
        date TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    final batch = db.batch();
    for (final food in defaultFoods) {
      batch.insert('foods', food.toMap());
    }
    await batch.commit(noResult: true);
  }

  // --- Pengaturan Target / Batas Kalori Harian ---
  Future<double> getDailyCalorieTarget() async {
    final db = await instance.database;
    final res = await db.query(
      'settings',
      where: 'key = ?',
      whereArgs: ['daily_target'],
    );
    if (res.isNotEmpty) {
      return double.tryParse(res.first['value'] as String) ?? 2000.0;
    }
    return 2000.0;
  }

  Future<void> setDailyCalorieTarget(double target) async {
    final db = await instance.database;
    await db.insert(
      'settings',
      {'key': 'daily_target', 'value': target.toString()},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // --- Pengaturan Profil User, BMR/TDEE & Dark Mode ---
  Future<UserProfile> getUserProfile() async {
    final db = await instance.database;
    final maps = await db.query('settings');
    final Map<String, String> data = {
      for (final row in maps) row['key'] as String: row['value'] as String,
    };

    return UserProfile(
      name: data['user_name'] ?? 'Pengguna',
      isMale: (data['user_is_male'] ?? 'true') == 'true',
      heightCm: double.tryParse(data['user_height'] ?? '') ?? 170.0,
      weightKg: double.tryParse(data['user_weight'] ?? '') ?? 65.0,
      birthDate: DateTime.tryParse(data['user_birth_date'] ?? '') ?? DateTime(2004, 1, 1),
      activityLevel: data['user_activity_level'] ?? 'Sedang',
      goal: data['user_goal'] ?? 'Menjaga berat badan',
      calorieAdjustment: double.tryParse(data['user_calorie_adjustment'] ?? '') ?? 400.0,
    );
  }

  Future<void> saveUserProfile(UserProfile profile) async {
    final db = await instance.database;
    final batch = db.batch();

    final entries = {
      'user_name': profile.name,
      'user_is_male': profile.isMale.toString(),
      'user_height': profile.heightCm.toString(),
      'user_weight': profile.weightKg.toString(),
      'user_birth_date': profile.birthDate.toIso8601String(),
      'user_activity_level': profile.activityLevel,
      'user_goal': profile.goal,
      'user_calorie_adjustment': profile.calorieAdjustment.toString(),
      'daily_target': profile.targetCalories.toStringAsFixed(0),
    };

    entries.forEach((key, value) {
      batch.insert(
        'settings',
        {'key': key, 'value': value},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });

    await batch.commit(noResult: true);
  }

  Future<bool> getDarkMode() async {
    final db = await instance.database;
    final res = await db.query(
      'settings',
      where: 'key = ?',
      whereArgs: ['is_dark_mode'],
    );
    if (res.isNotEmpty) {
      return res.first['value'] == 'true';
    }
    return false;
  }

  Future<void> setDarkMode(bool isDark) async {
    final db = await instance.database;
    await db.insert(
      'settings',
      {'key': 'is_dark_mode', 'value': isDark.toString()},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // --- CRUD Master Makanan & Minuman ---
  Future<List<FoodItem>> getFoods({
    String keyword = '',
    String category = 'Semua',
  }) async {
    final db = await instance.database;
    final List<String> whereClauses = [];
    final List<dynamic> whereArgs = [];

    if (keyword.isNotEmpty) {
      whereClauses.add('name LIKE ?');
      whereArgs.add('%$keyword%');
    }
    if (category != 'Semua') {
      whereClauses.add('category = ?');
      whereArgs.add(category);
    }

    final maps = await db.query(
      'foods',
      where: whereClauses.isEmpty ? null : whereClauses.join(' AND '),
      whereArgs: whereArgs.isEmpty ? null : whereArgs,
      orderBy: 'id DESC',
    );
    return maps.map((e) => FoodItem.fromMap(e)).toList();
  }

  Future<int> insertFood(FoodItem food) async {
    final db = await instance.database;
    return await db.insert('foods', food.toMap());
  }

  Future<int> updateFood(FoodItem food) async {
    final db = await instance.database;
    return await db.update(
      'foods',
      food.toMap(),
      where: 'id = ?',
      whereArgs: [food.id],
    );
  }

  Future<int> deleteFood(int id) async {
    final db = await instance.database;
    return await db.delete('foods', where: 'id = ?', whereArgs: [id]);
  }

  // --- CRUD Log Konsumsi Harian ---
  Future<int> insertMealLog(MealLog log) async {
    final db = await instance.database;
    return await db.insert('meal_logs', log.toMap());
  }

  Future<List<MealLog>> getMealLogsByDate(String date) async {
    final db = await instance.database;
    final maps = await db.query(
      'meal_logs',
      where: 'date = ?',
      whereArgs: [date],
      orderBy: 'id DESC',
    );
    return maps.map((e) => MealLog.fromMap(e)).toList();
  }

  Future<int> updateMealLog(MealLog log) async {
    final db = await instance.database;
    return await db.update(
      'meal_logs',
      log.toMap(),
      where: 'id = ?',
      whereArgs: [log.id],
    );
  }

  Future<int> deleteMealLog(int id) async {
    final db = await instance.database;
    return await db.delete('meal_logs', where: 'id = ?', whereArgs: [id]);
  }

  // --- Ringkasan Log Bulanan (Agregasi per Tanggal) ---
  Future getMonthlySummary(int year, int month) async {
    final db = await instance.database;
    final monthPrefix = '$year-${month.toString().padLeft(2, '0')}';

    final rows = await db.rawQuery('''
      SELECT 
        date,
        COUNT(*) as item_count,
        SUM(calories) as total_calories,
        SUM(protein) as total_protein,
        SUM(carbs) as total_carbs,
        SUM(fat) as total_fat
      FROM meal_logs
      WHERE date LIKE ?
      GROUP BY date
    ''', ['$monthPrefix-%']);

    final Map<String, DailySummary> result = {};
    for (final row in rows) {
      final dateStr = row['date'] as String;
      result[dateStr] = DailySummary(
        date: dateStr,
        itemCount: (row['item_count'] as num).toInt(),
        totalCalories: (row['total_calories'] as num?)?.toDouble() ?? 0,
        totalProtein: (row['total_protein'] as num?)?.toDouble() ?? 0,
        totalCarbs: (row['total_carbs'] as num?)?.toDouble() ?? 0,
        totalFat: (row['total_fat'] as num?)?.toDouble() ?? 0,
      );
    }
    return result;
  }
}