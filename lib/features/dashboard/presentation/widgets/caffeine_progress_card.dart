import 'package:flutter/material.dart';
import '../../../../app/theme.dart';

class CaffeineProgressCard extends StatelessWidget {
  final int currentIntake;
  final int dailyLimit;

  const CaffeineProgressCard({
    super.key,
    required this.currentIntake,
    required this.dailyLimit,
  });

  @override
  Widget build(BuildContext context) {
    final percentage = currentIntake / dailyLimit;
    final progressColor = AppTheme.getProgressColor(percentage);
    final message = AppTheme.getProgressMessage(percentage);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            SizedBox(
              height: 180,
              width: 180,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    height: 180,
                    width: 180,
                    child: CircularProgressIndicator(
                      value: percentage > 1.0 ? 1.0 : percentage,
                      strokeWidth: 12,
                      backgroundColor: AppTheme.dividerGray,
                      valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$currentIntake mg',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: progressColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '/ $dailyLimit mg',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.getTextSecondary(context),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: progressColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: progressColor,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}