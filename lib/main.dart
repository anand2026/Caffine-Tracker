import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app_settings/app_settings.dart';
import 'app/theme.dart';
import 'features/dashboard/presentation/main_navigation.dart';
import 'features/dashboard/models/drink_database.dart';
import 'features/notifications/services/notification_service.dart';
import 'features/settings/providers/settings_provider.dart';
import 'features/settings/models/settings.dart' as model;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize drink database
  await DrinkDatabase.initialize();

  // Initialize notification service
  final notificationService = NotificationService();

  try {
    print('[main] Initializing notification service...');
    await notificationService.initialize();
    print('[main] Notification service initialized successfully');

    // Check and request exact alarm permission if needed (Android 14+)
    final canScheduleExact = await notificationService.canScheduleExactAlarms();
    if (!canScheduleExact) {
      print('[main] Exact alarm permission not granted - notifications may not work on Android 14+');
      // The permission request will be handled by the UI when user enables notifications
    }

    // Schedule daily reminder on app start
    print('[main] Scheduling daily reminder...');
    await notificationService.scheduleEveningReminder();
    print('[main] Daily reminder scheduled successfully');
  } catch (e, stackTrace) {
    print('[main] ERROR initializing notifications: $e');
    print('[main] Stack trace: $stackTrace');
  }

  runApp(const ProviderScope(child: CaffeineTrackerApp()));
}

class CaffeineTrackerApp extends ConsumerStatefulWidget {
  const CaffeineTrackerApp({super.key});

  @override
  ConsumerState<CaffeineTrackerApp> createState() => _CaffeineTrackerAppState();
}

class _CaffeineTrackerAppState extends ConsumerState<CaffeineTrackerApp> with WidgetsBindingObserver {
  final NotificationService _notificationService = NotificationService();
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  bool _hasCheckedPermission = false;
  bool _isPermissionDialogShowing = false;
  Function()? _updateDialogState;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _notificationService.startAppLifecycleMonitoring();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Check permission only once after the widget tree is fully built
    if (!_hasCheckedPermission) {
      _hasCheckedPermission = true;
      _checkNotificationPermissionOnLaunch();
    }
  }

  Future<void> _checkNotificationPermissionOnLaunch() async {
    // Use addPostFrameCallback to ensure UI is fully rendered
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final shouldShow = await _notificationService.shouldShowPermissionDialog();
      if (shouldShow && mounted) {
        _showNotificationPermissionDialog();
      }
    });
  }

  void _showNotificationPermissionDialog() {
    final dialogContext = _navigatorKey.currentContext;
    if (!mounted || dialogContext == null || !dialogContext.mounted || _isPermissionDialogShowing) return;
    _isPermissionDialogShowing = true;

    showDialog(
      context: dialogContext,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          // Store the setState function to update dialog from outside
          _updateDialogState = () => setState(() {});

          return AlertDialog(
            title: const Text('🔔 Enable Notifications'),
            content: const Text(
              'Get helpful reminders and alerts for your caffeine intake:\n\n'
              '• Limit warnings when nearing your daily goal\n'
              '• Evening reminders to avoid late caffeine\n'
              '• Daily summaries of your intake\n'
              '• Smart app-based alerts\n\n'
              'You can change this anytime in Settings.',
            ),
            actions: [
              TextButton(
                onPressed: () async {
                  Navigator.of(context).pop();
                  _isPermissionDialogShowing = false;
                  // Mark as requested but denied
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setBool('notification_permission_requested', true);
                  await prefs.setBool('notification_permission_granted', false);
                },
                child: const Text('Not Now'),
              ),
              ElevatedButton(
                onPressed: () async {
                  // Open system settings directly for notification permission
                  // Don't close dialog - let it close when permission is granted
                  await AppSettings.openAppSettings(type: AppSettingsType.notification);

                  // Also request exact alarm permission for Android 14+
                  // This will be handled when the user returns to the app
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Enable'),
              ),
            ],
          );
        },
      ),
    ).then((_) {
      // Dialog was dismissed
      _isPermissionDialogShowing = false;
      _updateDialogState = null;
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _notificationService.stopAppLifecycleMonitoring();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.resumed) {
      _notificationService.onAppResumed();

      // Check if permission was granted and update dialog if showing
      if (_isPermissionDialogShowing && _updateDialogState != null) {
        // Check the actual system permission status
        final isGranted = await _notificationService.checkAndUpdatePermissionStatus();
        if (isGranted) {
          // Permission was granted, close the dialog
          final navigator = _navigatorKey.currentState;
          if (mounted && _isPermissionDialogShowing && navigator != null && navigator.canPop()) {
            navigator.pop();
            _isPermissionDialogShowing = false;

            // Mark as requested and granted
            final prefs = await SharedPreferences.getInstance();
            await prefs.setBool('notification_permission_requested', true);
            await prefs.setBool('notification_permission_granted', true);

            // Check if exact alarm permission is also granted (Android 14+)
            final canScheduleExact = await _notificationService.canScheduleExactAlarms();
            if (!canScheduleExact) {
              // Request exact alarm permission for scheduled notifications
              await _notificationService.requestExactAlarmPermission();
            }
          }
        } else {
          // Update the dialog state
          if (mounted) _updateDialogState?.call();
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeProvider);

    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'Caffeine Tracker',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode == model.ThemeMode.light
          ? ThemeMode.light
          : themeMode == model.ThemeMode.dark
              ? ThemeMode.dark
              : ThemeMode.system,
      home: const MainNavigation(),
    );
  }
}
