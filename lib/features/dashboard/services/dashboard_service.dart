import 'package:shared_preferences/shared_preferences.dart';
import '../models/drink.dart';
import '../../notifications/services/notification_service.dart';

class DashboardService {
  Future<List<Drink>> getTodaysDrinks() async {
    try {
      return await Drink.getTodaysDrinks();
    } catch (e) {
      return [];
    }
  }

  Future<int> getTotalCaffeineToday() async {
    try {
      final todaysDrinks = await getTodaysDrinks();
      return todaysDrinks.fold<int>(0, (sum, drink) => sum + (drink.caffeineAmount ?? 0));
    } catch (e) {
      return 0;
    }
  }

  Future<void> addDrink(Drink drink) async {
    try {
      await drink.save();

      final prefs = await SharedPreferences.getInstance();
      final newTotalCaffeine = await getTotalCaffeineToday();
      await prefs.setInt('today_total_caffeine', newTotalCaffeine);

      final dailyLimit = prefs.getInt('daily_limit_mg') ?? 400;
      final percentage = newTotalCaffeine / dailyLimit;

      if (percentage >= 0.8) {
        await NotificationService().showLimitNearAlert(newTotalCaffeine, dailyLimit);
      }

      final now = DateTime.now();
      if (now.hour >= 18) {
        await NotificationService().scheduleEveningReminder();
      }
      if (now.hour >= 21) {
        await NotificationService().scheduleDailySummary();
      }
    } catch (e) {
      throw Exception('Failed to add drink: $e');
    }
  }

  Future<void> deleteDrink(String drinkId) async {
    try {
      final drink = Drink(id: drinkId);
      await drink.delete();
    } catch (e) {
      throw Exception('Failed to delete drink: $e');
    }
  }

  Future<void> updateDrink(Drink updatedDrink) async {
    try {
      await updatedDrink.save();
    } catch (e) {
      throw Exception('Failed to update drink: $e');
    }
  }

  Future<List<Drink>> getAllDrinks() async {
    try {
      return await Drink.getAll();
    } catch (e) {
      return [];
    }
  }
}