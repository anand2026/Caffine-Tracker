import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/settings.dart';
import '../services/settings_service.dart';

final settingsServiceProvider = Provider<SettingsService>((ref) {
  return SettingsService();
});

final settingsProvider = AsyncNotifierProvider<SettingsNotifier, Settings>(() {
  return SettingsNotifier();
});

class SettingsNotifier extends AsyncNotifier<Settings> {
  late SettingsService _settingsService;

  @override
  Future<Settings> build() async {
    _settingsService = ref.read(settingsServiceProvider);
    return await _settingsService.getSettings();
  }

  Future<void> updateDailyLimit(int limitMg) async {
    state = const AsyncValue.loading();
    try {
      await _settingsService.updateDailyLimit(limitMg);
      final updatedSettings = await _settingsService.getSettings();
      state = AsyncValue.data(updatedSettings);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> updateNotificationSetting(String settingType, bool enabled) async {
    state = const AsyncValue.loading();
    try {
      await _settingsService.updateNotificationSetting(settingType, enabled);
      final updatedSettings = await _settingsService.getSettings();
      state = AsyncValue.data(updatedSettings);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> updateNotificationTime(String settingType, String time) async {
    state = const AsyncValue.loading();
    try {
      await _settingsService.updateNotificationTime(settingType, time);
      final updatedSettings = await _settingsService.getSettings();
      state = AsyncValue.data(updatedSettings);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> updateThemeMode(ThemeMode themeMode) async {
    state = const AsyncValue.loading();
    try {
      await _settingsService.updateThemeMode(themeMode);
      final updatedSettings = await _settingsService.getSettings();
      state = AsyncValue.data(updatedSettings);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<String> exportData(String format) async {
    try {
      if (format == 'json') {
        return await _settingsService.exportDataToJson();
      } else {
        return await _settingsService.exportDataToCsv();
      }
    } catch (error) {
      throw Exception('Failed to export data');
    }
  }

  Future<String> exportDataToFile(String format) async {
    try {
      return await _settingsService.exportDataToFile(format);
    } catch (error) {
      throw Exception('Failed to export data to file');
    }
  }

  Future<void> resetAllData() async {
    state = const AsyncValue.loading();
    try {
      await _settingsService.resetAllData();
      final updatedSettings = await _settingsService.getSettings();
      state = AsyncValue.data(updatedSettings);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<bool> requestNotificationPermission() async {
    try {
      final result = await _settingsService.requestNotificationPermission();
      final updatedSettings = await _settingsService.getSettings();
      state = AsyncValue.data(updatedSettings);
      return result;
    } catch (error) {
      return false;
    }
  }

  Future<void> showTestNotification() async {
    try {
      await _settingsService.showTestNotification();
    } catch (error) {
      throw Exception('Failed to show test notification');
    }
  }
}

final dailyLimitProvider = Provider<int>((ref) {
  final settings = ref.watch(settingsProvider);
  return settings.when(
    data: (settings) => settings.dailyLimitMg ?? 400,
    loading: () => 400,
    error: (_, __) => 400,
  );
});

final themeProvider = Provider<ThemeMode>((ref) {
  final settings = ref.watch(settingsProvider);
  return settings.when(
    data: (settings) => settings.themeMode ?? ThemeMode.auto,
    loading: () => ThemeMode.auto,
    error: (_, __) => ThemeMode.auto,
  );
});