import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/theme.dart';
import '../services/dashboard_service.dart';
import 'dashboard_page.dart';
import 'statistics_page.dart';
import '../../history/presentation/history_page_stub.dart';
import '../../settings/presentation/riverpod_settings_screen.dart';
import '../../settings/providers/settings_provider.dart';

class MainNavigation extends ConsumerStatefulWidget {
  const MainNavigation({super.key});

  @override
  ConsumerState<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends ConsumerState<MainNavigation> {
  int _currentIndex = 0;
  final DashboardService _dashboardService = DashboardService();

  @override
  void initState() {
    super.initState();
    // Request notification permission when app opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _requestNotificationPermissionOnStartup();
    });
  }

  Future<void> _requestNotificationPermissionOnStartup() async {
    try {
      final settingsAsync = ref.read(settingsProvider);
      final settings = settingsAsync.valueOrNull;

      // Only request permission if not already granted
      if (settings?.notificationPermissionGranted != true) {
        await ref.read(settingsProvider.notifier).requestNotificationPermission();
      }
    } catch (e) {
      // Silently handle errors - user can grant permission later in settings
      debugPrint('Failed to request notification permission on startup: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    // Watch settings to ensure UI updates when settings change
    ref.watch(settingsProvider);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark ? AppTheme.cardDark : AppTheme.cardWhite;
    final unselectedColor = isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondary;

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          DashboardPage(dashboardService: _dashboardService),
          HistoryPage(dashboardService: _dashboardService),
          StatisticsPage(dashboardService: _dashboardService),
          const RiverpodSettingsScreen(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: backgroundColor,
          boxShadow: [
            BoxShadow(
              color: isDark
                ? Colors.black.withValues(alpha: 0.3)
                : Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        backgroundColor: backgroundColor,
        selectedItemColor: AppTheme.primaryGreen,
        unselectedItemColor: unselectedColor,
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.normal,
          fontSize: 12,
        ),
        elevation: 0,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_outlined),
            activeIcon: Icon(Icons.history),
            label: 'History',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart_outlined),
            activeIcon: Icon(Icons.bar_chart),
            label: 'Statistics',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            activeIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
        ),
      ),
    );
  }
}