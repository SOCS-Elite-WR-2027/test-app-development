import 'package:flutter_test/flutter_test.dart';
import 'package:remind_me_there/app.dart';

void main() {
  testWidgets(
      'Splash transitions to login, guest enters main 5-tab navigation',
      (WidgetTester tester) async {
    await tester.pumpWidget(const RemindMeThereApp());

    // Splash screen visible initially
    expect(find.text('RemindMeThere'), findsOneWidget);
    expect(find.text('Right place. Right moment.'), findsOneWidget);

    // Advance past splash delay + transition to LoginScreen
    await tester.pump(const Duration(milliseconds: 2500));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Continue as Guest'), findsOneWidget);

    // Continue as guest into MainShell
    await tester.tap(find.text('Continue as Guest'));
    await tester.pumpAndSettle();

    // Dashboard (default)
    expect(find.text('Upcoming Reminders'), findsOneWidget);

    // My Reminders
    await tester.tap(find.text('Reminders'));
    await tester.pumpAndSettle();
    expect(find.text('My Reminders'), findsOneWidget);
    expect(find.text('No active reminders'), findsOneWidget);

    // Map
    await tester.tap(find.text('Map'));
    await tester.pumpAndSettle();
    expect(find.text('Saved Places'), findsOneWidget);

    // Shared Reminders
    await tester.tap(find.text('Shared'));
    await tester.pumpAndSettle();
    expect(find.text('No shared reminders yet'), findsOneWidget);

    // Profile
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Appearance'), findsOneWidget);
  });
}
