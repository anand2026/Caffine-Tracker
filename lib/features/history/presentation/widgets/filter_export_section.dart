import 'package:flutter/material.dart';
import '../../../../app/theme.dart';

class FilterExportSection extends StatelessWidget {
  final List<String> availableCategories;
  final String? selectedCategory;
  final Function(String?) onCategoryChanged;
  final VoidCallback onExportWeekly;
  final VoidCallback onExportMonthly;

  const FilterExportSection({
    super.key,
    required this.availableCategories,
    required this.selectedCategory,
    required this.onCategoryChanged,
    required this.onExportWeekly,
    required this.onExportMonthly,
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
            const SizedBox(height: 16),
            _buildFilterSection(context),
            const SizedBox(height: 20),
            _buildExportSection(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.tune,
          color: AppTheme.primaryGreen,
          size: 24,
        ),
        const SizedBox(width: 8),
        Text(
          'Filter & Export',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: AppTheme.getTextPrimary(context),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Filter by Category',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppTheme.getTextPrimary(context),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: DropdownButtonFormField<String>(
            initialValue: selectedCategory,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppTheme.dividerGray),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppTheme.dividerGray),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppTheme.primaryGreen, width: 2),
              ),
              prefixIcon: Icon(
                Icons.filter_list,
                color: AppTheme.getTextSecondary(context),
                size: 20,
              ),
            ),
            hint: const Text('Select category to filter'),
            items: availableCategories.map((category) {
              return DropdownMenuItem<String>(
                value: category,
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _getCategoryColor(category),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(category),
                  ],
                ),
              );
            }).toList(),
            onChanged: onCategoryChanged,
          ),
        ),
        if (selectedCategory != null && selectedCategory != 'All') ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                Icons.info_outline,
                size: 16,
                color: AppTheme.getTextSecondary(context),
              ),
              const SizedBox(width: 4),
              Text(
                'Showing only $selectedCategory drinks',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.getTextSecondary(context),
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => onCategoryChanged('All'),
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.primaryGreen,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                ),
                child: const Text(
                  'Clear filter',
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildExportSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Export Reports',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppTheme.getTextPrimary(context),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildExportButton(
                context,
                'Weekly Report',
                'Export last 7 days as CSV',
                Icons.calendar_view_week,
                onExportWeekly,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildExportButton(
                context,
                'Monthly Report',
                'Export current month as CSV',
                Icons.calendar_month,
                onExportMonthly,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.primaryTeal.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppTheme.primaryTeal.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              Icon(
                Icons.file_download,
                color: AppTheme.primaryTeal,
                size: 16,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Reports include date, drink name, caffeine amount, time, and category for health tracking.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.primaryTeal,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildExportButton(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onPressed,
  ) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: AppTheme.dividerGray),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  color: AppTheme.primaryGreen,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.getTextPrimary(context),
                    ),
                  ),
                ),
                Icon(
                  Icons.download,
                  color: AppTheme.getTextSecondary(context),
                  size: 16,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppTheme.getTextSecondary(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'all':
        return Colors.grey;
      case 'coffee':
        return const Color(0xFF8B4513);
      case 'tea':
        return AppTheme.safeGreen;
      case 'energy drinks':
        return AppTheme.dangerRed;
      case 'soda':
        return AppTheme.warningYellow;
      default:
        return Colors.grey;
    }
  }
}