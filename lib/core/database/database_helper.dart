import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../features/health_records/models/health_record.dart';

/// Manages the local SQLite database (`healthmate.db`) for HealthMate.
class DatabaseHelper {
  static const String databaseName = 'healthmate.db';
  static const int databaseVersion = 1;
  static const String tableHealthRecords = 'health_records';

  static final DatabaseHelper instance = DatabaseHelper._internal();

  Database? _database;
  final String? _customPath;

  DatabaseHelper._internal() : _customPath = null;

  /// Creates a [DatabaseHelper] using a custom path (useful for testing).
  DatabaseHelper.withPath(String path) : _customPath = path;

  /// Returns the open SQLite database, initialising it if necessary.
  Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final String dbPath;
    if (_customPath != null) {
      dbPath = _customPath;
    } else {
      final databasesDir = await getDatabasesPath();
      dbPath = p.join(databasesDir, databaseName);
    }

    return openDatabase(dbPath, version: databaseVersion, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableHealthRecords (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        steps INTEGER NOT NULL,
        calories INTEGER NOT NULL,
        water INTEGER NOT NULL
      )
    ''');
  }

  /// Inserts a new [HealthRecord] and returns its generated row ID.
  Future<int> insertRecord(HealthRecord record) async {
    final db = await database;
    return db.insert(
      tableHealthRecords,
      record.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Returns all health records sorted by date (newest first).
  Future<List<HealthRecord>> getAllRecords() async {
    final db = await database;
    final maps = await db.query(
      tableHealthRecords,
      orderBy: 'date DESC, id DESC',
    );
    return maps.map(HealthRecord.fromMap).toList();
  }

  /// Returns all health records matching [date] (YYYY-MM-DD).
  Future<List<HealthRecord>> getRecordsByDate(String date) async {
    final db = await database;
    final maps = await db.query(
      tableHealthRecords,
      where: 'date = ?',
      whereArgs: [date],
      orderBy: 'id DESC',
    );
    return maps.map(HealthRecord.fromMap).toList();
  }

  /// Updates an existing [HealthRecord] by its [id].
  Future<int> updateRecord(HealthRecord record) async {
    if (record.id == null) {
      throw ArgumentError('Cannot update a HealthRecord without an id.');
    }
    final db = await database;
    return db.update(
      tableHealthRecords,
      record.toMap(),
      where: 'id = ?',
      whereArgs: [record.id],
    );
  }

  /// Deletes the health record with the given [id].
  Future<int> deleteRecord(int id) async {
    final db = await database;
    return db.delete(tableHealthRecords, where: 'id = ?', whereArgs: [id]);
  }

  /// Calculates the total steps, calories, and water for [date] (YYYY-MM-DD).
  Future<Map<String, int>> getDailyTotals(String date) async {
    final db = await database;
    final result = await db.rawQuery(
      '''
      SELECT
        COALESCE(SUM(steps), 0) AS totalSteps,
        COALESCE(SUM(calories), 0) AS totalCalories,
        COALESCE(SUM(water), 0) AS totalWater
      FROM $tableHealthRecords
      WHERE date = ?
      ''',
      [date],
    );

    if (result.isEmpty) {
      return {'steps': 0, 'calories': 0, 'water': 0};
    }

    final row = result.first;
    return {
      'steps': (row['totalSteps'] as num?)?.toInt() ?? 0,
      'calories': (row['totalCalories'] as num?)?.toInt() ?? 0,
      'water': (row['totalWater'] as num?)?.toInt() ?? 0,
    };
  }

  /// Returns the total number of stored records.
  Future<int> getRecordCount() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) FROM $tableHealthRecords',
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Closes the database connection.
  Future<void> close() async {
    if (_database != null && _database!.isOpen) {
      await _database!.close();
      _database = null;
    }
  }
}
