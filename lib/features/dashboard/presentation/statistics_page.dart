import 'package:flutter/material.dart';
import '../../../app/theme.dart';
import '../models/drink.dart';
import '../services/dashboard_service.dart';

enum StatsTimeframe { daily, weekly, monthly }

class StatisticsPage extends StatefulWidget {
  final DashboardService dashboardService;

  const StatisticsPage({
    super.key,
    required this.dashboardService,
  });

  @override
  State<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends State<StatisticsPage> {
  StatsTimeframe _selectedTimeframe = StatsTimeframe.weekly;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistics'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: FutureBuilder<List<Drink>>(
        future: widget.dashboardService.getAllDrinks(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final drinks = snapshot.hasData ? snapshot.data! : <Drink>[];

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _buildTimeframeTabs()),
              SliverToBoxAdapter(child: _buildGraphSection(drinks)),
              SliverToBoxAdapter(child: _buildSummarySection(drinks)),
              SliverToBoxAdapter(child: _buildInsightsSection(drinks)),
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTimeframeTabs() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.cardDark : AppTheme.backgroundWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? AppTheme.dividerDark : AppTheme.dividerGray),
      ),
      child: Row(
        children: StatsTimeframe.values.map((timeframe) {
          final isSelected = timeframe == _selectedTimeframe;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedTimeframe = timeframe),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected ? AppTheme.primaryGreen : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _getTimeframeLabel(timeframe),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppTheme.getTextSecondary(context),
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildGraphSection(List<Drink> drinks) {
    final data = _getChartData(drinks);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Caffeine Consumption',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: AppTheme.getTextPrimary(context),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 200,
              child: _buildBarChart(data),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBarChart(List<ChartData> data) {
    if (data.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.bar_chart,
              size: 48,
              color: AppTheme.getTextSecondary(context),
            ),
            const SizedBox(height: 12),
            Text(
              'No data available',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppTheme.getTextSecondary(context),
              ),
            ),
          ],
        ),
      );
    }

    final maxValue = data.map((d) => d.value).reduce((a, b) => a > b ? a : b);
    final safeLimit = 400;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: data.map((chartData) {
        final heightRatio = maxValue > 0 ? chartData.value / maxValue : 0.0;
        final barHeight = (heightRatio * 150).toDouble();
        final isOverLimit = chartData.value > safeLimit;

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  '${chartData.value}mg',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isOverLimit ? AppTheme.dangerRed : AppTheme.getTextPrimary(context),
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  width: double.infinity,
                  height: barHeight < 20 ? 20 : barHeight,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: isOverLimit
                          ? [AppTheme.dangerRed.withValues(alpha: 0.7), AppTheme.dangerRed]
                          : [AppTheme.safeGreen.withValues(alpha: 0.7), AppTheme.safeGreen],
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  chartData.label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.getTextSecondary(context),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSummarySection(List<Drink> drinks) {
    final stats = _calculateStats(drinks);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Summary',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: AppTheme.getTextPrimary(context),
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.5,
            children: [
              _buildSummaryCard(
                '☕',
                'Total This ${_getTimeframeLabel(_selectedTimeframe)}',
                '${stats.total} mg',
                AppTheme.primaryGreen,
              ),
              _buildSummaryCard(
                '📅',
                'Average Per Day',
                '${stats.averagePerDay} mg',
                AppTheme.primaryTeal,
              ),
              _buildSummaryCard(
                '🕗',
                'Peak Time',
                stats.peakTime,
                AppTheme.warningYellow,
              ),
              _buildSummaryCard(
                '🌙',
                'Evening Intake',
                '${stats.eveningIntake} mg',
                AppTheme.dangerRed,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String emoji, String title, String value, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(emoji, style: const TextStyle(fontSize: 20)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.getTextSecondary(context),
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInsightsSection(List<Drink> drinks) {
    final insights = _generateInsights(drinks);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.lightbulb, color: AppTheme.primaryGreen),
                const SizedBox(width: 8),
                Text(
                  'Insights',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppTheme.getTextPrimary(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...insights.map((insight) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    margin: const EdgeInsets.only(top: 8),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryGreen,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      insight,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.getTextPrimary(context),
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }

  String _getTimeframeLabel(StatsTimeframe timeframe) {
    switch (timeframe) {
      case StatsTimeframe.daily:
        return 'Daily';
      case StatsTimeframe.weekly:
        return 'Weekly';
      case StatsTimeframe.monthly:
        return 'Monthly';
    }
  }

  List<ChartData> _getChartData(List<Drink> allDrinks) {
    switch (_selectedTimeframe) {
      case StatsTimeframe.daily:
        final todaysDrinks = allDrinks.where((drink) {
          if (drink.timestamp == null) return false;
          final today = DateTime.now();
          final drinkDate = drink.timestamp!;
          return drinkDate.year == today.year &&
                 drinkDate.month == today.month &&
                 drinkDate.day == today.day;
        }).toList();
        return _getDailyData(todaysDrinks);
      case StatsTimeframe.weekly:
        return _getWeeklyData(allDrinks);
      case StatsTimeframe.monthly:
        return _getMonthlyData(allDrinks);
    }
  }

  List<ChartData> _getDailyData(List<Drink> drinks) {
    int lateNight = 0;
    int morning = 0;
    int noon = 0;
    int afternoon = 0;
    int evening = 0;

    for (final drink in drinks) {
      if (drink.timestamp != null && drink.caffeineAmount != null) {
        final hour = drink.timestamp!.hour;
        if (hour >= 22 || hour < 6) {
          lateNight += drink.caffeineAmount!;
        } else if (hour >= 6 && hour < 10) {
          morning += drink.caffeineAmount!;
        } else if (hour >= 10 && hour < 14) {
          noon += drink.caffeineAmount!;
        } else if (hour >= 14 && hour < 18) {
          afternoon += drink.caffeineAmount!;
        } else {
          evening += drink.caffeineAmount!;
        }
      }
    }

    return [
      ChartData('22-6', lateNight),
      ChartData('6-10', morning),
      ChartData('10-14', noon),
      ChartData('14-18', afternoon),
      ChartData('18-22', evening),
    ];
  }

  List<ChartData> _getWeeklyData(List<Drink> allDrinks) {
    final weekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: 6));

    final weeklyData = <int>[];
    final labels = <String>[];

    for (int i = 0; i < 7; i++) {
      final date = startOfWeek.add(Duration(days: i));

      final dayTotal = allDrinks.where((drink) {
        if (drink.timestamp == null) return false;
        return drink.timestamp!.year == date.year &&
               drink.timestamp!.month == date.month &&
               drink.timestamp!.day == date.day;
      }).fold(0, (sum, drink) => sum + (drink.caffeineAmount ?? 0));

      weeklyData.add(dayTotal);
      labels.add(weekDays[(date.weekday - 1) % 7]);
    }

    return List.generate(7, (index) =>
      ChartData(labels[index], weeklyData[index])
    );
  }

  List<ChartData> _getMonthlyData(List<Drink> allDrinks) {
    final weeks = ['Week 1', 'Week 2', 'Week 3', 'Week 4'];
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);

    final weeklyData = <int>[];

    for (int week = 0; week < 4; week++) {
      final weekStart = startOfMonth.add(Duration(days: week * 7));
      final weekEnd = weekStart.add(const Duration(days: 6));

      final weekTotal = allDrinks.where((drink) {
        if (drink.timestamp == null) return false;
        final drinkDate = drink.timestamp!;
        return drinkDate.isAfter(weekStart.subtract(const Duration(days: 1))) &&
               drinkDate.isBefore(weekEnd.add(const Duration(days: 1))) &&
               drinkDate.month == now.month &&
               drinkDate.year == now.year;
      }).fold(0, (sum, drink) => sum + (drink.caffeineAmount ?? 0));

      weeklyData.add(weekTotal);
    }

    return List.generate(4, (index) =>
      ChartData(weeks[index], weeklyData[index])
    );
  }

  StatsSupporting _calculateStats(List<Drink> allDrinks) {
    final todaysDrinks = allDrinks.where((drink) {
      if (drink.timestamp == null) return false;
      final today = DateTime.now();
      final drinkDate = drink.timestamp!;
      return drinkDate.year == today.year &&
             drinkDate.month == today.month &&
             drinkDate.day == today.day;
    }).toList();

    final total = todaysDrinks.fold<int>(0, (sum, drink) => sum + (drink.caffeineAmount ?? 0));

    final stats = switch (_selectedTimeframe) {
      StatsTimeframe.daily => StatsSupporting(
        total: total,
        averagePerDay: total,
        peakTime: _calculatePeakTime(todaysDrinks),
        eveningIntake: _calculateEveningIntake(todaysDrinks),
      ),
      StatsTimeframe.weekly => _calculateWeeklyStats(allDrinks),
      StatsTimeframe.monthly => _calculateMonthlyStats(allDrinks),
    };

    return stats;
  }

  StatsSupporting _calculateWeeklyStats(List<Drink> allDrinks) {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));

    final weekDrinks = allDrinks.where((drink) {
      if (drink.timestamp == null) return false;
      return drink.timestamp!.isAfter(startOfWeek.subtract(const Duration(days: 1))) &&
             drink.timestamp!.isBefore(now.add(const Duration(days: 1)));
    }).toList();

    final total = weekDrinks.fold<int>(0, (sum, drink) => sum + (drink.caffeineAmount ?? 0));
    final averagePerDay = weekDrinks.isNotEmpty ? (total / 7).round() : 0;

    return StatsSupporting(
      total: total,
      averagePerDay: averagePerDay,
      peakTime: _calculatePeakTime(weekDrinks),
      eveningIntake: _calculateEveningIntake(weekDrinks),
    );
  }

  StatsSupporting _calculateMonthlyStats(List<Drink> allDrinks) {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0);

    final monthDrinks = allDrinks.where((drink) {
      if (drink.timestamp == null) return false;
      return drink.timestamp!.isAfter(startOfMonth.subtract(const Duration(days: 1))) &&
             drink.timestamp!.isBefore(endOfMonth.add(const Duration(days: 1)));
    }).toList();

    final total = monthDrinks.fold<int>(0, (sum, drink) => sum + (drink.caffeineAmount ?? 0));
    final daysInMonth = endOfMonth.day;
    final averagePerDay = monthDrinks.isNotEmpty ? (total / daysInMonth).round() : 0;

    return StatsSupporting(
      total: total,
      averagePerDay: averagePerDay,
      peakTime: _calculatePeakTime(monthDrinks),
      eveningIntake: _calculateEveningIntake(monthDrinks),
    );
  }

  String _calculatePeakTime(List<Drink> drinks) {
    if (drinks.isEmpty) return 'No data';

    final hourlyIntake = <int, int>{};
    for (final drink in drinks) {
      if (drink.timestamp != null && drink.caffeineAmount != null) {
        final hour = drink.timestamp!.hour;
        hourlyIntake[hour] = (hourlyIntake[hour] ?? 0) + drink.caffeineAmount!;
      }
    }

    if (hourlyIntake.isEmpty) return 'No data';

    final peakHour = hourlyIntake.entries
        .reduce((a, b) => a.value > b.value ? a : b)
        .key;

    return '$peakHour:00';
  }

  int _calculateEveningIntake(List<Drink> drinks) {
    return drinks
        .where((drink) {
          if (drink.timestamp == null) return false;
          final hour = drink.timestamp!.hour;
          return hour >= 18 || hour < 6;
        })
        .fold<int>(0, (sum, drink) => sum + (drink.caffeineAmount ?? 0));
  }

  List<String> _generateInsights(List<Drink> allDrinks) {
    final stats = _calculateStats(allDrinks);
    final insights = <String>[];

    if (stats.total <= 400 * (_selectedTimeframe == StatsTimeframe.weekly ? 7 : 1)) {
      insights.add("Great job! You stayed under your limit this ${_getTimeframeLabel(_selectedTimeframe).toLowerCase()}.");
    } else {
      insights.add("You exceeded your recommended caffeine limit. Try reducing your intake.");
    }

    if (stats.eveningIntake > 50) {
      insights.add("Try avoiding caffeine after 6 PM for better sleep quality.");
    }

    if (_selectedTimeframe == StatsTimeframe.weekly) {
      final weeklyData = _getWeeklyData(allDrinks);
      if (weeklyData.isNotEmpty) {
        final maxDay = weeklyData.reduce((a, b) => a.value > b.value ? a : b);
        if (maxDay.value > 0) {
          insights.add("You consumed the most on ${maxDay.label} this week (${maxDay.value}mg).");
        }
      }
    }

    if (insights.length < 2) {
      insights.add("Keep tracking your intake to build healthier habits!");
    }

    return insights;
  }
}

class ChartData {
  final String label;
  final int value;

  ChartData(this.label, this.value);
}

class StatsSupporting {
  final int total;
  final int averagePerDay;
  final String peakTime;
  final int eveningIntake;

  const StatsSupporting({
    required this.total,
    required this.averagePerDay,
    required this.peakTime,
    required this.eveningIntake,
  });
}