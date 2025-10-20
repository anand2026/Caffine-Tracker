import 'package:flutter/material.dart';
import '../../../../app/theme.dart';
import '../../models/history_insights.dart';

class HistoryInsightsSection extends StatelessWidget {
  final HistoryInsights weeklyInsights;
  final HistoryInsights monthlyInsights;

  const HistoryInsightsSection({
    super.key,
    required this.weeklyInsights,
    required this.monthlyInsights,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            const SizedBox(height: 20),
            _buildInsightsGrid(context),
            const SizedBox(height: 20),
            _buildDrinkTypeBreakdown(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.analytics,
          color: AppTheme.primaryGreen,
          size: 24,
        ),
        const SizedBox(width: 8),
        Text(
          'Weekly & Monthly Insights',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: AppTheme.getTextPrimary(context),
          ),
        ),
      ],
    );
  }

  Widget _buildInsightsGrid(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.3,
      children: [
        _buildInsightCard(
          context,
          '📅',
          'Weekly Average',
          '${weeklyInsights.averageDailyIntake.toInt()} mg/day',
          AppTheme.primaryTeal,
        ),
        _buildInsightCard(
          context,
          '📊',
          'Monthly Average',
          '${monthlyInsights.averageDailyIntake.toInt()} mg/day',
          AppTheme.primaryGreen,
        ),
        _buildInsightCard(
          context,
          '☕',
          'Most Consumed',
          weeklyInsights.mostConsumedDrink,
          AppTheme.warningYellow,
        ),
        _buildInsightCard(
          context,
          '⚠️',
          'Days Over Limit',
          '${weeklyInsights.daysExceededLimit} this week',
          weeklyInsights.daysExceededLimit > 0 ? AppTheme.dangerRed : AppTheme.safeGreen,
        ),
      ],
    );
  }

  Widget _buildInsightCard(BuildContext context, String emoji, String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                emoji,
                style: const TextStyle(fontSize: 20),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.getTextSecondary(context),
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildDrinkTypeBreakdown(BuildContext context) {
    final breakdown = weeklyInsights.drinkTypeBreakdown;
    if (breakdown.isEmpty) {
      return Container();
    }

    final total = breakdown.values.fold<int>(0, (sum, value) => sum + value);
    final sortedEntries = breakdown.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Caffeine by Type (This Week)',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppTheme.getTextPrimary(context),
          ),
        ),
        const SizedBox(height: 12),
        ...sortedEntries.map((entry) {
          final percentage = total > 0 ? (entry.value / total) : 0.0;
          return _buildBreakdownRow(context, entry.key, entry.value, percentage);
        }),
      ],
    );
  }

  Widget _buildBreakdownRow(BuildContext context, String category, int amount, double percentage) {
    final color = _getCategoryColor(category);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Text(
              category,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.getTextPrimary(context),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: LinearProgressIndicator(
              value: percentage,
              backgroundColor: AppTheme.dividerGray,
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 60,
            child: Text(
              '${amount}mg',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppTheme.getTextSecondary(context),
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'coffee':
        return const Color(0xFF8B4513);
      case 'tea':
        return AppTheme.safeGreen;
      case 'energy drinks':
        return AppTheme.dangerRed;
      case 'soda':
        return AppTheme.warningYellow;
      default:
        return AppTheme.textSecondary;
    }
  }
}