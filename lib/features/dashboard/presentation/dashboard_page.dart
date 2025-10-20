import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/drink.dart';
import '../services/dashboard_service.dart';
import 'widgets/greeting_header.dart';
import 'widgets/caffeine_progress_card.dart';
import 'widgets/recent_drinks_section.dart';
import 'widgets/daily_tips_section.dart';
import 'widgets/edit_drink_dialog.dart';
import 'add_drink_page.dart';
import '../../../app/theme.dart';
import '../../settings/providers/settings_provider.dart';

class DashboardPage extends ConsumerStatefulWidget {
  final DashboardService? dashboardService;

  const DashboardPage({super.key, this.dashboardService});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  late final DashboardService _dashboardService;

  @override
  void initState() {
    super.initState();
    _dashboardService = widget.dashboardService ?? DashboardService();
  }

  @override
  Widget build(BuildContext context) {
    final dailyLimit = ref.watch(dailyLimitProvider);
    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<List<dynamic>>(
          future: Future.wait([
            _dashboardService.getTodaysDrinks(),
            _dashboardService.getTotalCaffeineToday(),
          ]),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final todaysDrinks = snapshot.hasData ? snapshot.data![0] as List<Drink> : <Drink>[];
            final totalCaffeine = snapshot.hasData ? snapshot.data![1] as int : 0;

            return CustomScrollView(
              slivers: [
                const SliverToBoxAdapter(
                  child: GreetingHeader(),
                ),
                SliverToBoxAdapter(
                  child: CaffeineProgressCard(
                    currentIntake: totalCaffeine,
                    dailyLimit: dailyLimit,
                  ),
                ),
                const SliverToBoxAdapter(
                  child: SizedBox(height: 20),
                ),
                SliverToBoxAdapter(
                  child: RecentDrinksSection(
                    drinks: todaysDrinks,
                    onDeleteDrink: _deleteDrink,
                    onEditDrink: _editDrink,
                  ),
                ),
                const SliverToBoxAdapter(
                  child: SizedBox(height: 20),
                ),
                const SliverToBoxAdapter(
                  child: DailyTipsSection(),
                ),
                const SliverToBoxAdapter(
                  child: SizedBox(height: 100),
                ),
              ],
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => AddDrinkPage(dashboardService: _dashboardService),
            ),
          );

          // Refresh UI if drink was added
          if (result == true && mounted) {
            setState(() {});
          }
        },
        backgroundColor: AppTheme.primaryGreen,
        foregroundColor: Colors.white,
        tooltip: 'Add Drink',
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }



  Future<void> _deleteDrink(String drinkId) async {
    try {
      await _dashboardService.deleteDrink(drinkId);
      setState(() {});
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete drink: $e')),
        );
      }
    }
  }

  void _editDrink(Drink drink) {
    showDialog(
      context: context,
      builder: (context) => EditDrinkDialog(
        drink: drink,
        onSave: (updatedDrink) async {
          try {
            await _dashboardService.updateDrink(updatedDrink);
            setState(() {});
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Failed to update drink: $e')),
              );
            }
          }
        },
      ),
    );
  }
}