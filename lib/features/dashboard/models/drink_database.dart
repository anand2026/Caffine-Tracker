class DrinkTemplate {
  final String name;
  final String emoji;
  final int defaultCaffeine;
  final String category;

  const DrinkTemplate({
    required this.name,
    required this.emoji,
    required this.defaultCaffeine,
    required this.category,
  });
}

class DrinkDatabase {
  static final List<DrinkTemplate> _customTemplates = [];

  static const List<DrinkTemplate> templates = [
    DrinkTemplate(
      name: 'Coffee',
      emoji: '☕',
      defaultCaffeine: 95,
      category: 'Coffee',
    ),
    DrinkTemplate(
      name: 'Espresso',
      emoji: '☕',
      defaultCaffeine: 63,
      category: 'Coffee',
    ),
    DrinkTemplate(
      name: 'Cappuccino',
      emoji: '☕',
      defaultCaffeine: 75,
      category: 'Coffee',
    ),
    DrinkTemplate(
      name: 'Latte',
      emoji: '☕',
      defaultCaffeine: 75,
      category: 'Coffee',
    ),
    DrinkTemplate(
      name: 'Green Tea',
      emoji: '🍵',
      defaultCaffeine: 47,
      category: 'Tea',
    ),
    DrinkTemplate(
      name: 'Black Tea',
      emoji: '🍵',
      defaultCaffeine: 55,
      category: 'Tea',
    ),
    DrinkTemplate(
      name: 'Iced Tea',
      emoji: '🧊',
      defaultCaffeine: 47,
      category: 'Tea',
    ),
    DrinkTemplate(
      name: 'Energy Drink',
      emoji: '⚡',
      defaultCaffeine: 80,
      category: 'Energy Drink',
    ),
    DrinkTemplate(
      name: 'Red Bull',
      emoji: '⚡',
      defaultCaffeine: 80,
      category: 'Energy Drink',
    ),
    DrinkTemplate(
      name: 'Monster',
      emoji: '⚡',
      defaultCaffeine: 160,
      category: 'Energy Drink',
    ),
    DrinkTemplate(
      name: 'Coca Cola',
      emoji: '🥤',
      defaultCaffeine: 34,
      category: 'Soda',
    ),
    DrinkTemplate(
      name: 'Pepsi',
      emoji: '🥤',
      defaultCaffeine: 38,
      category: 'Soda',
    ),
    DrinkTemplate(
      name: 'Mountain Dew',
      emoji: '🥤',
      defaultCaffeine: 54,
      category: 'Soda',
    ),
  ];

  static const List<String> categories = [
    'Coffee',
    'Tea',
    'Energy Drink',
    'Soda',
    'Custom',
  ];

  static const List<DrinkTemplate> recentFavorites = [
    DrinkTemplate(
      name: 'Coffee',
      emoji: '☕',
      defaultCaffeine: 95,
      category: 'Coffee',
    ),
    DrinkTemplate(
      name: 'Green Tea',
      emoji: '🍵',
      defaultCaffeine: 47,
      category: 'Tea',
    ),
    DrinkTemplate(
      name: 'Energy Drink',
      emoji: '⚡',
      defaultCaffeine: 80,
      category: 'Energy Drink',
    ),
    DrinkTemplate(
      name: 'Coca Cola',
      emoji: '🥤',
      defaultCaffeine: 34,
      category: 'Soda',
    ),
  ];

  static List<DrinkTemplate> getAllTemplates() {
    return [...templates, ..._customTemplates];
  }

  static List<DrinkTemplate> getByCategory(String category) {
    if (category == 'Custom') {
      return _customTemplates;
    }
    final allTemplates = getAllTemplates();
    return allTemplates.where((template) => template.category == category).toList();
  }

  static DrinkTemplate? findByName(String name) {
    try {
      final allTemplates = getAllTemplates();
      return allTemplates.firstWhere((template) => template.name == name);
    } catch (e) {
      return null;
    }
  }

  static void addCustomTemplate(DrinkTemplate template) {
    final existingIndex = _customTemplates.indexWhere((t) => t.name == template.name);
    if (existingIndex != -1) {
      _customTemplates[existingIndex] = template;
    } else {
      _customTemplates.add(template);
    }
  }

  static List<DrinkTemplate> getCustomTemplates() {
    return List.from(_customTemplates);
  }

  static void removeCustomTemplate(String name) {
    _customTemplates.removeWhere((template) => template.name == name);
  }
}