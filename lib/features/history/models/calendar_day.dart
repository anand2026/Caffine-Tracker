import '../../../features/dashboard/models/drink.dart';

enum IntakeStatus { safe, nearLimit, exceeded }

class CalendarDay {
  final DateTime date;
  final List<Drink> drinks;
  final int totalCaffeine;
  final IntakeStatus status;
  final int dailyLimit;

  CalendarDay({
    required this.date,
    required this.drinks,
    required this.totalCaffeine,
    required this.status,
    required this.dailyLimit,
  });

  static IntakeStatus _calculateStatus(int totalCaffeine, int dailyLimit) {
    final safeThreshold = (dailyLimit * 0.75).round();
    if (totalCaffeine <= safeThreshold) return IntakeStatus.safe;
    if (totalCaffeine <= dailyLimit) return IntakeStatus.nearLimit;
    return IntakeStatus.exceeded;
  }

  factory CalendarDay.fromDrinks(DateTime date, List<Drink> drinks, {int dailyLimit = 400}) {
    final totalCaffeine = drinks.fold<int>(
      0,
      (sum, drink) => sum + (drink.caffeineAmount ?? 0),
    );

    return CalendarDay(
      date: date,
      drinks: drinks,
      totalCaffeine: totalCaffeine,
      status: _calculateStatus(totalCaffeine, dailyLimit),
      dailyLimit: dailyLimit,
    );
  }

  bool get hasDrinks => drinks.isNotEmpty;

  double get progressPercentage => (totalCaffeine / dailyLimit.toDouble()).clamp(0.0, 1.0);

  String get statusLabel {
    switch (status) {
      case IntakeStatus.safe:
        return 'Safe';
      case IntakeStatus.nearLimit:
        return 'Near Limit';
      case IntakeStatus.exceeded:
        return 'Exceeded';
    }
  }
}