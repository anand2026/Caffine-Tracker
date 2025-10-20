import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'dart:async';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,  // Don't auto-request on iOS
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(initSettings);
    // Don't automatically request permission - let the custom dialog handle it
  }

  Future<bool> requestNotificationPermission() async {
    final result = await _notifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notification_permission_granted', result ?? false);
    await prefs.setBool('notification_permission_requested', true);

    return result ?? false;
  }

  Future<bool> isNotificationPermissionGranted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('notification_permission_granted') ?? false;
  }

  Future<bool> checkAndUpdatePermissionStatus() async {
    print('[NotificationService] Checking actual system permission status...');
    // Check the actual system permission status
    final result = await _notifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.areNotificationsEnabled();

    print('[NotificationService] System permission status: $result');

    // Update SharedPreferences with the actual status
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notification_permission_granted', result ?? false);
    print('[NotificationService] Updated SharedPreferences');

    // Update Settings database to keep it in sync
    await _updateSettingsPermission(result ?? false);
    print('[NotificationService] Updated Settings database');

    return result ?? false;
  }

  Future<bool> wasNotificationPermissionRequested() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('notification_permission_requested') ?? false;
  }

  Future<bool> shouldShowPermissionDialog() async {
    final wasRequested = await wasNotificationPermissionRequested();
    final isGranted = await isNotificationPermissionGranted();
    return !wasRequested || !isGranted;
  }

  Future<void> showTestNotification() async {
    const androidDetails = AndroidNotificationDetails(
      'test_channel',
      'Test Notifications',
      channelDescription: 'Test notification channel',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails();
    const notificationDetails = NotificationDetails(android: androidDetails, iOS: iosDetails);

    await _notifications.show(
      999,
      'Test Notification',
      'This is a test notification from Caffeine Tracker! 🧪',
      notificationDetails,
    );
  }

  Future<void> showLimitNearAlert(int currentMg, int limitMg) async {
    final prefs = await SharedPreferences.getInstance();
    final enableLimitAlert = prefs.getBool('enable_limit_alert') ?? true;

    if (!enableLimitAlert) return;

    const androidDetails = AndroidNotificationDetails(
      'limit_alert',
      'Caffeine Limit Alert',
      channelDescription: 'Notifications when nearing caffeine limit',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails();
    const notificationDetails = NotificationDetails(android: androidDetails, iOS: iosDetails);

    await _notifications.show(
      0,
      'Caffeine Limit Alert',
      'You\'ve consumed $currentMg mg out of $limitMg mg (${((currentMg / limitMg) * 100).round()}%)',
      notificationDetails,
    );
  }

  Future<void> showEveningReminder() async {
    final prefs = await SharedPreferences.getInstance();
    final enableEveningReminder = prefs.getBool('enable_evening_reminder') ?? true;

    if (!enableEveningReminder) return;

    const androidDetails = AndroidNotificationDetails(
      'evening_reminder',
      'Evening Reminder',
      channelDescription: 'Evening caffeine reminder notifications',
      importance: Importance.defaultImportance,
    );

    const iosDetails = DarwinNotificationDetails();
    const notificationDetails = NotificationDetails(android: androidDetails, iOS: iosDetails);

    await _notifications.show(
      1,
      'Evening Caffeine Reminder',
      'Avoid caffeine now for better rest!',
      notificationDetails,
    );
  }

  Future<void> showDailySummary(int totalMg, int limitMg) async {
    final prefs = await SharedPreferences.getInstance();
    final enableDailySummary = prefs.getBool('enable_daily_summary') ?? true;

    if (!enableDailySummary) return;

    final percentage = (totalMg / limitMg * 100).round();
    String message;

    if (percentage <= 60) {
      message = 'Today\'s total: $totalMg mg — Great job staying balanced!';
    } else if (percentage <= 90) {
      message = 'Today\'s total: $totalMg mg — Good moderation today!';
    } else {
      message = 'Today\'s total: $totalMg mg — Consider reducing intake tomorrow.';
    }

    const androidDetails = AndroidNotificationDetails(
      'daily_summary',
      'Daily Summary',
      channelDescription: 'Daily caffeine intake summary notifications',
      importance: Importance.defaultImportance,
    );

    const iosDetails = DarwinNotificationDetails();
    const notificationDetails = NotificationDetails(android: androidDetails, iOS: iosDetails);

    await _notifications.show(
      2,
      'Daily Caffeine Summary',
      message,
      notificationDetails,
    );
  }

  Future<void> scheduleEveningReminder() async {
    final prefs = await SharedPreferences.getInstance();
    final enableEveningReminder = prefs.getBool('enable_evening_reminder') ?? true;

    if (enableEveningReminder) {
      final now = DateTime.now();
      if (now.hour >= 18) {
        await showEveningReminder();
      }
    }
  }

  Future<void> scheduleDailySummary() async {
    final prefs = await SharedPreferences.getInstance();
    final enableDailySummary = prefs.getBool('enable_daily_summary') ?? true;

    if (enableDailySummary) {
      final now = DateTime.now();
      if (now.hour >= 21) {
        final totalMg = prefs.getInt('today_total_caffeine') ?? 0;
        final limitMg = prefs.getInt('daily_limit_mg') ?? 400;
        await showDailySummary(totalMg, limitMg);
      }
    }
  }

  Future<void> cancelAll() async {
    await _notifications.cancelAll();
  }

  Future<void> disableNotifications() async {
    await cancelAll();
    stopAppLifecycleMonitoring();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notification_permission_granted', false);
    await prefs.setBool('enable_limit_alert', false);
    await prefs.setBool('enable_evening_reminder', false);
    await prefs.setBool('enable_daily_summary', false);
    await prefs.setBool('enable_app_open_alert', false);
  }

  Future<void> enableNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notification_permission_granted', true);
    await prefs.setBool('enable_limit_alert', true);
    await prefs.setBool('enable_evening_reminder', true);
    await prefs.setBool('enable_daily_summary', true);
    await prefs.setBool('enable_app_open_alert', true);

    startAppLifecycleMonitoring();
  }

  Future<void> showAppOpenAlert() async {
    final prefs = await SharedPreferences.getInstance();
    final enableAppOpenAlert = prefs.getBool('enable_app_open_alert') ?? true;

    if (!enableAppOpenAlert) return;

    final lastShownTime = prefs.getInt('last_app_open_alert_time') ?? 0;
    final currentTime = DateTime.now().millisecondsSinceEpoch;

    // Only show once per hour to avoid spam
    if (currentTime - lastShownTime < 3600000) return;

    const androidDetails = AndroidNotificationDetails(
      'app_open_alert',
      'App Open Alert',
      channelDescription: 'Notifications when potentially high-caffeine apps are opened',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails();
    const notificationDetails = NotificationDetails(android: androidDetails, iOS: iosDetails);

    await _notifications.show(
      3,
      'Caffeine Alert',
      'You opened a coffee/energy app. Consider logging your caffeine intake!',
      notificationDetails,
    );

    await prefs.setInt('last_app_open_alert_time', currentTime);
  }

  Future<void> showCaffeineReminderAlert() async {
    final prefs = await SharedPreferences.getInstance();
    final enableCaffeineReminder = prefs.getBool('enable_caffeine_reminder') ?? true;

    if (!enableCaffeineReminder) return;

    const androidDetails = AndroidNotificationDetails(
      'caffeine_reminder',
      'Caffeine Reminder',
      channelDescription: 'General caffeine intake reminders',
      importance: Importance.defaultImportance,
    );

    const iosDetails = DarwinNotificationDetails();
    const notificationDetails = NotificationDetails(android: androidDetails, iOS: iosDetails);

    await _notifications.show(
      4,
      'Caffeine Tracker',
      'Don\'t forget to log your caffeine intake today!',
      notificationDetails,
    );
  }

  Timer? _appLifecycleTimer;

  void startAppLifecycleMonitoring() {
    // Start a periodic timer to check for app usage patterns
    _appLifecycleTimer = Timer.periodic(const Duration(minutes: 30), (timer) async {
      final prefs = await SharedPreferences.getInstance();
      final lastOpenTime = prefs.getInt('last_app_open_time') ?? 0;
      final currentTime = DateTime.now().millisecondsSinceEpoch;

      // If it's been more than 3 hours since last check, show reminder
      if (currentTime - lastOpenTime > 10800000) {
        await showCaffeineReminderAlert();
        await prefs.setInt('last_app_open_time', currentTime);
      }
    });
  }

  void stopAppLifecycleMonitoring() {
    _appLifecycleTimer?.cancel();
    _appLifecycleTimer = null;
  }

  Future<void> onAppResumed() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('last_app_open_time', DateTime.now().millisecondsSinceEpoch);

    // Check if it's during caffeine-sensitive hours
    final hour = DateTime.now().hour;
    if (hour >= 18) {
      await showEveningReminder();
    }
  }

  // ===== SUPPORTIVE FUNCTIONS ==========================================================================================

  Future<void> _updateSettingsPermission(bool isGranted) async {
    print('[NotificationService] Updating settings database with permission: $isGranted');
    // Import Settings model to avoid circular dependency by using dynamic import
    final db = await _getDatabase();
    final List<Map<String, dynamic>> maps = await db.query(
      'settings',
      where: 'id = ? AND deleted = ?',
      whereArgs: ['user_settings', 0],
      limit: 1,
    );

    print('[NotificationService] Found ${maps.length} settings records');

    if (maps.isNotEmpty) {
      print('[NotificationService] Current notificationPermissionGranted value: ${maps.first['notificationPermissionGranted']}');
      // Update existing settings
      final rowsUpdated = await db.update(
        'settings',
        {
          'notificationPermissionGranted': isGranted ? 1 : 0,
          'updatedAt': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: ['user_settings'],
      );
      print('[NotificationService] Updated $rowsUpdated rows in settings table');
    } else {
      print('[NotificationService] No settings record found to update');
    }
  }

  Future<dynamic> _getDatabase() async {
    // Access database helper without circular import
    final databaseFactoryPath = await getDatabasesPath();
    final path = '$databaseFactoryPath/caffeine_tracker.db';
    return await openDatabase(path);
  }
}