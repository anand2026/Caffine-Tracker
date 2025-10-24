import '../../../features/dashboard/models/drink.dart';

class HistoryInsights {
  final double averageDailyIntake;
  final String mostConsumedDrink;
  final int daysExceededLimit;
  final int totalDaysWithData;
  final Map<String, int> drinkTypeBreakdown;

  const HistoryInsights({
    required this.averageDailyIntake,
    required this.mostConsumedDrink,
    required this.daysExceededLimit,
    required this.totalDaysWithData,
    required this.drinkTypeBreakdown,
  });

  static HistoryInsights calculate(Map<DateTime, List<Drink>> drinksMap, DateTime startDate, DateTime endDate, {int dailyLimit = 400}) {
    if (drinksMap.isEmpty) {
      return const HistoryInsights(
        averageDailyIntake: 0.0,
        mostConsumedDrink: 'No data',
        daysExceededLimit: 0,
        totalDaysWithData: 0,
        drinkTypeBreakdown: {},
      );
    }

    double totalCaffeine = 0;
    int daysExceeded = 0;
    final drinkCounts = <String, int>{};
    final drinkTypeMap = <String, int>{};

    for (final entry in drinksMap.entries) {
      final dayTotal = entry.value.fold<int>(0, (sum, drink) => sum + (drink.caffeineAmount ?? 0));
      totalCaffeine += dayTotal;

      if (dayTotal > dailyLimit) daysExceeded++;

      for (final drink in entry.value) {
        if (drink.name != null) {
          drinkCounts[drink.name!] = (drinkCounts[drink.name!] ?? 0) + 1;

          final category = _getDrinkCategory(drink.name!);
          drinkTypeMap[category] = (drinkTypeMap[category] ?? 0) + (drink.caffeineAmount ?? 0);
        }
      }
    }

    final mostConsumed = drinkCounts.isEmpty
        ? 'No data'
        : drinkCounts.entries.reduce((a, b) => a.value > b.value ? a : b).key;

    return HistoryInsights(
      averageDailyIntake: drinksMap.isNotEmpty ? totalCaffeine / drinksMap.length : 0.0,
      mostConsumedDrink: mostConsumed,
      daysExceededLimit: daysExceeded,
      totalDaysWithData: drinksMap.length,
      drinkTypeBreakdown: drinkTypeMap,
    );
  }

  static String _getDrinkCategory(String drinkName) {
    final lowerName = drinkName.toLowerCase();
    if (lowerName.contains('coffee') || lowerName.contains('espresso') || lowerName.contains('latte') || lowerName.contains('cappuccino')) {
      return 'Coffee';
    } else if (lowerName.contains('tea')) {
      return 'Tea';
    } else if (lowerName.contains('energy') || lowerName.contains('monster') || lowerName.contains('red bull')) {
      return 'Energy Drinks';
    } else if (lowerName.contains('cola') || lowerName.contains('soda')) {
      return 'Soda';
    } else {
      return 'Other';
    }
  }
}