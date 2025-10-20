import 'package:flutter/material.dart';
import '../models/settings.dart' as model;
import '../services/settings_service.dart';

class SettingsController extends ChangeNotifier {
  final SettingsService _settingsService = SettingsService();

  model.Settings? _settings;
  bool _isLoading = true;
  String? _error;

  model.Settings? get settings => _settings;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadSettings() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _settings = await _settingsService.getSettings();
    } catch (e) {
      _error = 'Failed to load settings';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateDailyLimit(int limitMg) async {
    try {
      await _settingsService.updateDailyLimit(limitMg);
      _settings = _settings?.copyWith(dailyLimitMg: limitMg);
      notifyListeners();
    } catch (e) {
      _error = 'Failed to update daily limit';
      notifyListeners();
    }
  }

  Future<void> updateNotificationSetting(String settingType, bool enabled) async {
    try {
      await _settingsService.updateNotificationSetting(settingType, enabled);

      switch (settingType) {
        case 'limitAlert':
          _settings = _settings?.copyWith(enableLimitAlert: enabled);
          break;
        case 'eveningReminder':
          _settings = _settings?.copyWith(enableEveningReminder: enabled);
          break;
        case 'dailySummary':
          _settings = _settings?.copyWith(enableDailySummary: enabled);
          break;
      }
      notifyListeners();
    } catch (e) {
      _error = 'Failed to update notification setting';
      notifyListeners();
    }
  }

  Future<void> updateThemeMode(model.ThemeMode themeMode) async {
    try {
      await _settingsService.updateThemeMode(themeMode);
      _settings = _settings?.copyWith(themeMode: themeMode);
      notifyListeners();
    } catch (e) {
      _error = 'Failed to update theme';
      notifyListeners();
    }
  }

  Future<String> exportData(String format) async {
    try {
      if (format == 'json') {
        return await _settingsService.exportDataToJson();
      } else {
        return await _settingsService.exportDataToCsv();
      }
    } catch (e) {
      _error = 'Failed to export data';
      notifyListeners();
      return '';
    }
  }

  Future<void> resetAllData() async {
    try {
      await _settingsService.resetAllData();
      await loadSettings();
    } catch (e) {
      _error = 'Failed to reset data';
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}