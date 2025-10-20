import 'package:flutter/material.dart';
import '../../../../app/theme.dart';
import '../../models/calendar_day.dart';

class DailySummaryCard extends StatelessWidget {
  final CalendarDay calendarDay;

  const DailySummaryCard({
    super.key,
    required this.calendarDay,
  });

  @override
  Widget build(BuildContext context) {
    if (!calendarDay.hasDrinks) {
      return Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Icon(
                Icons.local_cafe_outlined,
                size: 48,
                color: AppTheme.getTextSecondary(context),
              ),
              const SizedBox(height: 16),
              Text(
                'No caffeine intake recorded',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppTheme.getTextSecondary(context),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _formatDate(calendarDay.date),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.getTextSecondary(context),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            const SizedBox(height: 16),
            _buildIntakeInfo(context),
            const SizedBox(height: 16),
            _buildProgressBar(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _formatDate(calendarDay.date),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: AppTheme.getTextPrimary(context),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _formatDayOfWeek(calendarDay.date),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.getTextSecondary(context),
              ),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: _getStatusColor(calendarDay.status).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: _getStatusColor(calendarDay.status),
              width: 1,
            ),
          ),
          child: Text(
            calendarDay.statusLabel,
            style: TextStyle(
              color: _getStatusColor(calendarDay.status),
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildIntakeInfo(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.primaryGreen.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.local_cafe,
            color: AppTheme.primaryGreen,
            size: 24,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    '${calendarDay.totalCaffeine} mg',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: AppTheme.getTextPrimary(context),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    ' / 400 mg',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppTheme.getTextSecondary(context),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Total caffeine consumed',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.getTextSecondary(context),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProgressBar(BuildContext context) {
    final percentage = calendarDay.progressPercentage;
    final progressColor = AppTheme.getProgressColor(percentage);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Progress',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppTheme.getTextSecondary(context),
              ),
            ),
            Text(
              '${(percentage * 100).toInt()}%',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: progressColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: percentage,
          backgroundColor: AppTheme.dividerGray,
          valueColor: AlwaysStoppedAnimation<Color>(progressColor),
          minHeight: 8,
          borderRadius: BorderRadius.circular(4),
        ),
        const SizedBox(height: 8),
        Text(
          AppTheme.getProgressMessage(percentage),
          style: TextStyle(
            fontSize: 12,
            color: AppTheme.getTextSecondary(context),
          ),
        ),
      ],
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

  String _formatDate(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _formatDayOfWeek(DateTime date) {
    final weekdays = [
      'Monday', 'Tuesday', 'Wednesday', 'Thursday',
      'Friday', 'Saturday', 'Sunday'
    ];
    return weekdays[date.weekday - 1];
  }
}