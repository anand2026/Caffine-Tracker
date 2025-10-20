import 'package:flutter/material.dart';
import '../../../../app/theme.dart';

class DailyTipsSection extends StatelessWidget {
  const DailyTipsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final tip = _getDailyTip();

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          children: [
            Icon(
              Icons.lightbulb_outline,
              color: AppTheme.primaryGreen,
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                tip,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.getTextPrimary(context),
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getDailyTip() {
    final tips = [
      "Did you know? Green tea has half the caffeine of coffee.",
      "Avoid caffeine after 6 PM for better sleep.",
      "Stay hydrated! Drink water between caffeinated beverages.",
      "Dark chocolate contains caffeine too - about 12mg per ounce.",
      "Decaf coffee still contains 2-5mg of caffeine per cup.",
      "Energy drinks can contain up to 300mg of caffeine per can.",
      "Caffeine affects everyone differently based on body weight and tolerance.",
    ];

    final dayOfYear = DateTime.now().difference(DateTime(DateTime.now().year, 1, 1)).inDays;
    return tips[dayOfYear % tips.length];
  }
}