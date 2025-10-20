import 'package:flutter/material.dart';
import '../../../../app/theme.dart';
import '../../../dashboard/models/drink.dart';
import '../../../dashboard/presentation/widgets/edit_drink_dialog.dart';

class DetailedDrinkLog extends StatelessWidget {
  final List<Drink> drinks;
  final String? selectedCategory;
  final Function(String) onDeleteDrink;
  final Function(Drink) onEditDrink;

  const DetailedDrinkLog({
    super.key,
    required this.drinks,
    this.selectedCategory,
    required this.onDeleteDrink,
    required this.onEditDrink,
  });

  @override
  Widget build(BuildContext context) {
    final filteredDrinks = _getFilteredDrinks();

    if (filteredDrinks.isEmpty) {
      return Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            children: [
              Icon(
                Icons.coffee_outlined,
                size: 48,
                color: AppTheme.getTextSecondary(context),
              ),
              const SizedBox(height: 16),
              Text(
                selectedCategory == null || selectedCategory == 'All'
                    ? 'No drinks logged for this day'
                    : 'No $selectedCategory drinks found',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppTheme.getTextSecondary(context),
                ),
                textAlign: TextAlign.center,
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
            _buildDrinksList(context, filteredDrinks),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.list_alt,
          color: AppTheme.primaryGreen,
          size: 24,
        ),
        const SizedBox(width: 8),
        Text(
          'Detailed Log',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: AppTheme.getTextPrimary(context),
          ),
        ),
        if (selectedCategory != null && selectedCategory != 'All') ...[
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.primaryTeal.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.primaryTeal),
            ),
            child: Text(
              selectedCategory!,
              style: const TextStyle(
                color: AppTheme.primaryTeal,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDrinksList(BuildContext context, List<Drink> drinks) {
    return Column(
      children: [
        _buildTableHeader(context),
        const SizedBox(height: 8),
        ...drinks.map((drink) => _buildDrinkRow(context, drink)),
      ],
    );
  }

  Widget _buildTableHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: AppTheme.backgroundWhite,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.dividerGray),
      ),
      child: Row(
        children: [
          const SizedBox(width: 32), // Icon space
          Expanded(
            flex: 3,
            child: Text(
              'Drink',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppTheme.getTextSecondary(context),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'Caffeine',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppTheme.getTextSecondary(context),
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'Time',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppTheme.getTextSecondary(context),
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 32), // Actions space
        ],
      ),
    );
  }

  Widget _buildDrinkRow(BuildContext context, Drink drink) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.dividerGray.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Text(
            drink.emoji ?? '☕',
            style: const TextStyle(fontSize: 20),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: Text(
              drink.name ?? 'Unknown Drink',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: AppTheme.getTextPrimary(context),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '${drink.caffeineAmount ?? 0} mg',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppTheme.getTextPrimary(context),
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              _formatTime(drink.timestamp),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.getTextSecondary(context),
              ),
              textAlign: TextAlign.center,
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (value) => _handleMenuAction(context, value, drink),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit, size: 16),
                    SizedBox(width: 8),
                    Text('Edit'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, size: 16, color: AppTheme.dangerRed),
                    SizedBox(width: 8),
                    Text('Delete', style: TextStyle(color: AppTheme.dangerRed)),
                  ],
                ),
              ),
            ],
            icon: Icon(
              Icons.more_vert,
              size: 16,
              color: AppTheme.getTextSecondary(context),
            ),
          ),
        ],
      ),
    );
  }

  void _handleMenuAction(BuildContext context, String action, Drink drink) {
    switch (action) {
      case 'edit':
        showDialog(
          context: context,
          builder: (context) => EditDrinkDialog(
            drink: drink,
            onSave: onEditDrink,
          ),
        );
        break;
      case 'delete':
        _showDeleteConfirmation(context, drink);
        break;
    }
  }

  void _showDeleteConfirmation(BuildContext context, Drink drink) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Drink'),
        content: Text('Are you sure you want to delete "${drink.name ?? 'this drink'}"?'),
        actions: [
          TextButton(
            onPressed: () {
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              }
            },
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              }
              onDeleteDrink(drink.id!);
            },
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.dangerRed,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  List<Drink> _getFilteredDrinks() {
    if (selectedCategory == null || selectedCategory == 'All') {
      return drinks;
    }

    return drinks.where((drink) {
      if (drink.name == null) return false;
      return _getDrinkCategory(drink.name!) == selectedCategory;
    }).toList();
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

  String _formatTime(DateTime? timestamp) {
    if (timestamp == null) return 'Unknown';
    final hour = timestamp.hour.toString().padLeft(2, '0');
    final minute = timestamp.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}