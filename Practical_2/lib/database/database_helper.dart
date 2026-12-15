import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/activity.dart';
import '../models/user.dart';

/// Central database agent for Practical 2, Part 1 (Student 1).
/// All SQL statements are kept in this class; screens should call these methods.
class DatabaseHelper {
  DatabaseHelper._();

  /// An isolated helper lets tests exercise the same SQL against a real database.
  DatabaseHelper.forTesting(DatabaseFactory factory, String path)
    : _factory = factory,
      _path = path;

  DatabaseFactory? _factory;
  String? _path;
  Future<Database>? _opening;
  static final DatabaseHelper instance = DatabaseHelper._();

  static const _databaseName = 'healthtrack.db';
  static const _databaseVersion = 1;
  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    return _opening ??= _openDatabase();
  }

  Future<Database> _openDatabase() async {
    try {
      final factory = _factory ?? databaseFactory;
      final databasePath =
          _path ?? p.join(await factory.getDatabasesPath(), _databaseName);
      final db = await factory.openDatabase(
        databasePath,
        options: OpenDatabaseOptions(
          version: _databaseVersion,
          onConfigure: (db) async => db.execute('PRAGMA foreign_keys = ON'),
          onCreate: _createTables,
        ),
      );
      _database = db;
      return db;
    } catch (_) {
      _opening = null;
      rethrow;
    }
  }

  Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        first_name TEXT NOT NULL,
        last_name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE activities (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        activity_name TEXT NOT NULL,
        category TEXT NOT NULL,
        duration_minutes INTEGER NOT NULL CHECK(duration_minutes > 0),
        activity_date TEXT NOT NULL,
        estimated_calories INTEGER NOT NULL DEFAULT 0,
        notes TEXT,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_activities_user_id ON activities(user_id)',
    );
  }

  // USERS: database methods are provided for the registration/login team member.
  Future<int> insertUser(AppUser user) async {
    final db = await database;
    return db.insert(
      'users',
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<AppUser?> getUserByEmail(String email) async {
    final db = await database;
    final rows = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email.toLowerCase().trim()],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return AppUser.fromMap(rows.first);
  }

  // ACTIVITIES: methods for the activity CRUD implementation.
  Future<int> insertActivity(Activity activity, {required int userId}) async {
    final db = await database;
    final row = activity.toMap(userId: userId)..remove('id');
    return db.insert('activities', row);
  }

  Future<List<Activity>> getActivitiesByUser(int userId) async {
    final db = await database;
    final rows = await db.query(
      'activities',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'activity_date DESC, id DESC',
    );
    return rows.map(Activity.fromMap).toList(growable: false);
  }

  Future<int> updateActivity(Activity activity, {required int userId}) async {
    final db = await database;
    final row = activity.toMap(userId: userId)..remove('id');
    return db.update(
      'activities',
      row,
      where: 'id = ? AND user_id = ?',
      whereArgs: [activity.id, userId],
    );
  }

  Future<int> deleteActivity(int activityId, {required int userId}) async {
    final db = await database;
    return db.delete(
      'activities',
      where: 'id = ? AND user_id = ?',
      whereArgs: [activityId, userId],
    );
  }

  Future<void> close() async {
    final db = _database;
    if (db == null) return;
    await db.close();
    _database = null;
    _opening = null;
  }
}
