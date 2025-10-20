import 'package:sqflite/sqflite.dart';
import '../../../core/database_helper.dart';

class Drink {
  final String? id;
  final String? name;
  final int? caffeineAmount;
  final String? emoji;
  final DateTime? timestamp;
  final String? createdAt;
  final String? updatedAt;
  final int? deleted;

  const Drink({
    this.id,
    this.name,
    this.caffeineAmount,
    this.emoji,
    this.timestamp,
    this.createdAt,
    this.updatedAt,
    this.deleted,
  });

  static const String createTableQuery = '''
    CREATE TABLE drinks (
      id TEXT PRIMARY KEY,
      name TEXT,
      caffeineAmount INTEGER,
      emoji TEXT,
      timestamp TEXT,
      createdAt TEXT,
      updatedAt TEXT,
      deleted INTEGER DEFAULT 0
    )
  ''';

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'caffeineAmount': caffeineAmount,
      'emoji': emoji,
      'timestamp': timestamp?.toIso8601String(),
      'createdAt': createdAt ?? DateTime.now().toIso8601String(),
      'updatedAt': updatedAt ?? DateTime.now().toIso8601String(),
      'deleted': deleted ?? 0,
    };
  }

  static Drink fromMap(Map<String, dynamic> map) {
    return Drink(
      id: map['id'],
      name: map['name'],
      caffeineAmount: map['caffeineAmount'],
      emoji: map['emoji'],
      timestamp: map['timestamp'] != null ? DateTime.parse(map['timestamp']) : null,
      createdAt: map['createdAt'],
      updatedAt: map['updatedAt'],
      deleted: map['deleted'],
    );
  }

  Drink copyWith({
    String? id,
    String? name,
    int? caffeineAmount,
    String? emoji,
    DateTime? timestamp,
    String? createdAt,
    String? updatedAt,
    int? deleted,
  }) {
    return Drink(
      id: id ?? this.id,
      name: name ?? this.name,
      caffeineAmount: caffeineAmount ?? this.caffeineAmount,
      emoji: emoji ?? this.emoji,
      timestamp: timestamp ?? this.timestamp,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
    );
  }

  Future<void> save() async {
    if (id == null) return;
    try {
      final db = await DatabaseHelper.database;
      await db.insert(
        'drinks',
        toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      throw Exception('Failed to save drink: $e');
    }
  }

  static Future<List<Drink>> getAll() async {
    try {
      final db = await DatabaseHelper.database;
      final List<Map<String, dynamic>> maps = await db.query(
        'drinks',
        where: 'deleted = ?',
        whereArgs: [0],
        orderBy: 'timestamp DESC',
      );
      return List.generate(maps.length, (i) => Drink.fromMap(maps[i]));
    } catch (e) {
      return [];
    }
  }

  static Future<List<Drink>> getTodaysDrinks() async {
    try {
      final db = await DatabaseHelper.database;
      final today = DateTime.now();
      final startOfDay = DateTime(today.year, today.month, today.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      final List<Map<String, dynamic>> maps = await db.query(
        'drinks',
        where: 'deleted = ? AND timestamp >= ? AND timestamp < ?',
        whereArgs: [
          0,
          startOfDay.toIso8601String(),
          endOfDay.toIso8601String(),
        ],
        orderBy: 'timestamp DESC',
      );
      return List.generate(maps.length, (i) => Drink.fromMap(maps[i]));
    } catch (e) {
      return [];
    }
  }

  Future<void> delete() async {
    if (id == null) return;
    try {
      final db = await DatabaseHelper.database;
      await db.update(
        'drinks',
        {'deleted': 1, 'updatedAt': DateTime.now().toIso8601String()},
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      throw Exception('Failed to delete drink: $e');
    }
  }
}