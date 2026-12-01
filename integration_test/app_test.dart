import 'package:contact_app_task/main.dart' as app;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Runs the real app on a phone/emulator and drives the whole flow:
/// add a contact → edit it → delete it → undo.
///
/// Run it with a device connected:
///
///   flutter test integration_test/app_test.dart -d emulator-5554
///
/// The Lottie animations repeat forever, so this file never uses
/// `pumpAndSettle` (it would wait forever). Instead it pumps in small steps and
/// stops as soon as the widget it needs is on screen.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  /// Pumps small frames until [finder] finds something (or 15 s pass).
  Future<void> pumpUntil(
    WidgetTester tester,
    Finder finder, {
    String? what,
    Duration timeout = const Duration(seconds: 15),
  }) async {
    final DateTime end = DateTime.now().add(timeout);
    while (DateTime.now().isBefore(end)) {
      await tester.pump(const Duration(milliseconds: 200));
      if (finder.evaluate().isNotEmpty) return;
    }
    fail('Timed out waiting for ${what ?? finder.toString()}');
  }

  testWidgets('add, edit, delete and undo a contact', (
    WidgetTester tester,
  ) async {
    // Start from an empty list, whatever was saved on the device before.
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    app.main();
    await tester.pump();

    // 1. Splash (2 s) → home screen with the empty state.
    await pumpUntil(
      tester,
      find.text('There is No Contacts Added Here'),
      what: 'the empty state',
    );

    // 2. Add a contact through the "+" sheet.
    await tester.tap(find.byType(FloatingActionButton));
    await pumpUntil(tester, find.text('Enter user'), what: 'the add sheet');

    final Finder fields = find.byType(TextFormField);
    expect(fields, findsNWidgets(3));

    await tester.enterText(fields.at(0), 'Device Test');
    await tester.enterText(fields.at(1), 'device@route.com');
    await tester.enterText(fields.at(2), '+201111111111');
    await tester.pump();

    await tester.tap(find.text('Enter user'));
    await pumpUntil(tester, find.text('Device Test'), what: 'the new card');

    expect(find.text('device@route.com'), findsOneWidget);
    expect(find.text('Contact added'), findsOneWidget);

    // Let the snackbar disappear so it cannot cover anything we tap next.
    await tester.pump(const Duration(seconds: 3));

    // 3. Tap the card → the sheet opens pre-filled for editing.
    await tester.tap(find.text('Device Test'));
    await pumpUntil(tester, find.text('Save changes'), what: 'the edit sheet');

    await tester.enterText(find.byType(TextFormField).at(0), 'Device Test 2');
    await tester.pump();
    await tester.tap(find.text('Save changes'));
    await pumpUntil(
      tester,
      find.text('Device Test 2'),
      what: 'the edited card',
    );

    expect(find.text('Device Test'), findsNothing);
    expect(find.text('Contact updated'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));

    // 4. Delete the card, then press Undo on the snackbar.
    await tester.tap(find.text('Delete'));
    await pumpUntil(
      tester,
      find.text('There is No Contacts Added Here'),
      what: 'the empty state after deleting',
    );
    expect(find.text('Undo'), findsOneWidget);

    // Let the snackbar finish sliding in before tapping its button.
    await tester.pump(const Duration(milliseconds: 700));

    await tester.tap(find.text('Undo'));
    await pumpUntil(
      tester,
      find.text('Contact restored'),
      what: 'the "Contact restored" snackbar',
    );
    expect(find.text('Device Test 2'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));

    // 5. Delete it for real, so the device is left empty.
    await tester.tap(find.text('Delete'));
    await pumpUntil(
      tester,
      find.text('There is No Contacts Added Here'),
      what: 'the empty state at the end',
    );

    // Let the last snackbar timer finish before the test ends.
    await tester.pump(const Duration(seconds: 3));

    // The list saved on the phone is empty too.
    expect(prefs.getString('contacts'), '[]');
  });
}
