import '../../../features/dashboard/models/drink.dart';

enum IntakeStatus { safe, nearLimit, exceeded }

class CalendarDay {
  final DateTime date;
  final List<Drink> drinks;
  final int totalCaffeine;
  final IntakeStatus status;

  CalendarDay({
    required this.date,
    required this.drinks,
    required this.totalCaffeine,
    required this.status,
  });

  static IntakeStatus _calculateStatus(int totalCaffeine) {
    if (totalCaffeine <= 300) return IntakeStatus.safe;
    if (totalCaffeine <= 400) return IntakeStatus.nearLimit;
    return IntakeStatus.exceeded;
  }

  factory CalendarDay.fromDrinks(DateTime date, List<Drink> drinks) {
    final totalCaffeine = drinks.fold<int>(
      0,
      (sum, drink) => sum + (drink.caffeineAmount ?? 0),
    );

    return CalendarDay(
      date: date,
      drinks: drinks,
      totalCaffeine: totalCaffeine,
      status: _calculateStatus(totalCaffeine),
    );
  }

  bool get hasDrinks => drinks.isNotEmpty;

  double get progressPercentage => (totalCaffeine / 400.0).clamp(0.0, 1.0);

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