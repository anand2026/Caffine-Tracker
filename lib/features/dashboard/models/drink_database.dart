import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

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

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'emoji': emoji,
      'defaultCaffeine': defaultCaffeine,
      'category': category,
    };
  }

  factory DrinkTemplate.fromJson(Map<String, dynamic> json) {
    return DrinkTemplate(
      name: json['name'] as String,
      emoji: json['emoji'] as String,
      defaultCaffeine: json['defaultCaffeine'] as int,
      category: json['category'] as String,
    );
  }
}

class DrinkDatabase {
  static final List<DrinkTemplate> _customTemplates = [];
  static const String _customTemplatesKey = 'custom_drink_templates';
  static bool _isInitialized = false;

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

  static Future<void> initialize() async {
    if (_isInitialized) return;
    await _loadCustomTemplates();
    _isInitialized = true;
  }

  static Future<void> _loadCustomTemplates() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? templatesJson = prefs.getString(_customTemplatesKey);

      if (templatesJson != null) {
        final List<dynamic> decoded = jsonDecode(templatesJson);
        _customTemplates.clear();
        _customTemplates.addAll(
          decoded.map((json) => DrinkTemplate.fromJson(json)).toList(),
        );
      }
    } catch (e) {
      // Ignore errors, just start with empty list
    }
  }

  static Future<void> _saveCustomTemplates() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<Map<String, dynamic>> jsonList =
          _customTemplates.map((template) => template.toJson()).toList();
      await prefs.setString(_customTemplatesKey, jsonEncode(jsonList));
    } catch (e) {
      // Ignore save errors
    }
  }

  static Future<void> addCustomTemplate(DrinkTemplate template) async {
    final existingIndex = _customTemplates.indexWhere((t) => t.name == template.name);
    if (existingIndex != -1) {
      _customTemplates[existingIndex] = template;
    } else {
      _customTemplates.add(template);
    }
    await _saveCustomTemplates();
  }

  static List<DrinkTemplate> getCustomTemplates() {
    return List.from(_customTemplates);
  }

  static Future<void> removeCustomTemplate(String name) async {
    _customTemplates.removeWhere((template) => template.name == name);
    await _saveCustomTemplates();
  }
}