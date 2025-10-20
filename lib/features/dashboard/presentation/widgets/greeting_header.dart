import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../app/theme.dart';

class GreetingHeader extends StatelessWidget {
  const GreetingHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final greeting = _getTimeBasedGreeting(now.hour);
    final dateString = DateFormat('EEEE, MMMM d, y').format(now);

    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            greeting,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: AppTheme.getTextPrimary(context),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            dateString,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppTheme.getTextSecondary(context),
            ),
          ),
        ],
      ),
    );
  }

  String _getTimeBasedGreeting(int hour) {
    if (hour >= 5 && hour < 12) {
      return "Good Morning, Anand 👋";
    } else if (hour >= 12 && hour < 17) {
      return "Good Afternoon, Anand ☀️";
    } else if (hour >= 17 && hour < 21) {
      return "Good Evening, Anand 🌙";
    } else {
      return "Good Night, Anand 🌃";
    }
  }
}