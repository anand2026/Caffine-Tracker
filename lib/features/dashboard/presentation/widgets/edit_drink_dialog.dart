import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../app/theme.dart';
import '../../models/drink.dart';

class EditDrinkDialog extends StatefulWidget {
  final Drink drink;
  final Function(Drink) onSave;

  const EditDrinkDialog({
    super.key,
    required this.drink,
    required this.onSave,
  });

  @override
  State<EditDrinkDialog> createState() => _EditDrinkDialogState();
}

class _EditDrinkDialogState extends State<EditDrinkDialog> {
  late TextEditingController _nameController;
  late TextEditingController _caffeineController;
  late String _selectedEmoji;
  late DateTime _selectedTime;

  final List<String> _emojiOptions = ['☕', '🍵', '⚡', '🥤', '🧊', '🫖', '🥛', '🍫'];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.drink.name ?? '');
    _caffeineController = TextEditingController(
      text: widget.drink.caffeineAmount?.toString() ?? '',
    );
    _selectedEmoji = widget.drink.emoji ?? '☕';
    _selectedTime = widget.drink.timestamp ?? DateTime.now();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _caffeineController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Edit Drink',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 20),
            _buildNameField(),
            const SizedBox(height: 16),
            _buildCaffeineField(),
            const SizedBox(height: 16),
            _buildEmojiSelector(),
            const SizedBox(height: 16),
            _buildTimeSelector(),
            const SizedBox(height: 24),
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildNameField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Drink Name',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _nameController,
          decoration: const InputDecoration(
            hintText: 'Enter drink name',
          ),
        ),
      ],
    );
  }

  Widget _buildCaffeineField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Caffeine Amount (mg)',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _caffeineController,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(
            hintText: 'Enter caffeine amount',
          ),
        ),
      ],
    );
  }

  Widget _buildEmojiSelector() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Icon',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: _emojiOptions.map((emoji) {
            final isSelected = emoji == _selectedEmoji;
            return GestureDetector(
              onTap: () => setState(() => _selectedEmoji = emoji),
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppTheme.primaryGreen.withValues(alpha: 0.2)
                      : (isDark ? AppTheme.cardDark : AppTheme.backgroundWhite),
                  border: Border.all(
                    color: isSelected
                        ? AppTheme.primaryGreen
                        : (isDark ? AppTheme.dividerDark : AppTheme.dividerGray),
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    emoji,
                    style: const TextStyle(fontSize: 24),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildTimeSelector() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Time',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: _selectTime,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(
                color: isDark ? AppTheme.dividerDark : AppTheme.dividerGray,
              ),
              borderRadius: BorderRadius.circular(12),
              color: isDark ? const Color(0xFF2A2A2A) : AppTheme.backgroundWhite,
            ),
            child: Row(
              children: [
                Icon(
                  Icons.access_time,
                  color: AppTheme.getTextPrimary(context),
                ),
                const SizedBox(width: 12),
                Text(
                  '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        TextButton(
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            }
          },
          child: const Text('Cancel'),
        ),
        const SizedBox(width: 12),
        ElevatedButton(
          onPressed: _saveDrink,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryGreen,
            foregroundColor: Colors.white,
          ),
          child: const Text('Save'),
        ),
      ],
    );
  }

  void _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedTime),
    );
    if (picked != null) {
      setState(() {
        _selectedTime = DateTime(
          _selectedTime.year,
          _selectedTime.month,
          _selectedTime.day,
          picked.hour,
          picked.minute,
        );
      });
    }
  }

  void _saveDrink() {
    if (_nameController.text.trim().isEmpty) return;
    if (_caffeineController.text.trim().isEmpty) return;

    final updatedDrink = widget.drink.copyWith(
      name: _nameController.text.trim(),
      caffeineAmount: int.tryParse(_caffeineController.text) ?? 0,
      emoji: _selectedEmoji,
      timestamp: _selectedTime,
      updatedAt: DateTime.now().toIso8601String(),
    );

    widget.onSave(updatedDrink);
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }
}