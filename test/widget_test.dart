import 'dart:io';
import 'package:caffeine_tracker/core/database_helper.dart';
import 'package:caffeine_tracker/features/dashboard/models/drink_database.dart';
import 'package:caffeine_tracker/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<void> openApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(430, 932);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(const ProviderScope(child: CaffeineTrackerApp()));
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const notifications = MethodChannel(
    'dexterous.com/flutter/local_notifications',
  );
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
  });
  setUp(() async {
    final dir = await Directory.systemTemp.createTemp('caffeine_test_');
    addTearDown(() async {
      messenger.setMockMethodCallHandler(notifications, null);
      await DatabaseHelper.close();
      await dir.delete(recursive: true);
    });
    await databaseFactory.setDatabasesPath(dir.path);
    await DatabaseHelper.database;
    SharedPreferences.setMockInitialValues({
      'notification_permission_requested': true,
      'notification_permission_granted': true,
    });
    messenger.setMockMethodCallHandler(notifications, (call) async {
      switch (call.method) {
        case 'areNotificationsEnabled':
        case 'canScheduleExactNotifications':
        case 'requestNotificationsPermission':
        case 'initialize':
          return true;
        case 'pendingNotificationRequests':
        case 'getActiveNotifications':
          return [];
        default:
          return null;
      }
    });
    await DrinkDatabase.initialize();
  });

  testWidgets('Main navigation loads correctly', (WidgetTester tester) async {
    await openApp(tester);

    expect(find.textContaining('Good'), findsOneWidget);
    expect(find.text("Today's Drinks ☕"), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.byTooltip('Add Drink'), findsOneWidget);
    expect(find.text('Statistics'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
  });

  testWidgets('Bottom navigation works', (WidgetTester tester) async {
    await openApp(tester);

    await tester.tap(find.byTooltip('Add Drink'));
    await tester.pumpAndSettle();

    expect(find.text('Log your caffeine intake instantly.'), findsOneWidget);
    expect(find.text('Recent Favorites'), findsOneWidget);
  });

  testWidgets('Statistics page loads', (WidgetTester tester) async {
    await openApp(tester);

    await tester.tap(
      find.descendant(
        of: find.byType(BottomNavigationBar),
        matching: find.text('Statistics'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Daily'), findsOneWidget);
    expect(find.text('Weekly'), findsOneWidget);
    expect(find.text('Monthly'), findsOneWidget);
    expect(find.text('Summary'), findsOneWidget);
  });

  testWidgets('Custom drink option shows emoji selector', (
    WidgetTester tester,
  ) async {
    await openApp(tester);

    await tester.tap(find.byTooltip('Add Drink'));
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
    await openApp(tester);

    await tester.tap(
      find.descendant(
        of: find.byType(BottomNavigationBar),
        matching: find.text('History'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('History'), findsAtLeastNWidgets(1));
    expect(find.byIcon(Icons.chevron_left), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right), findsOneWidget);
  });

  testWidgets('History calendar navigation works', (WidgetTester tester) async {
    await openApp(tester);

    await tester.tap(
      find.descendant(
        of: find.byType(BottomNavigationBar),
        matching: find.text('History'),
      ),
    );
    await tester.pumpAndSettle();

    final nextButton = find.byIcon(Icons.chevron_right);
    expect(nextButton, findsOneWidget);

    final prevButton = find.byIcon(Icons.chevron_left);
    expect(prevButton, findsOneWidget);

    final now = DateTime.now();
    final month = DateFormat('MMMM yyyy');
    expect(find.text(month.format(now)), findsOneWidget);
    await tester.tap(nextButton);
    await tester.pumpAndSettle();

    expect(
      find.text(month.format(DateTime(now.year, now.month + 1))),
      findsOneWidget,
    );
    await tester.tap(prevButton);
    await tester.pumpAndSettle();
    expect(find.text(month.format(now)), findsOneWidget);
  });

  testWidgets('History date selection shows summary', (
    WidgetTester tester,
  ) async {
    await openApp(tester);

    await tester.tap(
      find.descendant(
        of: find.byType(BottomNavigationBar),
        matching: find.text('History'),
      ),
    );
    await tester.pumpAndSettle();

    final date = DateTime.now();
    final selected = DateTime(date.year, date.month, date.day == 15 ? 16 : 15);
    final dayCell = find.text(selected.day.toString());

    await tester.tap(dayCell);
    await tester.pumpAndSettle();

    expect(
      find.text(
        "No drinks recorded for ${DateFormat('MMM d, yyyy').format(selected)}",
      ),
      findsOneWidget,
    );
  });
}
