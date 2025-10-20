import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io';
import '../../../app/theme.dart';
import '../models/settings.dart' as model;
import '../providers/settings_provider.dart';
import '../../notifications/services/notification_service.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsProvider);

    return Scaffold(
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
              _buildNotificationToggleSection(context, ref, settings),
              const SizedBox(height: 32),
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

  Widget _buildNotificationToggleSection(BuildContext context, WidgetRef ref, model.Settings settings) {
    final isEnabled = settings.notificationPermissionGranted ?? false;

    return Card(
      elevation: 4,
      color: isEnabled
        ? AppTheme.primaryGreen.withValues(alpha: 0.1)
        : null,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isEnabled ? Icons.notifications_active : Icons.notifications_off,
                  color: isEnabled ? AppTheme.primaryGreen : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                  size: 28,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Notifications',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: isEnabled ? AppTheme.primaryGreen : null,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isEnabled
                          ? 'Receiving caffeine alerts and reminders'
                          : 'Enable to get helpful caffeine reminders',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: isEnabled ? AppTheme.primaryGreen : null,
                        ),
                      ),
                    ],
                  ),
                ),
                Transform.scale(
                  scale: 1.3,
                  child: Switch(
                    value: isEnabled,
                    onChanged: (value) async {
                      if (value) {
                        // Request permission
                        final granted = await ref.read(settingsProvider.notifier).requestNotificationPermission();
                        if (granted && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Notifications enabled successfully!'),
                              backgroundColor: AppTheme.safeGreen,
                            ),
                          );
                        } else if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Permission denied. You can enable notifications in device settings.'),
                              backgroundColor: AppTheme.dangerRed,
                            ),
                          );
                        }
                      } else {
                        // Show dialog asking if they want to disable
                        _showDisableNotificationsDialog(context, ref);
                      }
                    },
                    activeColor: AppTheme.primaryGreen,
                  ),
                ),
              ],
            ),
            if (!isEnabled) ...[
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 12),
              Text(
                '🔔 Benefits of enabling notifications:',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              _buildBenefitItem(context, '⚠️ Get warned when nearing your caffeine limit'),
              _buildBenefitItem(context, '🌙 Evening reminders to avoid late caffeine'),
              _buildBenefitItem(context, '📊 Daily summaries of your intake'),
              _buildBenefitItem(context, '📱 Smart alerts when opening coffee apps'),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBenefitItem(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodySmall,
      ),
    );
  }

  Future<void> _showDisableNotificationsDialog(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Disable Notifications?'),
        content: const Text(
          'You won\'t receive caffeine limit alerts, evening reminders, or daily summaries.\n\n'
          'You can re-enable notifications anytime.',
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
              foregroundColor: Colors.white,
            ),
            child: const Text('Disable'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      // Disable notifications through service
      final notificationService = NotificationService();
      await notificationService.disableNotifications();

      // Update settings to mark notifications as disabled
      final currentSettings = await ref.read(settingsProvider.future);
      final updatedSettings = currentSettings.copyWith(
        notificationPermissionGranted: false,
        enableLimitAlert: false,
        enableEveningReminder: false,
        enableDailySummary: false,
        enableAppOpenAlert: false,
        updatedAt: DateTime.now().toIso8601String(),
      );
      await updatedSettings.save();

      // Refresh the provider
      ref.invalidate(settingsProvider);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Notifications disabled'),
            backgroundColor: AppTheme.warningYellow,
          ),
        );
      }
    }
  }

  Widget _buildDailyLimitSection(BuildContext context, WidgetRef ref, model.Settings settings) {
    final currentLimit = settings.dailyLimitMg ?? 400;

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
                color: _getLimitZoneColor(currentLimit).withOpacity(0.1),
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
                ref.read(settingsProvider.notifier).updateDailyLimit(value.round());
                HapticFeedback.selectionClick();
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

            // Notification Permission Section
            if (settings.notificationPermissionGranted != true) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.warningYellow.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.warningYellow),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '🔔 Enable Notifications',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.warningYellow,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Grant notification permission to receive caffeine alerts and reminders.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          final result = await ref.read(settingsProvider.notifier).requestNotificationPermission();
                          if (result) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Notifications enabled successfully!'),
                                backgroundColor: AppTheme.safeGreen,
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Notification permission denied'),
                                backgroundColor: AppTheme.dangerRed,
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryGreen,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Enable Notifications'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],

            _buildNotificationToggle(
              context: context,
              title: 'Alert me when nearing limit',
              subtitle: 'Sends a warning when 90% of your limit is reached.',
              example: 'Example: "You\'ve consumed 360 mg out of 400 mg."',
              value: settings.enableLimitAlert ?? true,
              onChanged: (value) => ref.read(settingsProvider.notifier).updateNotificationSetting('limitAlert', value),
              enabled: settings.notificationPermissionGranted == true,
            ),
            const Divider(height: 32),
            _buildNotificationToggleWithTime(
              context: context,
              ref: ref,
              settings: settings,
              title: 'Evening reminder',
              subtitle: 'Suggests avoiding caffeine later in the day to improve sleep.',
              example: 'Example: "Avoid caffeine now for better rest!"',
              value: settings.enableEveningReminder ?? true,
              onChanged: (value) => ref.read(settingsProvider.notifier).updateNotificationSetting('eveningReminder', value),
              enabled: settings.notificationPermissionGranted == true,
              time: settings.eveningReminderTime ?? '18:00',
              onTimeChanged: (time) => ref.read(settingsProvider.notifier).updateNotificationTime('eveningReminder', time),
            ),
            const Divider(height: 32),
            _buildNotificationToggleWithTime(
              context: context,
              ref: ref,
              settings: settings,
              title: 'Daily summary',
              subtitle: 'Shows your daily intake and health status summary.',
              example: 'Example: "Today\'s total: 280 mg — Great job staying balanced!"',
              value: settings.enableDailySummary ?? true,
              onChanged: (value) => ref.read(settingsProvider.notifier).updateNotificationSetting('dailySummary', value),
              enabled: settings.notificationPermissionGranted == true,
              time: settings.dailySummaryTime ?? '21:00',
              onTimeChanged: (time) => ref.read(settingsProvider.notifier).updateNotificationTime('dailySummary', time),
            ),
            const Divider(height: 32),
            _buildNotificationToggle(
              context: context,
              title: 'App open reminders',
              subtitle: 'Alerts when opening coffee/energy apps to log intake.',
              example: 'Example: "Consider logging your caffeine intake!"',
              value: settings.enableAppOpenAlert ?? true,
              onChanged: (value) => ref.read(settingsProvider.notifier).updateNotificationSetting('appOpenAlert', value),
              enabled: settings.notificationPermissionGranted == true,
            ),

            // Test Notification Button
            if (settings.notificationPermissionGranted == true) ...[
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  onPressed: () async {
                    try {
                      await ref.read(settingsProvider.notifier).showTestNotification();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Test notification sent!'),
                          backgroundColor: AppTheme.primaryGreen,
                        ),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Failed to send test notification'),
                          backgroundColor: AppTheme.dangerRed,
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.send),
                  label: const Text('Send Test Notification'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.primaryGreen,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationToggle({
    required BuildContext context,
    required String title,
    required String subtitle,
    required String example,
    required bool value,
    required ValueChanged<bool> onChanged,
    bool enabled = true,
  }) {
    return Opacity(
      opacity: enabled ? 1.0 : 0.5,
      child: Column(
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
                        color: enabled ? null : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: enabled ? null : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: enabled ? value : false,
                onChanged: enabled ? onChanged : null,
                activeColor: AppTheme.primaryGreen,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.5),
              ),
            ),
            child: Text(
              example,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontStyle: FontStyle.italic,
                color: enabled ? null : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
              ),
            ),
          ),
        ],
      ),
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
    bool enabled = true,
  }) {
    return Opacity(
      opacity: enabled ? 1.0 : 0.5,
      child: Column(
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
                        color: enabled ? null : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: enabled ? null : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: enabled ? value : false,
                onChanged: enabled ? onChanged : null,
                activeColor: AppTheme.primaryGreen,
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (enabled && value) ...[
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
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.5),
              ),
            ),
            child: Text(
              example,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontStyle: FontStyle.italic,
                color: enabled ? null : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
              ),
            ),
          ),
        ],
      ),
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
              context: context,
              title: 'Light Mode ☀️',
              subtitle: 'Clean and bright',
              value: model.ThemeMode.light,
              groupValue: settings.themeMode ?? model.ThemeMode.auto,
              onChanged: (value) => ref.read(settingsProvider.notifier).updateThemeMode(value!),
            ),
            _buildThemeOption(
              context: context,
              title: 'Dark Mode 🌙',
              subtitle: 'Minimal and battery-friendly',
              value: model.ThemeMode.dark,
              groupValue: settings.themeMode ?? model.ThemeMode.auto,
              onChanged: (value) => ref.read(settingsProvider.notifier).updateThemeMode(value!),
            ),
            _buildThemeOption(
              context: context,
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

  Widget _buildThemeOption({
    required BuildContext context,
    required String title,
    required String subtitle,
    required model.ThemeMode value,
    required model.ThemeMode groupValue,
    required ValueChanged<model.ThemeMode?> onChanged,
  }) {
    final isSelected = value == groupValue;
    return RadioListTile<model.ThemeMode>(
      value: value,
      groupValue: groupValue,
      onChanged: onChanged,
      activeColor: AppTheme.primaryGreen,
      contentPadding: EdgeInsets.zero,
      title: Text(
        title,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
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
              context: context,
              icon: Icons.download,
              title: '📤 Export Data',
              subtitle: 'Export your data in CSV or JSON format.',
              onTap: () => _showExportDialog(context, ref),
            ),
            const SizedBox(height: 16),
            _buildDataAction(
              context: context,
              icon: Icons.delete_forever,
              title: '🗑️ Reset All Logs',
              subtitle: 'Clears all caffeine logs and statistics.',
              onTap: () => _showResetConfirmation(context, ref),
              isDestructive: true,
            ),
            const SizedBox(height: 16),
            _buildDataAction(
              context: context,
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

  Widget _buildDataAction({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(
            color: isDestructive
              ? AppTheme.dangerRed.withValues(alpha: 0.3)
              : Theme.of(context).colorScheme.outline.withValues(alpha: 0.5),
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
              color: AppTheme.getTextSecondary(context),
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
                    context: context,
                    label: 'CSV Format',
                    onTap: () => Navigator.of(context).pop('csv'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildFormatButton(
                    context: context,
                    label: 'JSON Format',
                    onTap: () => Navigator.of(context).pop('json'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildFormatButton(
                    context: context,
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

  Widget _buildFormatButton({
    required BuildContext context,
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