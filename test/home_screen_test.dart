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
    return MaterialApp(theme: AppTheme.dark, home: const HomeScreen());
  }

  testWidgets(
    'shows the empty state and the + button when there are no contacts',
    (WidgetTester tester) async {
      usePhoneScreen(tester);
      SharedPreferences.setMockInitialValues(<String, Object>{});

      await tester.pumpWidget(buildHome());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('There is No Contacts Added Here'), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsOneWidget);
    },
  );

  testWidgets('adds a contact from the sheet and deletes it again', (
    WidgetTester tester,
  ) async {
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

  testWidgets('shows validation errors instead of saving an empty form', (
    WidgetTester tester,
  ) async {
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

  testWidgets('card fades out before it is removed', (
    WidgetTester tester,
  ) async {
    usePhoneScreen(tester);

    SharedPreferences.setMockInitialValues(<String, Object>{
      'contacts': jsonEncode(<Map<String, dynamic>>[
        const Contact(
          id: 'solo',
          name: 'Solo User',
          email: 'solo@route.com',
          phone: '+201000000001',
        ).toJson(),
      ]),
    });

    await tester.pumpWidget(buildHome());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Solo User'), findsOneWidget);

    await tester.tap(find.text('Delete'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // Still in the tree, but fading out.
    expect(find.text('Solo User'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 500));

    // Now it is gone and the empty state is back.
    expect(find.text('There is No Contacts Added Here'), findsOneWidget);

    // Let the snackbar timer finish.
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('tapping a card opens the sheet pre-filled and saves changes', (
    WidgetTester tester,
  ) async {
    usePhoneScreen(tester);

    SharedPreferences.setMockInitialValues(<String, Object>{
      'contacts': jsonEncode(<Map<String, dynamic>>[
        const Contact(
          id: 'edit-me',
          name: 'Old Name',
          email: 'old@route.com',
          phone: '+201000000000',
        ).toJson(),
      ]),
    });

    await tester.pumpWidget(buildHome());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Old Name'), findsOneWidget);

    // Tap the card itself (not the Delete button).
    await tester.tap(find.text('Old Name'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    // Edit mode: the button changes and the fields are pre-filled.
    expect(find.text('Save changes'), findsOneWidget);
    expect(find.text('Enter user'), findsNothing);
    expect(find.widgetWithText(TextFormField, 'Old Name'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'old@route.com'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'New Name');
    await tester.pump();

    await tester.tap(find.text('Save changes'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('New Name'), findsOneWidget);
    expect(find.text('Old Name'), findsNothing);
    expect(find.text('Contact updated'), findsOneWidget);

    // Let the snackbar timer finish.
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('undo brings a deleted contact back in the same place', (
    WidgetTester tester,
  ) async {
    usePhoneScreen(tester);

    SharedPreferences.setMockInitialValues(<String, Object>{
      'contacts': jsonEncode(<Map<String, dynamic>>[
        const Contact(
          id: 'first',
          name: 'First User',
          email: 'first@route.com',
          phone: '+201000000001',
        ).toJson(),
        const Contact(
          id: 'second',
          name: 'Second User',
          email: 'second@route.com',
          phone: '+201000000002',
        ).toJson(),
      ]),
    });

    await tester.pumpWidget(buildHome());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Delete the first card (the Delete buttons are in card order).
    await tester.tap(find.text('Delete').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('First User'), findsNothing);
    expect(find.text('Second User'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);

    // Tap Undo on the snackbar.
    await tester.tap(find.text('Undo'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('First User'), findsOneWidget);
    expect(find.text('Contact restored'), findsOneWidget);

    // Let the snackbar timer finish.
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('the red button in the full list asks before deleting all', (
    WidgetTester tester,
  ) async {
    usePhoneScreen(tester);

    final List<Map<String, dynamic>> saved =
        List<Map<String, dynamic>>.generate(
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

    // The red trash button is there instead of the "+".
    expect(find.byIcon(Icons.add), findsNothing);
    expect(find.byIcon(Icons.delete_outline), findsOneWidget);

    // Cancel keeps every contact.
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Delete all contacts?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('User 0'), findsOneWidget);

    // Confirm and the list is empty again.
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Delete all'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('There is No Contacts Added Here'), findsOneWidget);
    expect(find.text('All contacts deleted'), findsOneWidget);

    // Let the snackbar timer finish.
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets(
    'swaps the + button for a red delete button when the list is full',
    (WidgetTester tester) async {
      usePhoneScreen(tester);

      final List<Map<String, dynamic>> saved =
          List<Map<String, dynamic>>.generate(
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
      expect(find.byIcon(Icons.add), findsNothing);
      expect(find.byType(FloatingActionButton), findsOneWidget);
    },
  );
}
