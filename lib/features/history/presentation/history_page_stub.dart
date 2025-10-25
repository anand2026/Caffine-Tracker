import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io';
import '../../../app/theme.dart';
import '../../dashboard/models/drink.dart';
import '../../dashboard/services/dashboard_service.dart';
import '../models/calendar_day.dart';
import '../models/history_insights.dart';
import '../services/history_service.dart';
import '../../settings/services/settings_service.dart';

class HistoryPage extends StatefulWidget {
  final DashboardService dashboardService;

  const HistoryPage({super.key, required this.dashboardService});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> with WidgetsBindingObserver {
  late HistoryService _historyService;
  DateTime _selectedMonth = DateTime.now();
  DateTime? _selectedDate;
  String _selectedCategory = 'All';
  int _dailyLimit = 400;

  @override
  void initState() {
    super.initState();
    _historyService = HistoryService(widget.dashboardService);
    _selectedDate = DateTime.now();
    _loadDailyLimit();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadDailyLimit();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadDailyLimit();
  }

  Future<void> _loadDailyLimit() async {
    final settingsService = SettingsService();
    final settings = await settingsService.getSettings();
    if (mounted) {
      setState(() {
        _dailyLimit = settings.dailyLimitMg ?? 400;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: _showExportDialog,
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildCalendarView()),
          if (_selectedDate != null) ...[
            SliverToBoxAdapter(child: _buildDailySummaryCard()),
            SliverToBoxAdapter(child: _buildDetailedDrinkLog()),
            SliverToBoxAdapter(child: _buildInsights()),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  Widget _buildCalendarView() {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDarkMode ? AppTheme.cardDark : AppTheme.backgroundWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDarkMode ? AppTheme.dividerDark : AppTheme.dividerGray,
        ),
      ),
      child: Column(
        children: [
          _buildCalendarHeader(),
          _buildCalendarGrid(),
        ],
      ),
    );
  }

  Widget _buildCalendarHeader() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () => _changeMonth(-1),
          ),
          Text(
            DateFormat('MMMM yyyy').format(_selectedMonth),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: AppTheme.getTextPrimary(context),
              fontWeight: FontWeight.bold,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () => _changeMonth(1),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarGrid() {
    return FutureBuilder<Map<DateTime, List<Drink>>>(
      future: _historyService.getDrinksForMonth(_selectedMonth),
      builder: (context, snapshot) {
        final drinksMap = snapshot.data ?? {};

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            children: [
              _buildWeekDayHeaders(),
              _buildCalendarDays(drinksMap),
            ],
          ),
        );
      },
    );
  }

