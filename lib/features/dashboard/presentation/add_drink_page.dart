import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../app/theme.dart';
import '../models/drink.dart';
import '../models/drink_database.dart';
import '../services/dashboard_service.dart';

class AddDrinkPage extends StatefulWidget {
  final DashboardService dashboardService;

  const AddDrinkPage({
    super.key,
    required this.dashboardService,
  });

  @override
  State<AddDrinkPage> createState() => _AddDrinkPageState();
}

class _AddDrinkPageState extends State<AddDrinkPage> {
  final _formKey = GlobalKey<FormState>();
  final _customNameController = TextEditingController();
  final _quantityController = TextEditingController(text: '200');
  final _caffeineController = TextEditingController();

  String _selectedCategory = 'Coffee';
  String? _selectedDrinkName;
  DateTime _selectedTime = DateTime.now();
  bool _isCustom = false;
  String? _customEmoji;
  bool _saveAsTemplate = true;

  final List<String> _emojiOptions = ['☕', '🍵', '⚡', '🥤', '🧊', '🫖', '🥛', '🍫', '🥃', '🍺', '🍷', '🧃'];

  @override
  void initState() {
    super.initState();
    _updateCaffeineAmount();
  }

  @override
  void dispose() {
    _customNameController.dispose();
    _quantityController.dispose();
    _caffeineController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Drink'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _buildHeader()),
            SliverToBoxAdapter(child: _buildRecentFavorites()),
            SliverToBoxAdapter(child: _buildInputForm()),
            SliverToBoxAdapter(child: _buildSaveButton()),
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Add Drink',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Log your caffeine intake instantly.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildRecentFavorites() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Text(
            'Recent Favorites',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: _getFavoritesList().length,
            itemBuilder: (context, index) {
              final favorite = _getFavoritesList()[index];
              return _buildFavoriteCard(favorite);
            },
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildFavoriteCard(DrinkTemplate template) {
    return Container(
      width: 80,
      margin: const EdgeInsets.only(right: 12),
      child: Card(
        child: InkWell(
          onTap: () => _selectFavorite(template),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  template.emoji,
                  style: const TextStyle(fontSize: 20),
                ),
                const SizedBox(height: 2),
                Flexible(
                  child: Text(
                    template.name == 'Coca Cola' ? 'Soda' : template.name,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 10,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputForm() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDrinkTypeSection(),
          const SizedBox(height: 20),
          _buildQuantitySection(),
          const SizedBox(height: 20),
          _buildCaffeineSection(),
          const SizedBox(height: 20),
          _buildTimeSection(),
        ],
      ),
    );
  }

  Widget _buildDrinkTypeSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Drink Type',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: DrinkDatabase.categories.contains(_selectedCategory) ? _selectedCategory : null,
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedCategory = value;
                    _selectedDrinkName = null;
                    _isCustom = value == 'Custom';
                    if (_isCustom) {
                      // Clear emoji selection when manually selecting Custom
                      _customEmoji = null;
                      _customNameController.clear();
                    }
                    _updateCaffeineAmount();
                  });
                }
              },
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
              ),
              items: DrinkDatabase.categories.map((category) {
                return DropdownMenuItem(
                  value: category,
                  child: Text(category),
                );
              }).toList(),
            ),
            if (_isCustom && _selectedDrinkName == null) ...[
              // Only show custom input fields when creating a NEW custom drink
              const SizedBox(height: 12),
              TextFormField(
                controller: _customNameController,
                decoration: InputDecoration(
                  labelText: 'Custom Drink Name',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                ),
                validator: (value) {
                  if (_isCustom && _selectedDrinkName == null && (value == null || value.isEmpty)) {
                    return 'Please enter a drink name';
                  }
                  if (_isCustom && _selectedDrinkName == null && _customEmoji == null) {
                    return null; // Will show icon error separately
                  }
                  return null;
                },
              ),
              if (_customEmoji == null) ...[
                const SizedBox(height: 4),
                Text(
                  'Please select an icon',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.red,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Text(
                'Select Icon',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _emojiOptions.map((emoji) {
                  final isSelected = _customEmoji == emoji;
                  return GestureDetector(
                    onTap: () => setState(() => _customEmoji = emoji),
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppTheme.primaryGreen.withValues(alpha: 0.2)
                            : Theme.of(context).colorScheme.surface,
                        border: Border.all(
                          color: isSelected ? AppTheme.primaryGreen : Theme.of(context).colorScheme.outline.withValues(alpha: 0.5),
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
              const SizedBox(height: 12),
              Row(
                children: [
                  Checkbox(
                    value: _saveAsTemplate,
                    onChanged: (value) {
                      setState(() {
                        _saveAsTemplate = value ?? true;
                      });
                    },
                    activeColor: AppTheme.primaryGreen,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _saveAsTemplate = !_saveAsTemplate;
                        });
                      },
                      child: Text(
                        'Save as template for future use',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ),
                ],
              ),
            ] else if (!_isCustom || (_isCustom && DrinkDatabase.getCustomTemplates().isNotEmpty)) ...[
              // Show dropdown for non-custom OR when custom has saved templates
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _selectedDrinkName != null &&
                       DrinkDatabase.getByCategory(_selectedCategory)
                           .any((template) => template.name == _selectedDrinkName)
                    ? _selectedDrinkName
                    : null,
                onChanged: (value) {
                  setState(() {
                    _selectedDrinkName = value;
                    _updateCaffeineAmount();
                  });
                },
                decoration: InputDecoration(
                  labelText: _selectedCategory == 'Custom' ? 'Custom Drinks' : 'Specific Drink',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                ),
                items: DrinkDatabase.getByCategory(_selectedCategory).isEmpty
                    ? [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('No custom drinks yet'),
                        ),
                      ]
                    : DrinkDatabase.getByCategory(_selectedCategory).map((template) {
                        return DropdownMenuItem(
                          value: template.name,
                          child: Row(
                            children: [
                              Text(template.emoji),
                              const SizedBox(width: 8),
                              Text(template.name),
                            ],
                          ),
                        );
                      }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildQuantitySection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quantity',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _quantityController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: 'Volume (ml)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                suffixText: 'ml',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter quantity';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCaffeineSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Caffeine Amount',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _caffeineController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: 'Caffeine (mg)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                suffixText: 'mg',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter caffeine amount';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Time Consumed',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: _selectTime,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.5),
                  ),
                  borderRadius: BorderRadius.circular(12),
                  color: Theme.of(context).colorScheme.surface,
                ),
                child: Row(
                  children: [
                    const Icon(Icons.access_time),
                    const SizedBox(width: 12),
                    Text(
                      '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const Spacer(),
                    Text(
                      _selectedTime.day == DateTime.now().day ? 'Today' : '${_selectedTime.day}/${_selectedTime.month}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton(
          onPressed: _saveDrink,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryGreen,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: Text(
            'Save Drink',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  List<DrinkTemplate> _getFavoritesList() {
    final customDrinks = DrinkDatabase.getCustomTemplates();
    final favorites = List<DrinkTemplate>.from(DrinkDatabase.recentFavorites);

    if (customDrinks.isNotEmpty) {
      favorites.addAll(customDrinks.take(2));
    }

    return favorites;
  }

  void _selectFavorite(DrinkTemplate template) {
    setState(() {
      _selectedCategory = template.category;
      _selectedDrinkName = template.name;
      _isCustom = template.category == 'Custom';

      if (_isCustom) {
        // Pre-fill custom drink fields with saved template values
        _customNameController.text = template.name;
        _customEmoji = template.emoji;
        _caffeineController.text = template.defaultCaffeine.toString();
      } else {
        _updateCaffeineAmount();
      }
    });
  }

  void _updateCaffeineAmount() {
    if (_isCustom) {
      // Don't clear caffeine if it's already set from a saved template
      if (_caffeineController.text.isEmpty) {
        _caffeineController.text = '';
      }
      return;
    }

    DrinkTemplate? template;
    if (_selectedDrinkName != null) {
      template = DrinkDatabase.findByName(_selectedDrinkName!);
    } else {
      final categoryTemplates = DrinkDatabase.getByCategory(_selectedCategory);
      if (categoryTemplates.isNotEmpty) {
        template = categoryTemplates.first;
      }
    }

    if (template != null) {
      _caffeineController.text = template.defaultCaffeine.toString();
    }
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

  Future<void> _saveDrink() async {
    if (!_formKey.currentState!.validate()) return;

    // Additional validation for NEW custom drinks only
    if (_isCustom && _selectedDrinkName == null && _customEmoji == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error, color: Colors.white),
              const SizedBox(width: 8),
              const Text('Please select an icon for your custom drink'),
            ],
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    try {
      final drinkName = _isCustom && _selectedDrinkName == null
          ? _customNameController.text.trim()
          : (_selectedDrinkName ?? _selectedCategory);

      final caffeineAmount = int.tryParse(_caffeineController.text) ?? 0;

      DrinkTemplate? template;

      if (_isCustom && _selectedDrinkName == null) {
        // Creating a NEW custom drink
        template = DrinkTemplate(
          name: drinkName,
          emoji: _customEmoji!,
          defaultCaffeine: caffeineAmount,
          category: 'Custom',
        );
        if (_saveAsTemplate) {
          await DrinkDatabase.addCustomTemplate(template);
        }
      } else {
        // Using existing template (either regular or saved custom)
        template = DrinkDatabase.findByName(drinkName);
      }

      final drink = Drink(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: drinkName,
        caffeineAmount: caffeineAmount,
        emoji: template?.emoji ?? _customEmoji ?? '☕',
        timestamp: _selectedTime,
      );

      await widget.dashboardService.addDrink(drink);

      final message = _isCustom && _saveAsTemplate
          ? '✅ Custom drink saved as template and added!'
          : _isCustom
              ? '✅ Custom drink added!'
              : '✅ Drink added successfully';

      if (mounted) {
        // Navigate back to home page
        Navigator.of(context).pop(true);

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 8),
                Text(message),
              ],
            ),
            backgroundColor: AppTheme.primaryGreen,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error, color: Colors.white),
                const SizedBox(width: 8),
                Text('Failed to save drink: ${e.toString()}'),
              ],
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    }
  }

}