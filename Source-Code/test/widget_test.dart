import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remind_me_there/app.dart';
import 'package:remind_me_there/providers/reminder_provider.dart';
import 'package:remind_me_there/screens/login_screen.dart';
import 'package:remind_me_there/screens/register_screen.dart';
import 'package:remind_me_there/services/auth_service.dart';
import 'package:remind_me_there/theme/app_theme.dart';

void main() {
  testWidgets(
      'Splash transitions to login, guest enters main 5-tab navigation',
      (WidgetTester tester) async {
    await tester.pumpWidget(const RemindMeThereApp());

    expect(find.text('RemindMeThere'), findsOneWidget);
    expect(find.text('Right place. Right moment.'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2500));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Continue as Guest'), findsOneWidget);

    await tester.ensureVisible(find.text('Continue as Guest'));
    await tester.tap(find.text('Continue as Guest'));
    await tester.pumpAndSettle();

    expect(find.text('Upcoming Reminders'), findsOneWidget);

    await tester.tap(find.text('Reminders'));
    await tester.pumpAndSettle();
    expect(find.text('My Reminders'), findsOneWidget);
    expect(find.text('No active reminders'), findsOneWidget);

    await tester.tap(find.text('Map'));
    await tester.pumpAndSettle();
    expect(find.text('Saved Places'), findsOneWidget);

    await tester.tap(find.text('Shared'));
    await tester.pumpAndSettle();
    expect(find.text('No shared reminders yet'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Theme'), findsOneWidget);
    expect(find.text('Notification Preferences'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Account Settings'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Account Settings'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Logout'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Logout'), findsOneWidget);
  });

  testWidgets('LoginScreen validates email/password and supports controls',
      (WidgetTester tester) async {
    final provider = ReminderProvider();
    await provider.initialize();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: LoginScreen(provider: provider),
      ),
    );

    // Empty submit triggers validation errors
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    expect(find.text('Email address is required.'), findsOneWidget);
    expect(find.text('Password is required.'), findsOneWidget);

    // Invalid email and short password
    await tester.enterText(find.byType(TextFormField).at(0), 'not-an-email');
    await tester.enterText(find.byType(TextFormField).at(1), '123');
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(
      find.text('Password must be at least 6 characters.'),
      findsOneWidget,
    );

    // Show password toggle
    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);

    // Remember me toggle
    final checkbox = tester.widget<Checkbox>(find.byType(Checkbox));
    expect(checkbox.value, isTrue);
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isFalse);

    // Forgot password dialog opens and closes
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();
    expect(find.text('Reset password'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    // Valid credentials submit and navigate to Dashboard
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'alex@remindmethere.app',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
    await tester.tap(find.text('Login'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.text('Upcoming Reminders'), findsOneWidget);

    provider.dispose();
  });

  testWidgets('RegisterScreen validates inputs and links back to login',
      (WidgetTester tester) async {
    final provider = ReminderProvider();
    await provider.initialize();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: RegisterScreen(provider: provider),
      ),
    );

    // Empty submit triggers all field errors
    await tester.ensureVisible(find.text('Create Account'));
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();
    expect(find.text('Full name is required.'), findsOneWidget);
    expect(find.text('Email address is required.'), findsOneWidget);
    expect(find.text('Password is required.'), findsOneWidget);
    expect(find.text('Please confirm your password.'), findsOneWidget);

    // Password missing number + mismatched confirm password
    await tester.enterText(find.byType(TextFormField).at(0), 'Alex Morgan');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'alex@remindmethere.app',
    );
    await tester.enterText(find.byType(TextFormField).at(2), 'abcdef');
    await tester.enterText(find.byType(TextFormField).at(3), 'different1');
    await tester.pumpAndSettle();
    expect(
      find.text('Include at least one letter and one number.'),
      findsOneWidget,
    );
    expect(find.text('Passwords do not match.'), findsOneWidget);

    // Valid inputs create account and enter Dashboard
    await tester.enterText(find.byType(TextFormField).at(2), 'Secure123!');
    await tester.enterText(find.byType(TextFormField).at(3), 'Secure123!');
    await tester.pumpAndSettle();
    expect(find.text('Strength: Strong'), findsOneWidget);

    await tester.ensureVisible(find.text('Create Account'));
    await tester.tap(find.text('Create Account'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.text('Upcoming Reminders'), findsOneWidget);

    provider.dispose();
  });

  test('DemoAuthService handles auth flows without storing passwords',
      () async {
    final service = DemoAuthService(simulatedDelay: Duration.zero);
    expect(service.isDemoMode, isTrue);
    expect(service.currentUser, isNull);

    final registered = await service.register(
      fullName: 'Jordan Lee',
      email: 'Jordan@Example.com',
      password: 'Password1!',
    );
    expect(registered.displayName, 'Jordan Lee');
    expect(registered.email, 'jordan@example.com');
    expect(registered.isDemoMode, isTrue);
    expect(registered.toJson().containsKey('password'), isFalse);

    // Duplicate email throws AuthException
    expect(
      () => service.register(
        fullName: 'Another User',
        email: 'jordan@example.com',
        password: 'Password2!',
      ),
      throwsA(isA<AuthException>()),
    );

    // Sign out and sign back in
    await service.signOut();
    expect(service.currentUser, isNull);

    final signedIn = await service.signIn(
      email: 'jordan@example.com',
      password: 'any-valid-password',
      rememberMe: true,
    );
    expect(signedIn.displayName, 'Jordan Lee');
    expect(signedIn.rememberMe, isTrue);
    expect(signedIn.toJson().containsKey('password'), isFalse);

    // Guest session
    final guest = await service.continueAsGuest();
    expect(guest.isGuest, isTrue);

    // Password reset validates email
    await service.sendPasswordReset('jordan@example.com');
    expect(
      () => service.sendPasswordReset('invalid-email'),
      throwsA(isA<AuthException>()),
    );
  });
}
