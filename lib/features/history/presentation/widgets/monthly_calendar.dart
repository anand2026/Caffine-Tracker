import 'package:flutter/material.dart';
import '../../../../app/theme.dart';
import '../../../dashboard/models/drink.dart';
import '../../models/calendar_day.dart';

class MonthlyCalendar extends StatelessWidget {
  final DateTime currentMonth;
  final Map<DateTime, List<Drink>> drinksMap;
  final DateTime? selectedDate;
  final Function(DateTime) onDateSelected;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;

  const MonthlyCalendar({
    super.key,
    required this.currentMonth,
    required this.drinksMap,
    required this.selectedDate,
    required this.onDateSelected,
    required this.onPreviousMonth,
    required this.onNextMonth,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildHeader(context),
            const SizedBox(height: 16),
            _buildWeekdayHeaders(context),
            const SizedBox(height: 8),
            _buildCalendarGrid(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final monthNames = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          onPressed: onPreviousMonth,
          icon: const Icon(Icons.chevron_left),
          style: IconButton.styleFrom(backgroundColor: AppTheme.dividerGray),
        ),
        Text(
          '${monthNames[currentMonth.month - 1]} ${currentMonth.year}',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppTheme.getTextPrimary(context),
          ),
        ),
        IconButton(
          onPressed: onNextMonth,
          icon: const Icon(Icons.chevron_right),
          style: IconButton.styleFrom(backgroundColor: AppTheme.dividerGray),
        ),
      ],
    );
  }

  Widget _buildWeekdayHeaders(BuildContext context) {
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Row(
      children: weekdays
          .map(
            (day) => Expanded(
              child: Center(
                child: Text(
                  day,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.getTextSecondary(context),
                  ),
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildCalendarGrid(BuildContext context) {
    final startOfMonth = DateTime(currentMonth.year, currentMonth.month, 1);
    final endOfMonth = DateTime(currentMonth.year, currentMonth.month + 1, 0);
    final startOfCalendar = startOfMonth.subtract(
      Duration(days: startOfMonth.weekday - 1),
    );

    final weeks = <Widget>[];
    var currentWeekStart = startOfCalendar;

    while (currentWeekStart.isBefore(endOfMonth) ||
        currentWeekStart.month == currentMonth.month) {
      final weekDays = <Widget>[];

      for (int i = 0; i < 7; i++) {
        final date = currentWeekStart.add(Duration(days: i));
        weekDays.add(_buildCalendarDay(context, date));
      }

      weeks.add(Row(children: weekDays));
      currentWeekStart = currentWeekStart.add(const Duration(days: 7));

      if (currentWeekStart.isAfter(endOfMonth) &&
          currentWeekStart.month != currentMonth.month) {
        break;
      }
    }

    return Column(children: weeks);
  }

  Widget _buildCalendarDay(BuildContext context, DateTime date) {
    final isCurrentMonth = date.month == currentMonth.month;
    final isToday = _isSameDay(date, DateTime.now());
    final isSelected = selectedDate != null && _isSameDay(date, selectedDate!);
    final drinks = drinksMap[DateTime(date.year, date.month, date.day)] ?? [];
    final calendarDay = CalendarDay.fromDrinks(date, drinks);

    return Expanded(
      child: GestureDetector(
        onTap: isCurrentMonth ? () => onDateSelected(date) : null,
        child: Container(
          height: 48,
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: isSelected
                ? AppTheme.primaryGreen
                : isToday
                ? AppTheme.primaryGreen.withValues(alpha: 0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: isToday && !isSelected
                ? Border.all(color: AppTheme.primaryGreen, width: 1.5)
                : null,
          ),
          child: Stack(
            children: [
              Center(
                child: Text(
                  '${date.day}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isToday ? FontWeight.w600 : FontWeight.normal,
                    color: isSelected
                        ? Colors.white
                        : isCurrentMonth
                        ? AppTheme.getTextPrimary(context)
                        : AppTheme.getTextSecondary(
                            context,
                          ).withValues(alpha: 0.5),
                  ),
                ),
              ),
              if (calendarDay.hasDrinks && isCurrentMonth)
                Positioned(
                  bottom: 4,
                  right: 4,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _getStatusColor(calendarDay.status),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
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

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }
}
