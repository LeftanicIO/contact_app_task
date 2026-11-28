import 'dart:convert';

import 'package:contact_app_task/core/theme/app_theme.dart';
import 'package:contact_app_task/models/contact.dart';
import 'package:contact_app_task/screens/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tests for the home screen: the empty state, adding a contact and deleting it.
///
/// The Lottie animations repeat forever, so we never use `pumpAndSettle`
/// (it would wait forever). Instead we pump fixed amounts of time.
void main() {
  /// Makes the test window look like a phone (400 x 900 logical pixels).
  void usePhoneScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(1200, 2700);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  /// The app with only the home screen (no splash delay).
  Widget buildHome() {
    return MaterialApp(
      theme: AppTheme.dark,
      home: const HomeScreen(),
    );
  }

  testWidgets('shows the empty state and the + button when there are no contacts',
      (WidgetTester tester) async {
    usePhoneScreen(tester);
    SharedPreferences.setMockInitialValues(<String, Object>{});

    await tester.pumpWidget(buildHome());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('There is No Contacts Added Here'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });

  testWidgets('adds a contact from the sheet and deletes it again',
      (WidgetTester tester) async {
    usePhoneScreen(tester);
    SharedPreferences.setMockInitialValues(<String, Object>{});

    await tester.pumpWidget(buildHome());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // 1. Open the "add contact" sheet.
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Enter user'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(3));

    // 2. Fill in the three fields.
    final Finder fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Test User');
    await tester.enterText(fields.at(1), 'test@route.com');
    await tester.enterText(fields.at(2), '+201000000000');
    await tester.pump();

    // 3. Save.
    await tester.tap(find.text('Enter user'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Test User'), findsOneWidget);
    expect(find.text('test@route.com'), findsOneWidget);
    expect(find.text('Contact added'), findsOneWidget);

    // 4. Delete the contact.
    await tester.tap(find.text('Delete'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('There is No Contacts Added Here'), findsOneWidget);

    // Let the snackbar timers finish before the test ends.
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('shows validation errors instead of saving an empty form',
      (WidgetTester tester) async {
    usePhoneScreen(tester);
    SharedPreferences.setMockInitialValues(<String, Object>{});

    await tester.pumpWidget(buildHome());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    // Tap "Enter user" without typing anything.
    await tester.tap(find.text('Enter user'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Please enter a name'), findsOneWidget);
    expect(find.text('Please enter an email'), findsOneWidget);
    expect(find.text('Please enter a phone number'), findsOneWidget);

    // The sheet is still open and nothing was saved.
    expect(find.text('Enter user'), findsOneWidget);
  });

  testWidgets('hides the + button when the list is full (6 contacts)',
      (WidgetTester tester) async {
    usePhoneScreen(tester);

    final List<Map<String, dynamic>> saved = List<Map<String, dynamic>>.generate(
      6,
      (int index) => Contact(
        id: '$index',
        name: 'User $index',
        email: 'user$index@route.com',
        phone: '+20100000000$index',
      ).toJson(),
    );
    SharedPreferences.setMockInitialValues(<String, Object>{
      'contacts': jsonEncode(saved),
    });

    await tester.pumpWidget(buildHome());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('User 0'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);
  });
}
