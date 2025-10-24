import 'dart:io';
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:app_settings/app_settings.dart';
import 'package:share_plus/share_plus.dart';
import '../../../app/theme.dart';
import '../models/settings.dart' as model;
import '../providers/settings_provider.dart';
import '../../notifications/services/notification_service.dart';

class RiverpodSettingsScreen extends ConsumerStatefulWidget {
  const RiverpodSettingsScreen({super.key});

  @override
  ConsumerState<RiverpodSettingsScreen> createState() => _RiverpodSettingsScreenState();
}

class _RiverpodSettingsScreenState extends ConsumerState<RiverpodSettingsScreen> with WidgetsBindingObserver {
  final NotificationService _notificationService = NotificationService();
  Timer? _permissionCheckTimer;
  bool _lastKnownPermissionStatus = false;

  // Local state for smooth slider updates - only saves to DB when dragging ends
  int? _localDailyLimit;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializePermissionStatus();
    _startPermissionMonitoring();
  }

  Future<void> _initializePermissionStatus() async {
    _lastKnownPermissionStatus = await _notificationService.isNotificationPermissionGranted();
    print('[SettingsScreen] Initial permission status: $_lastKnownPermissionStatus');
  }

  @override
  void dispose() {
    _stopPermissionMonitoring();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _startPermissionMonitoring() {
    print('[SettingsScreen] Starting permission monitoring...');
    // Check permission status every 500ms for instant UI updates
    _permissionCheckTimer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      _checkPermissionStatus();
    });
  }

  Future<void> _checkPermissionStatus({bool forceUpdate = false}) async {
    final currentStatus = await _notificationService.checkAndUpdatePermissionStatus();
    if (currentStatus != _lastKnownPermissionStatus || forceUpdate) {
      if (currentStatus != _lastKnownPermissionStatus) {
        print('[SettingsScreen] Permission status changed: $_lastKnownPermissionStatus -> $currentStatus');
      }
      _lastKnownPermissionStatus = currentStatus;
      if (mounted) {
        print('[SettingsScreen] Invalidating settings provider due to permission change...');
        ref.invalidate(settingsProvider);
      }
    }
  }

  void _stopPermissionMonitoring() {
    print('[SettingsScreen] Stopping permission monitoring...');
    _permissionCheckTimer?.cancel();
    _permissionCheckTimer = null;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.resumed) {
      print('[SettingsScreen] App resumed, checking permission status immediately...');
      // Immediately check and force update when app resumes from settings
      await _checkPermissionStatus(forceUpdate: true);
    } else if (state == AppLifecycleState.paused) {
      print('[SettingsScreen] App paused');
    }
  }

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(settingsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Settings ⚙️'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: settingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Failed to load settings: $error'),
              ElevatedButton(
                onPressed: () => ref.refresh(settingsProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (settings) => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Adjust your preferences and stay in control',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              _buildDailyLimitSection(context, ref, settings),
              const SizedBox(height: 32),
              _buildNotificationsSection(context, ref, settings),
              const SizedBox(height: 32),
              _buildThemeSection(context, ref, settings),
              const SizedBox(height: 32),
              _buildDataManagementSection(context, ref),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDailyLimitSection(BuildContext context, WidgetRef ref, model.Settings settings) {
    // Use local state for smooth updates, fallback to settings value
    _localDailyLimit ??= settings.dailyLimitMg ?? 400;
    final currentLimit = _localDailyLimit!;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.local_cafe, color: AppTheme.primaryGreen),
                const SizedBox(width: 8),
                Text(
                  'Daily Caffeine Limit',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Set your daily caffeine limit',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _getLimitZoneColor(currentLimit).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _getLimitZoneColor(currentLimit)),
              ),
              child: Column(
                children: [
                  Text(
                    'Your current limit: $currentLimit mg',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: _getLimitZoneColor(currentLimit),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _getLimitZoneMessage(currentLimit),
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Slider(
              value: currentLimit.toDouble(),
              min: 100,
              max: 600,
              divisions: 50,
              activeColor: _getLimitZoneColor(currentLimit),
              onChanged: (value) {
                setState(() {
                  _localDailyLimit = value.round();
                });
                HapticFeedback.selectionClick();
              },
              onChangeEnd: (value) {
                ref.read(settingsProvider.notifier).updateDailyLimit(value.round());
              },
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('100 mg', style: Theme.of(context).textTheme.bodySmall),
                Text('600 mg', style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationsSection(BuildContext context, WidgetRef ref, model.Settings settings) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.notifications, color: AppTheme.primaryGreen),
                const SizedBox(width: 8),
                Text(
                  'Notifications',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildNotificationToggle(
              context,
              ref,
              title: 'Alert me when nearing limit',
              subtitle: 'Sends a warning when 80% of your limit is reached.',
              example: 'Example: "You\'ve consumed 320 mg out of 400 mg (80%)"',
              value: settings.enableLimitAlert ?? true,
              onChanged: (value) => ref.read(settingsProvider.notifier).updateNotificationSetting('limitAlert', value),
            ),
            const Divider(height: 32),
            _buildCustomNotificationScheduler(context, ref, settings),
            const Divider(height: 32),
            _buildNotificationPermissionSection(context, ref, settings),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationToggle(
    BuildContext context,
    WidgetRef ref, {
    required String title,
    required String subtitle,
    required String example,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              activeColor: AppTheme.primaryGreen,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDark ? AppTheme.cardDark : AppTheme.backgroundWhite,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: isDark ? AppTheme.dividerDark : AppTheme.dividerGray),
          ),
          child: Text(
            example,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNotificationToggleWithTime({
    required BuildContext context,
    required WidgetRef ref,
    required model.Settings settings,
    required String title,
    required String subtitle,
    required String example,
    required bool value,
    required ValueChanged<bool> onChanged,
    required String time,
    required ValueChanged<String> onTimeChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              activeColor: AppTheme.primaryGreen,
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (value) ...[
          InkWell(
            onTap: () async {
              final timeParts = time.split(':');
              final initialTime = TimeOfDay(
                hour: int.parse(timeParts[0]),
                minute: int.parse(timeParts[1]),
              );

              final pickedTime = await showTimePicker(
                context: context,
                initialTime: initialTime,
              );

              if (pickedTime != null) {
                final formattedTime = '${pickedTime.hour.toString().padLeft(2, '0')}:${pickedTime.minute.toString().padLeft(2, '0')}';
                onTimeChanged(formattedTime);
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppTheme.primaryGreen.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppTheme.primaryGreen),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.access_time,
                    color: AppTheme.primaryGreen,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Scheduled at: ${_formatTime(time)}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.primaryGreen,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.edit,
                    color: AppTheme.primaryGreen,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        Builder(
          builder: (context) {
            final isDark = Theme.of(context).brightness == Brightness.dark;
            return Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? AppTheme.cardDark : AppTheme.backgroundWhite,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: isDark ? AppTheme.dividerDark : AppTheme.dividerGray),
              ),
              child: Text(
                example,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontStyle: FontStyle.italic,
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  String _formatTime(String time) {
    final parts = time.split(':');
    final hour = int.parse(parts[0]);
    final minute = parts[1];

    if (hour == 0) {
      return '12:$minute AM';
    } else if (hour < 12) {
      return '$hour:$minute AM';
    } else if (hour == 12) {
      return '12:$minute PM';
    } else {
      return '${hour - 12}:$minute PM';
    }
  }

  Widget _buildCustomNotificationScheduler(BuildContext context, WidgetRef ref, model.Settings settings) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Schedule Your Reminder',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Set a custom time for your daily caffeine reminder',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        InkWell(
          onTap: () async {
            final currentTime = settings.eveningReminderTime ?? '18:00';
            final timeParts = currentTime.split(':');
            final initialTime = TimeOfDay(
              hour: int.parse(timeParts[0]),
              minute: int.parse(timeParts[1]),
            );

            final pickedTime = await showTimePicker(
              context: context,
              initialTime: initialTime,
              helpText: 'Schedule Your Reminder',
            );

            if (pickedTime != null) {
              final formattedTime = '${pickedTime.hour.toString().padLeft(2, '0')}:${pickedTime.minute.toString().padLeft(2, '0')}';
              await ref.read(settingsProvider.notifier).updateNotificationTime('eveningReminder', formattedTime);
              await ref.read(settingsProvider.notifier).updateNotificationSetting('eveningReminder', true);
            }
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppTheme.cardDark : AppTheme.backgroundWhite,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark ? AppTheme.dividerDark : AppTheme.dividerGray,
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryGreen.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.notifications_active,
                    color: AppTheme.primaryGreen,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Daily Reminder',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        settings.eveningReminderTime != null
                            ? 'Scheduled at ${_formatTime(settings.eveningReminderTime!)}'
                            : 'Tap to schedule',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.primaryGreen,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: isDark ? Colors.white60 : AppTheme.getTextSecondary(context),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNotificationPermissionSection(BuildContext context, WidgetRef ref, model.Settings settings) {
    final hasPermission = settings.notificationPermissionGranted ?? false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Notification Permission',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    hasPermission
                        ? 'Notifications are enabled for this app'
                        : 'Grant permission to receive notifications',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            Icon(
              hasPermission ? Icons.check_circle : Icons.notifications_off,
              color: hasPermission ? AppTheme.safeGreen : AppTheme.dangerRed,
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (!hasPermission)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                await AppSettings.openAppSettings(type: AppSettingsType.notification);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryGreen,
                foregroundColor: Colors.white,
              ),
              child: const Text('Open Settings to Grant Permission'),
            ),
          ),
        if (kDebugMode) ...[
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () async {
                try {
                  await ref.read(settingsProvider.notifier).showTestNotification();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Test notification sent!'),
                      backgroundColor: AppTheme.safeGreen,
                    ),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to send test notification: $e'),
                      backgroundColor: AppTheme.dangerRed,
                    ),
                  );
                }
              },
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppTheme.primaryGreen),
                foregroundColor: AppTheme.primaryGreen,
              ),
              child: const Text('🧪 Send Test Notification'),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () async {
                await NotificationService().scheduleTestNotification();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Test notification scheduled for 10 seconds from now!'),
                      duration: Duration(seconds: 3),
                    ),
                  );
                }
              },
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppTheme.warningYellow),
                foregroundColor: AppTheme.warningYellow,
              ),
              child: const Text('⏰ Test Scheduled Notification (10s)'),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () async {
                final pending = await NotificationService().getPendingNotifications();
                if (context.mounted) {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Pending Notifications'),
                      content: pending.isEmpty
                          ? const Text('No pending scheduled notifications')
                          : Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: pending.map((notif) {
                                return Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 4),
                                  child: Text(
                                    'ID: ${notif.id}\n'
                                    'Title: ${notif.title}\n'
                                    'Body: ${notif.body}',
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                );
                              }).toList(),
                            ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Close'),
                        ),
                      ],
                    ),
                  );
                }
              },
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppTheme.primaryTeal),
                foregroundColor: AppTheme.primaryTeal,
              ),
              child: const Text('📋 View Pending Notifications'),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildThemeSection(BuildContext context, WidgetRef ref, model.Settings settings) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.palette, color: AppTheme.primaryGreen),
                const SizedBox(width: 8),
                Text(
                  'App Theme',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Choose how the app looks and feels',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            _buildThemeOption(
              context,
              ref,
              title: 'Light Mode ☀️',
              subtitle: 'Clean and bright',
              value: model.ThemeMode.light,
              groupValue: settings.themeMode ?? model.ThemeMode.auto,
              onChanged: (value) => ref.read(settingsProvider.notifier).updateThemeMode(value!),
            ),
            _buildThemeOption(
              context,
              ref,
              title: 'Dark Mode 🌙',
              subtitle: 'Minimal and battery-friendly',
              value: model.ThemeMode.dark,
              groupValue: settings.themeMode ?? model.ThemeMode.auto,
              onChanged: (value) => ref.read(settingsProvider.notifier).updateThemeMode(value!),
            ),
            _buildThemeOption(
              context,
              ref,
              title: 'Auto Mode 🌓',
              subtitle: 'Matches system theme',
              value: model.ThemeMode.auto,
              groupValue: settings.themeMode ?? model.ThemeMode.auto,
              onChanged: (value) => ref.read(settingsProvider.notifier).updateThemeMode(value!),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeOption(
    BuildContext context,
    WidgetRef ref, {
    required String title,
    required String subtitle,
    required model.ThemeMode value,
    required model.ThemeMode groupValue,
    required ValueChanged<model.ThemeMode?> onChanged,
  }) {
    return RadioListTile<model.ThemeMode>(
      title: Text(title),
      subtitle: Text(subtitle),
      value: value,
      groupValue: groupValue,
      onChanged: onChanged,
      activeColor: AppTheme.primaryGreen,
      contentPadding: EdgeInsets.zero,
    );
  }

  Widget _buildDataManagementSection(BuildContext context, WidgetRef ref) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.storage, color: AppTheme.primaryGreen),
                const SizedBox(width: 8),
                Text(
                  'Data Management',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildDataAction(
              context,
              icon: Icons.download,
              title: '📤 Export Data',
              subtitle: 'Export your data in CSV or JSON format.',
              onTap: () => _showExportDialog(context, ref),
            ),
            const SizedBox(height: 16),
            _buildDataAction(
              context,
              icon: Icons.delete_forever,
              title: '🗑️ Reset All Logs',
              subtitle: 'Clears all caffeine logs and statistics.',
              onTap: () => _showResetConfirmation(context, ref),
              isDestructive: true,
            ),
            const SizedBox(height: 16),
            _buildDataAction(
              context,
              icon: Icons.privacy_tip,
              title: '🔒 Privacy Policy',
              subtitle: 'View our privacy policy and data handling practices.',
              onTap: () => _showPrivacyPolicy(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataAction(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(
            color: isDestructive
              ? AppTheme.dangerRed.withValues(alpha: 0.3)
              : isDark ? AppTheme.dividerDark : AppTheme.dividerGray,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isDestructive ? AppTheme.dangerRed : AppTheme.primaryGreen,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isDestructive ? AppTheme.dangerRed : null,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: isDark ? Colors.white60 : AppTheme.getTextSecondary(context),
            ),
          ],
        ),
      ),
    );
  }

  Color _getLimitZoneColor(int limitMg) {
    if (limitMg < 300) return AppTheme.safeGreen;
    if (limitMg <= 400) return AppTheme.warningYellow;
    return AppTheme.dangerRed;
  }

  String _getLimitZoneMessage(int limitMg) {
    if (limitMg < 300) return '🟢 Safe Zone';
    if (limitMg <= 400) return '🟡 Moderate Zone';
    return '🔴 High Zone';
  }

  Future<void> _showExportDialog(BuildContext context, WidgetRef ref) async {
    final format = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Export Data',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryGreen,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Choose export format:',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  child: _buildFormatButton(
                    context,
                    label: 'CSV Format',
                    onTap: () => Navigator.of(context).pop('csv'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildFormatButton(
                    context,
                    label: 'JSON Format',
                    onTap: () => Navigator.of(context).pop('json'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildFormatButton(
                    context,
                    label: 'Cancel',
                    onTap: () => Navigator.of(context).pop(),
                    isCancel: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );

    if (format != null && context.mounted) {
      await _exportAndShare(context, ref, format);
    }
  }

  Widget _buildFormatButton(
    BuildContext context, {
    required String label,
    required VoidCallback onTap,
    bool isCancel = false,
  }) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        backgroundColor: isCancel
            ? Theme.of(context).colorScheme.surface
            : AppTheme.primaryGreen.withValues(alpha: 0.1),
        foregroundColor: isCancel
            ? Theme.of(context).colorScheme.onSurface
            : AppTheme.primaryGreen,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isCancel
                ? Theme.of(context).colorScheme.outline.withValues(alpha: 0.5)
                : AppTheme.primaryGreen,
          ),
        ),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Future<void> _exportAndShare(BuildContext context, WidgetRef ref, String format) async {
    try {
      final filePath = await ref.read(settingsProvider.notifier).exportDataToFile(format);

      if (!context.mounted) return;

      final file = File(filePath);
      final fileName = filePath.split('/').last;

      await Share.shareXFiles(
        [XFile(file.path)],
        subject: 'Caffeine Tracker Data Export',
        text: 'My caffeine tracking data in ${format.toUpperCase()} format',
      );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('Exported $fileName successfully!'),
                ),
              ],
            ),
            backgroundColor: AppTheme.primaryGreen,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (!context.mounted) return;

      if (e.toString().contains('No data to export')) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No data to export. Add some drinks first!'),
            backgroundColor: AppTheme.warningYellow,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to export: ${e.toString()}'),
            backgroundColor: AppTheme.dangerRed,
          ),
        );
      }
    }
  }

  Future<void> _showResetConfirmation(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset All Data'),
        content: const Text(
          'Are you sure you want to reset all data?\nThis action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.dangerRed,
            ),
            child: const Text('Reset', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(settingsProvider.notifier).resetAllData();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('All data cleared.'),
          backgroundColor: AppTheme.dangerRed,
        ),
      );
    }
  }

  void _showPrivacyPolicy(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('🔒 Privacy Policy'),
        content: const SingleChildScrollView(
          child: Text(
            'Caffeine Tracker Privacy Policy\n\n'
            '1. Data Storage: All your data is stored locally on your device. We do not collect, transmit, or store any personal information on external servers.\n\n'
            '2. Local Processing: All caffeine tracking, statistics, and preferences are processed entirely on your device.\n\n'
            '3. No Network Access: This app operates completely offline and does not require internet connectivity.\n\n'
            '4. Data Export: When you export your data, it remains under your control and is not shared with any third parties.\n\n'
            '5. Data Deletion: You can delete all your data at any time using the reset function in settings.\n\n'
            'Your privacy is important to us. This app is designed to keep your personal health data completely private and secure.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}