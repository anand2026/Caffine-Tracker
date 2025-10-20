import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:caffeine_tracker/main.dart';

void main() {
  testWidgets('Main navigation loads correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const CaffeineTrackerApp());

    expect(find.textContaining('Good'), findsOneWidget);
    expect(find.text("Today's Drinks ☕"), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Add Drink'), findsOneWidget);
    expect(find.text('Statistics'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
  });

  testWidgets('Bottom navigation works', (WidgetTester tester) async {
    await tester.pumpWidget(const CaffeineTrackerApp());

    await tester.tap(find.text('Add Drink'));
    await tester.pumpAndSettle();

    expect(find.text('Log your caffeine intake instantly.'), findsOneWidget);
    expect(find.text('Recent Favorites'), findsOneWidget);
  });

  testWidgets('Statistics page loads', (WidgetTester tester) async {
    await tester.pumpWidget(const CaffeineTrackerApp());

    await tester.tap(find.text('Statistics'));
    await tester.pumpAndSettle();

    expect(find.text('Daily'), findsOneWidget);
    expect(find.text('Weekly'), findsOneWidget);
    expect(find.text('Monthly'), findsOneWidget);
    expect(find.text('Summary'), findsOneWidget);
  });

  testWidgets('Custom drink option shows emoji selector', (WidgetTester tester) async {
    await tester.pumpWidget(const CaffeineTrackerApp());

    await tester.tap(find.text('Add Drink'));
    await tester.pumpAndSettle();

    final dropdown = find.byType(DropdownButtonFormField<String>).first;
    await tester.tap(dropdown);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Custom').last);
    await tester.pumpAndSettle();

    expect(find.text('Custom Drink Name'), findsOneWidget);
    expect(find.text('Select Icon'), findsOneWidget);
    expect(find.text('Save as template for future use'), findsOneWidget);
  });

  testWidgets('History page loads correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const CaffeineTrackerApp());

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();

    expect(find.text('History'), findsAtLeastNWidgets(1));
    expect(find.byIcon(Icons.chevron_left), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right), findsOneWidget);
  });

  testWidgets('History calendar navigation works', (WidgetTester tester) async {
    await tester.pumpWidget(const CaffeineTrackerApp());

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();

    final nextButton = find.byIcon(Icons.chevron_right);
    expect(nextButton, findsOneWidget);

    final prevButton = find.byIcon(Icons.chevron_left);
    expect(prevButton, findsOneWidget);

    await tester.tap(nextButton);
    await tester.pumpAndSettle();

    await tester.tap(prevButton);
    await tester.pumpAndSettle();
  });

  testWidgets('History date selection shows summary', (WidgetTester tester) async {
    await tester.pumpWidget(const CaffeineTrackerApp());

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();

    final today = DateTime.now().day.toString();
    final todayFinder = find.text(today).first;

    await tester.tap(todayFinder);
    await tester.pumpAndSettle();

    expect(find.text('No caffeine intake recorded'), findsOneWidget);
  });
}