  Widget _buildWeekDayHeaders() {
    const weekDays = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    return Row(
      children: weekDays.map((day) =>
        Expanded(
          child: Center(
            child: Text(
              day,
              style: TextStyle(
                color: AppTheme.getTextSecondary(context),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ).toList(),
    );
  }

  Widget _buildCalendarDays(Map<DateTime, List<Drink>> drinksMap) {
    final firstDay = DateTime(_selectedMonth.year, _selectedMonth.month, 1);
    final lastDay = DateTime(_selectedMonth.year, _selectedMonth.month + 1, 0);
    final startDate = firstDay.subtract(Duration(days: firstDay.weekday % 7));
    final endDate = lastDay.add(Duration(days: 6 - lastDay.weekday % 7));

    final rows = <Widget>[];
    var currentDate = startDate;

    while (currentDate.isBefore(endDate) || currentDate.isAtSameMomentAs(endDate)) {
      final weekDays = <Widget>[];
      for (int i = 0; i < 7; i++) {
        final date = currentDate.add(Duration(days: i));
        final dateKey = DateTime(date.year, date.month, date.day);
        final drinks = drinksMap[dateKey] ?? [];
        final calendarDay = CalendarDay.fromDrinks(date, drinks, dailyLimit: _dailyLimit);

        weekDays.add(_buildCalendarDay(date, calendarDay));
      }
      rows.add(Row(children: weekDays));
      currentDate = currentDate.add(const Duration(days: 7));
    }

    return Column(children: rows);
  }

  Widget _buildCalendarDay(DateTime date, CalendarDay calendarDay) {
    final isCurrentMonth = date.month == _selectedMonth.month;
    final isSelected = _selectedDate != null &&
                      date.year == _selectedDate!.year &&
                      date.month == _selectedDate!.month &&
                      date.day == _selectedDate!.day;
    final isToday = DateTime.now().year == date.year &&
                   DateTime.now().month == date.month &&
                   DateTime.now().day == date.day;

    Color? dotColor;
    if (calendarDay.hasDrinks) {
      switch (calendarDay.status) {
        case IntakeStatus.safe:
          dotColor = AppTheme.safeGreen;
          break;
        case IntakeStatus.nearLimit:
          dotColor = AppTheme.warningYellow;
          break;
        case IntakeStatus.exceeded:
          dotColor = AppTheme.dangerRed;
          break;
      }
    }

    return Expanded(
      child: GestureDetector(
        onTap: () => _selectDate(date),
        child: Container(
          height: 48,
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primaryGreen : null,
            borderRadius: BorderRadius.circular(8),
            border: isToday ? Border.all(color: AppTheme.primaryGreen, width: 2) : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${date.day}',
                style: TextStyle(
                  color: isSelected
                      ? Colors.white
                      : isCurrentMonth
                          ? AppTheme.getTextPrimary(context)
                          : AppTheme.getTextSecondary(context),
                  fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              if (dotColor != null)
                Container(
                  width: 6,
                  height: 6,
                  margin: const EdgeInsets.only(top: 2),
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDailySummaryCard() {
    return FutureBuilder<CalendarDay>(
      future: _historyService.getCalendarDay(_selectedDate!),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Card(
            margin: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        final calendarDay = snapshot.data;
        if (calendarDay == null || !calendarDay.hasDrinks) {
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: Text(
                  'No drinks recorded for ${DateFormat('MMM d, yyyy').format(_selectedDate!)}',
                  style: TextStyle(color: AppTheme.getTextSecondary(context)),
                ),
              ),
            ),
          );
        }

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat('EEEE, MMM d, yyyy').format(_selectedDate!),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppTheme.getTextPrimary(context),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text(
                      '${calendarDay.totalCaffeine}mg',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: AppTheme.primaryGreen,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      ' / ${_dailyLimit}mg',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppTheme.getTextSecondary(context),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: _getStatusColor(calendarDay.status).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        calendarDay.statusLabel,
                        style: TextStyle(
                          color: _getStatusColor(calendarDay.status),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: calendarDay.progressPercentage,
                  backgroundColor: Theme.of(context).brightness == Brightness.dark
                    ? AppTheme.dividerDark
                    : AppTheme.dividerGray,
                  valueColor: AlwaysStoppedAnimation(_getStatusColor(calendarDay.status)),
                ),
                const SizedBox(height: 8),
                Text(
                  '${(calendarDay.progressPercentage * 100).round()}% of daily limit',
                  style: TextStyle(color: AppTheme.getTextSecondary(context)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailedDrinkLog() {
    return FutureBuilder<List<Drink>>(
      future: _historyService.getFilteredDrinks(_selectedDate!, _selectedCategory),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Card(
            margin: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        final drinks = snapshot.data ?? [];
        if (drinks.isEmpty) {
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: Text(
                  _selectedCategory == 'All'
                      ? 'No drinks recorded'
                      : 'No $_selectedCategory drinks recorded',
                  style: TextStyle(color: AppTheme.getTextSecondary(context)),
                ),
              ),
            ),
          );
        }

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Detailed Log',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppTheme.getTextPrimary(context),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              ...drinks.map((drink) => _buildDrinkLogItem(drink)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDrinkLogItem(Drink drink) {
    return ListTile(
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: AppTheme.primaryGreen.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            drink.emoji ?? '☕',
            style: const TextStyle(fontSize: 20),
          ),
        ),
      ),
      title: Text(
        drink.name ?? 'Unknown Drink',
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        drink.timestamp != null
            ? DateFormat('h:mm a').format(drink.timestamp!)
            : 'Unknown time',
      ),
      trailing: Text(
        '${drink.caffeineAmount ?? 0}mg',
        style: TextStyle(
          color: AppTheme.primaryGreen,
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
      ),
    );
  }

  Widget _buildInsights() {
    return FutureBuilder<HistoryInsights>(
      future: _historyService.getWeeklyInsights(_selectedDate!),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();

        final insights = snapshot.data!;
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Weekly Insights',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppTheme.getTextPrimary(context),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                _buildInsightRow('Average Daily Intake', '${insights.averageDailyIntake.round()}mg'),
                _buildInsightRow('Most Consumed Drink', insights.mostConsumedDrink),
                _buildInsightRow('Days Exceeded Limit', '${insights.daysExceededLimit}'),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInsightRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(color: AppTheme.getTextSecondary(context)),
          ),
          Text(
            value,
            style: TextStyle(
              color: AppTheme.getTextPrimary(context),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  void _changeMonth(int delta) {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + delta);
    });
  }

  void _selectDate(DateTime date) {
    setState(() {
      _selectedDate = date;
    });
  }

  Color _getStatusColor(IntakeStatus status) {
    switch (status) {
      case IntakeStatus.safe:
        return AppTheme.safeGreen;
      case IntakeStatus.nearLimit:
        return AppTheme.warningYellow;
      case IntakeStatus.exceeded:
        return AppTheme.dangerRed;
    }
  }

  void _showFilterDialog() async {
    final categories = await _historyService.getAvailableCategories(_selectedDate!);

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter by Category'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: categories.map((category) =>
            RadioListTile<String>(
              title: Text(category),
              value: category,
              groupValue: _selectedCategory,
              onChanged: (value) {
                setState(() {
                  _selectedCategory = value!;
                });
                Navigator.of(context).pop();
              },
            ),
          ).toList(),
        ),
      ),
    );
  }

  void _showExportDialog() async {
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
                    label: 'CSV Format',
                    onTap: () => Navigator.of(context).pop('csv'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildFormatButton(
                    label: 'JSON Format',
                    onTap: () => Navigator.of(context).pop('json'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildFormatButton(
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

    if (format != null && mounted) {
      await _exportAndShare(format);
    }
  }

  Widget _buildFormatButton({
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

  Future<void> _exportAndShare(String format) async {
    try {
      final settingsService = SettingsService();
      final filePath = await settingsService.exportDataToFile(format);

      if (!mounted) return;

      final file = File(filePath);
      final fileName = filePath.split('/').last;

      await Share.shareXFiles(
        [XFile(file.path)],
        subject: 'Caffeine Tracker Data Export',
        text: 'My caffeine tracking data in ${format.toUpperCase()} format',
      );

      if (mounted) {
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
      if (!mounted) return;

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
}