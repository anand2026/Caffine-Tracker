import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../features/dashboard/models/drink.dart';
import '../features/settings/models/settings.dart';

class DatabaseHelper {
  static Database? _database;
  static Future<Database>? _opening;
  static const String _databaseName = 'caffeine_tracker.db';
  static const int _databaseVersion = 5;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    return _opening ??= _openAndCache();
  }

  static Future<Database> _openAndCache() async {
    try {
      final db = await _initDatabase();
      _database = db;
      return db;
    } finally {
      _opening = null;
    }
  }

  static Future<Database> _initDatabase() async {
    final documentsDirectory = await getDatabasesPath();
    final path = join(documentsDirectory, _databaseName);

    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  static Future<void> _onCreate(Database db, int version) async {
    await db.execute(Drink.createTableQuery);
    await db.execute(Settings.createTableQuery);
  }

  static Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(Settings.createTableQuery);
    }
    if (oldVersion < 3) {
      await db.execute('ALTER TABLE settings ADD COLUMN notificationPermissionGranted INTEGER DEFAULT 0');
    }
    if (oldVersion < 4) {
      await db.execute('ALTER TABLE settings ADD COLUMN enableAppOpenAlert INTEGER DEFAULT 1');
    }
    if (oldVersion < 5) {
      await db.execute('ALTER TABLE settings ADD COLUMN eveningReminderTime TEXT DEFAULT "18:00"');
      await db.execute('ALTER TABLE settings ADD COLUMN dailySummaryTime TEXT DEFAULT "21:00"');
    }
  }

  static Future<void> close() async {
    final pending = _opening;
    final db = _database ?? (pending == null ? null : await pending);
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}
