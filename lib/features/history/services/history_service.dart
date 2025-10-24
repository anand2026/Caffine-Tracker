import '../../../features/dashboard/models/drink.dart';
import '../../../features/dashboard/services/dashboard_service.dart';
import '../models/calendar_day.dart';
import '../models/history_insights.dart';
import '../../settings/services/settings_service.dart';

class HistoryService {
  final DashboardService _dashboardService;
  final SettingsService _settingsService = SettingsService();

  HistoryService(this._dashboardService);

  Future<Map<DateTime, List<Drink>>> getDrinksForMonth(DateTime month) async {
    final endOfMonth = DateTime(month.year, month.month + 1, 0);
    final allDrinks = await _dashboardService.getAllDrinks();

    final drinksMap = <DateTime, List<Drink>>{};

    for (int day = 1; day <= endOfMonth.day; day++) {
      final date = DateTime(month.year, month.month, day);
      final drinks = _getDrinksForDate(allDrinks, date);
      if (drinks.isNotEmpty) {
        drinksMap[date] = drinks;
      }
    }

    return drinksMap;
  }

  Future<List<Drink>> getDrinksForDate(DateTime date) async {
    final allDrinks = await _dashboardService.getAllDrinks();
    return _getDrinksForDate(allDrinks, date);
  }

  Future<CalendarDay> getCalendarDay(DateTime date) async {
    final allDrinks = await _dashboardService.getAllDrinks();
    final drinks = _getDrinksForDate(allDrinks, date);
    final settings = await _settingsService.getSettings();
    final dailyLimit = settings.dailyLimitMg ?? 400;
    return CalendarDay.fromDrinks(date, drinks, dailyLimit: dailyLimit);
  }

  Future<HistoryInsights> getWeeklyInsights(DateTime date) async {
    final startOfWeek = date.subtract(Duration(days: date.weekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));
    final allDrinks = await _dashboardService.getAllDrinks();

    return await _getInsightsForPeriod(allDrinks, startOfWeek, endOfWeek);
  }

  Future<HistoryInsights> getMonthlyInsights(DateTime date) async {
    final startOfMonth = DateTime(date.year, date.month, 1);
    final endOfMonth = DateTime(date.year, date.month + 1, 0);
    final allDrinks = await _dashboardService.getAllDrinks();

    return await _getInsightsForPeriod(allDrinks, startOfMonth, endOfMonth);
  }

  Future<List<Drink>> getFilteredDrinks(DateTime date, String? category) async {
    final allDrinks = await _dashboardService.getAllDrinks();
    final drinks = _getDrinksForDate(allDrinks, date);
    if (category == null || category == 'All') return drinks;

    return drinks.where((drink) {
      if (drink.name == null) return false;
      final drinkCategory = _getDrinkCategory(drink.name!);
      return drinkCategory == category;
    }).toList();
  }

  Future<List<String>> getAvailableCategories(DateTime date) async {
    final allDrinks = await _dashboardService.getAllDrinks();
    final drinks = _getDrinksForDate(allDrinks, date);
    final categories = <String>{'All'};

    for (final drink in drinks) {
      if (drink.name != null) {
        categories.add(_getDrinkCategory(drink.name!));
      }
    }

    return categories.toList()..sort();
  }

  Future<String> generateCSVReport(DateTime startDate, DateTime endDate) async {
    final allDrinks = await _dashboardService.getAllDrinks();
    final drinksMap = _getDrinksForPeriod(allDrinks, startDate, endDate);
    final buffer = StringBuffer();

    buffer.writeln('Date,Drink Name,Caffeine (mg),Time,Category');

    for (final entry in drinksMap.entries) {
      final dateStr = '${entry.key.year}-${entry.key.month.toString().padLeft(2, '0')}-${entry.key.day.toString().padLeft(2, '0')}';

      for (final drink in entry.value) {
        final timeStr = drink.timestamp != null
            ? '${drink.timestamp!.hour.toString().padLeft(2, '0')}:${drink.timestamp!.minute.toString().padLeft(2, '0')}'
            : 'Unknown';
        final category = drink.name != null ? _getDrinkCategory(drink.name!) : 'Unknown';

        buffer.writeln('$dateStr,"${drink.name ?? 'Unknown'}",${drink.caffeineAmount ?? 0},$timeStr,$category');
      }
    }

    return buffer.toString();
  }

  List<Drink> _getDrinksForDate(List<Drink> allDrinks, DateTime date) {
    return allDrinks.where((drink) {
      if (drink.timestamp == null) return false;
      final drinkDate = drink.timestamp!;
      return drinkDate.year == date.year &&
             drinkDate.month == date.month &&
             drinkDate.day == date.day;
    }).toList();
  }

  Future<HistoryInsights> _getInsightsForPeriod(List<Drink> allDrinks, DateTime startDate, DateTime endDate) async {
    final drinksMap = _getDrinksForPeriod(allDrinks, startDate, endDate);
    final settings = await _settingsService.getSettings();
    final dailyLimit = settings.dailyLimitMg ?? 400;
    return HistoryInsights.calculate(drinksMap, startDate, endDate, dailyLimit: dailyLimit);
  }

  Map<DateTime, List<Drink>> _getDrinksForPeriod(List<Drink> allDrinks, DateTime startDate, DateTime endDate) {
    final drinksMap = <DateTime, List<Drink>>{};
    final currentDate = DateTime(startDate.year, startDate.month, startDate.day);
    final endDateOnly = DateTime(endDate.year, endDate.month, endDate.day);

    var date = currentDate;
    while (date.isBefore(endDateOnly) || date.isAtSameMomentAs(endDateOnly)) {
      final drinks = _getDrinksForDate(allDrinks, date);
      if (drinks.isNotEmpty) {
        drinksMap[date] = drinks;
      }
      date = date.add(const Duration(days: 1));
    }

    return drinksMap;
  }

  String _getDrinkCategory(String drinkName) {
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