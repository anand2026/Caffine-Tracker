import 'dart:io';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import 'package:csv/csv.dart';
import '../models/settings.dart';
import '../../dashboard/models/drink.dart';
import '../../notifications/services/notification_service.dart';

class SettingsService {
  Future<Settings> getSettings() async {
    return await Settings.getSettings();
  }

  Future<void> updateDailyLimit(int limitMg) async {
    final currentSettings = await getSettings();
    final updatedSettings = currentSettings.copyWith(
      dailyLimitMg: limitMg,
      updatedAt: DateTime.now().toIso8601String(),
    );
    await updatedSettings.save();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('daily_limit_mg', limitMg);
  }

  Future<void> updateNotificationSetting(String settingType, bool enabled) async {
    final currentSettings = await getSettings();
    Settings updatedSettings;

    switch (settingType) {
      case 'limitAlert':
        updatedSettings = currentSettings.copyWith(
          enableLimitAlert: enabled,
          updatedAt: DateTime.now().toIso8601String(),
        );
        break;
      case 'eveningReminder':
        updatedSettings = currentSettings.copyWith(
          enableEveningReminder: enabled,
          updatedAt: DateTime.now().toIso8601String(),
        );
        break;
      case 'dailySummary':
        updatedSettings = currentSettings.copyWith(
          enableDailySummary: enabled,
          updatedAt: DateTime.now().toIso8601String(),
        );
        break;
      case 'appOpenAlert':
        updatedSettings = currentSettings.copyWith(
          enableAppOpenAlert: enabled,
          updatedAt: DateTime.now().toIso8601String(),
        );
        break;
      default:
        return;
    }

    await updatedSettings.save();

    final prefs = await SharedPreferences.getInstance();
    switch (settingType) {
      case 'limitAlert':
        await prefs.setBool('enable_limit_alert', enabled);
        break;
      case 'eveningReminder':
        await prefs.setBool('enable_evening_reminder', enabled);
        // Reschedule evening reminder when toggled
        await NotificationService().scheduleEveningReminder();
        break;
      case 'dailySummary':
        await prefs.setBool('enable_daily_summary', enabled);
        // Reschedule daily summary when toggled
        await NotificationService().scheduleDailySummary();
        break;
      case 'appOpenAlert':
        await prefs.setBool('enable_app_open_alert', enabled);
        break;
    }
  }

  Future<void> updateNotificationTime(String settingType, String time) async {
    final currentSettings = await getSettings();
    Settings updatedSettings;

    switch (settingType) {
      case 'eveningReminder':
        updatedSettings = currentSettings.copyWith(
          eveningReminderTime: time,
          updatedAt: DateTime.now().toIso8601String(),
        );
        break;
      case 'dailySummary':
        updatedSettings = currentSettings.copyWith(
          dailySummaryTime: time,
          updatedAt: DateTime.now().toIso8601String(),
        );
        break;
      default:
        return;
    }

    await updatedSettings.save();

    final prefs = await SharedPreferences.getInstance();
    switch (settingType) {
      case 'eveningReminder':
        await prefs.setString('evening_reminder_time', time);
        // Reschedule with new time
        await NotificationService().scheduleEveningReminder();
        break;
      case 'dailySummary':
        await prefs.setString('daily_summary_time', time);
        // Reschedule with new time
        await NotificationService().scheduleDailySummary();
        break;
    }
  }

  Future<void> updateThemeMode(ThemeMode themeMode) async {
    final currentSettings = await getSettings();
    final updatedSettings = currentSettings.copyWith(
      themeMode: themeMode,
      updatedAt: DateTime.now().toIso8601String(),
    );
    await updatedSettings.save();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme_mode', themeMode.name);
  }

  Future<String> exportDataToCsv() async {
    final drinks = await Drink.getAll();

    if (drinks.isEmpty) {
      return '';
    }

    final csvData = <List<String>>[];
    csvData.add(['Date', 'Time', 'Drink Name', 'Emoji', 'Caffeine (mg)', 'ID', 'Created At']);

    for (final drink in drinks) {
      if (drink.timestamp != null && drink.name != null && drink.caffeineAmount != null) {
        final date = '${drink.timestamp!.year}-${drink.timestamp!.month.toString().padLeft(2, '0')}-${drink.timestamp!.day.toString().padLeft(2, '0')}';
        final time = '${drink.timestamp!.hour.toString().padLeft(2, '0')}:${drink.timestamp!.minute.toString().padLeft(2, '0')}';
        csvData.add([
          date,
          time,
          drink.name ?? '',
          drink.emoji ?? '',
          drink.caffeineAmount?.toString() ?? '0',
          drink.id ?? '',
          drink.createdAt ?? '',
        ]);
      }
    }

    return const ListToCsvConverter().convert(csvData);
  }

  Future<String> exportDataToJson() async {
    final drinks = await Drink.getAll();
    final settings = await getSettings();

    if (drinks.isEmpty) {
      return '';
    }

    final exportData = {
      'exportDate': DateTime.now().toIso8601String(),
      'version': '1.0',
      'settings': {
        'dailyLimitMg': settings.dailyLimitMg,
        'themeMode': settings.themeMode?.name,
        'notificationPermissionGranted': settings.notificationPermissionGranted,
        'enableLimitAlert': settings.enableLimitAlert,
        'enableEveningReminder': settings.enableEveningReminder,
        'enableDailySummary': settings.enableDailySummary,
        'enableAppOpenAlert': settings.enableAppOpenAlert,
        'eveningReminderTime': settings.eveningReminderTime,
        'dailySummaryTime': settings.dailySummaryTime,
      },
      'drinks': drinks.map((drink) => {
        'id': drink.id,
        'name': drink.name,
        'emoji': drink.emoji,
        'caffeineAmount': drink.caffeineAmount,
        'timestamp': drink.timestamp?.toIso8601String(),
        'createdAt': drink.createdAt,
        'updatedAt': drink.updatedAt,
      }).toList(),
      'totalDrinks': drinks.length,
      'totalCaffeine': drinks.fold<int>(0, (sum, drink) => sum + (drink.caffeineAmount ?? 0)),
    };

    const encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(exportData);
  }

  Future<String> exportDataToFile(String format) async {
    try {
      final String content;
      final String extension;

      if (format == 'json') {
        content = await exportDataToJson();
        extension = 'json';
      } else {
        content = await exportDataToCsv();
        extension = 'csv';
      }

      if (content.isEmpty) {
        throw Exception('No data to export');
      }

      final directory = await getApplicationDocumentsDirectory();
      final fileName = 'caffeine_data_${DateTime.now().toIso8601String().split('T')[0]}.$extension';
      final file = File('${directory.path}/$fileName');

      await file.writeAsString(content);
      return file.path;
    } catch (e) {
      throw Exception('Failed to export data to file: $e');
    }
  }

  Future<void> resetAllData() async {
    final drinks = await Drink.getAll();
    for (final drink in drinks) {
      await drink.delete();
    }
    await Settings.resetSettings();
  }

  Future<bool> requestNotificationPermission() async {
    final notificationService = NotificationService();
    final result = await notificationService.requestNotificationPermission();

    final currentSettings = await getSettings();
    final updatedSettings = currentSettings.copyWith(
      notificationPermissionGranted: result,
      updatedAt: DateTime.now().toIso8601String(),
    );
    await updatedSettings.save();

    return result;
  }

  Future<void> showTestNotification() async {
    final notificationService = NotificationService();
    await notificationService.showTestNotification();
  }

  // ===== SUPPORTIVE FUNCTIONS ==========================================================================================
}