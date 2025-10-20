import 'package:sqflite/sqflite.dart';
import '../../../core/database_helper.dart';

enum ThemeMode { light, dark, auto }

class Settings {
  final String? id;
  final int? dailyLimitMg;
  final bool? enableLimitAlert;
  final bool? enableEveningReminder;
  final bool? enableDailySummary;
  final bool? enableAppOpenAlert;
  final bool? notificationPermissionGranted;
  final ThemeMode? themeMode;
  final String? eveningReminderTime;
  final String? dailySummaryTime;
  final String? createdAt;
  final String? updatedAt;
  final int? deleted;

  const Settings({
    this.id,
    this.dailyLimitMg,
    this.enableLimitAlert,
    this.enableEveningReminder,
    this.enableDailySummary,
    this.enableAppOpenAlert,
    this.notificationPermissionGranted,
    this.themeMode,
    this.eveningReminderTime,
    this.dailySummaryTime,
    this.createdAt,
    this.updatedAt,
    this.deleted,
  });

  static const String createTableQuery = '''
    CREATE TABLE settings (
      id TEXT PRIMARY KEY,
      dailyLimitMg INTEGER,
      enableLimitAlert INTEGER,
      enableEveningReminder INTEGER,
      enableDailySummary INTEGER,
      enableAppOpenAlert INTEGER,
      notificationPermissionGranted INTEGER,
      themeMode TEXT,
      eveningReminderTime TEXT,
      dailySummaryTime TEXT,
      createdAt TEXT,
      updatedAt TEXT,
      deleted INTEGER DEFAULT 0
    )
  ''';

  Map<String, dynamic> toMap() {
    return {
      'id': id ?? 'user_settings',
      'dailyLimitMg': dailyLimitMg,
      'enableLimitAlert': enableLimitAlert == true ? 1 : 0,
      'enableEveningReminder': enableEveningReminder == true ? 1 : 0,
      'enableDailySummary': enableDailySummary == true ? 1 : 0,
      'enableAppOpenAlert': enableAppOpenAlert == true ? 1 : 0,
      'notificationPermissionGranted': notificationPermissionGranted == true ? 1 : 0,
      'themeMode': themeMode?.name,
      'eveningReminderTime': eveningReminderTime ?? '18:00',
      'dailySummaryTime': dailySummaryTime ?? '21:00',
      'createdAt': createdAt ?? DateTime.now().toIso8601String(),
      'updatedAt': updatedAt ?? DateTime.now().toIso8601String(),
      'deleted': deleted ?? 0,
    };
  }

  static Settings fromMap(Map<String, dynamic> map) {
    return Settings(
      id: map['id'],
      dailyLimitMg: map['dailyLimitMg'],
      enableLimitAlert: map['enableLimitAlert'] == 1,
      enableEveningReminder: map['enableEveningReminder'] == 1,
      enableDailySummary: map['enableDailySummary'] == 1,
      enableAppOpenAlert: map['enableAppOpenAlert'] == 1,
      notificationPermissionGranted: map['notificationPermissionGranted'] == 1,
      themeMode: map['themeMode'] != null
          ? ThemeMode.values.firstWhere(
              (e) => e.name == map['themeMode'],
              orElse: () => ThemeMode.auto,
            )
          : null,
      eveningReminderTime: map['eveningReminderTime'],
      dailySummaryTime: map['dailySummaryTime'],
      createdAt: map['createdAt'],
      updatedAt: map['updatedAt'],
      deleted: map['deleted'],
    );
  }

  Settings copyWith({
    String? id,
    int? dailyLimitMg,
    bool? enableLimitAlert,
    bool? enableEveningReminder,
    bool? enableDailySummary,
    bool? enableAppOpenAlert,
    bool? notificationPermissionGranted,
    ThemeMode? themeMode,
    String? eveningReminderTime,
    String? dailySummaryTime,
    String? createdAt,
    String? updatedAt,
    int? deleted,
  }) {
    return Settings(
      id: id ?? this.id,
      dailyLimitMg: dailyLimitMg ?? this.dailyLimitMg,
      enableLimitAlert: enableLimitAlert ?? this.enableLimitAlert,
      enableEveningReminder: enableEveningReminder ?? this.enableEveningReminder,
      enableDailySummary: enableDailySummary ?? this.enableDailySummary,
      enableAppOpenAlert: enableAppOpenAlert ?? this.enableAppOpenAlert,
      notificationPermissionGranted: notificationPermissionGranted ?? this.notificationPermissionGranted,
      themeMode: themeMode ?? this.themeMode,
      eveningReminderTime: eveningReminderTime ?? this.eveningReminderTime,
      dailySummaryTime: dailySummaryTime ?? this.dailySummaryTime,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
    );
  }

  Future<void> save() async {
    if (id == null) return;
    final db = await DatabaseHelper.database;
    await db.insert(
      'settings',
      toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<Settings> getSettings() async {
    final db = await DatabaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'settings',
      where: 'id = ? AND deleted = ?',
      whereArgs: ['user_settings', 0],
      limit: 1,
    );

    if (maps.isNotEmpty) {
      return Settings.fromMap(maps.first);
    }

    final defaultSettings = Settings(
      id: 'user_settings',
      dailyLimitMg: 400,
      enableLimitAlert: true,
      enableEveningReminder: true,
      enableDailySummary: true,
      enableAppOpenAlert: true,
      notificationPermissionGranted: false,
      themeMode: ThemeMode.auto,
      eveningReminderTime: '18:00',
      dailySummaryTime: '21:00',
      createdAt: DateTime.now().toIso8601String(),
      updatedAt: DateTime.now().toIso8601String(),
      deleted: 0,
    );

    await defaultSettings.save();
    return defaultSettings;
  }

  static Future<void> resetSettings() async {
    final db = await DatabaseHelper.database;
    await db.update(
      'settings',
      {'deleted': 1, 'updatedAt': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: ['user_settings'],
    );
  }
}