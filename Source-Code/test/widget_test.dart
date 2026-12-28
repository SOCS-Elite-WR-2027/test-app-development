import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:remind_me_there/app.dart';
import 'package:remind_me_there/models/place.dart';
import 'package:remind_me_there/models/reminder.dart';
import 'package:remind_me_there/providers/reminder_provider.dart';
import 'package:remind_me_there/screens/add_edit_reminder_screen.dart';
import 'package:remind_me_there/screens/analytics_screen.dart';
import 'package:remind_me_there/screens/calendar_screen.dart';
import 'package:remind_me_there/screens/home_screen.dart';
import 'package:remind_me_there/screens/login_screen.dart';
import 'package:remind_me_there/screens/map_screen.dart';
import 'package:remind_me_there/screens/register_screen.dart';
import 'package:remind_me_there/screens/settings_screen.dart';
import 'package:remind_me_there/screens/shared_reminders_screen.dart';
import 'package:remind_me_there/services/auth_service.dart';
import 'package:remind_me_there/services/geofence_service.dart';
import 'package:remind_me_there/services/location_permission_service.dart';
import 'package:remind_me_there/services/notification_service.dart';
import 'package:remind_me_there/theme/app_theme.dart';
import 'package:remind_me_there/utils/reminder_filter.dart';
import 'package:remind_me_there/widgets/location_permission_banner.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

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

    expect(find.text('Enable location access'), findsOneWidget);
    expect(find.text('Reminder Statistics'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Upcoming Reminders'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Upcoming Reminders'), findsOneWidget);

    await tester.tap(find.text('Reminders'));
    await tester.pumpAndSettle();
    expect(find.text('My Reminders'), findsOneWidget);
    expect(find.text('No active reminders'), findsOneWidget);

    await tester.tap(find.text('Map'));
    await tester.pumpAndSettle();
    expect(find.text('Current Location'), findsOneWidget);

    await tester.tap(find.text('Shared'));
    await tester.pumpAndSettle();
    expect(find.text('Shared with family & friends'), findsOneWidget);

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
    expect(find.text('Enable location access'), findsOneWidget);
    expect(find.text('Reminder Statistics'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Upcoming Reminders'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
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
    expect(find.text('Enable location access'), findsOneWidget);
    expect(find.text('Reminder Statistics'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Upcoming Reminders'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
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

  testWidgets('AddEditReminderScreen validates required fields',
      (WidgetTester tester) async {
    final provider = ReminderProvider();
    await provider.initialize();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: AddEditReminderScreen(provider: provider),
      ),
    );

    await tester.scrollUntilVisible(
      find.text('Save Reminder'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Save Reminder'));
    await tester.pumpAndSettle();

    // Scroll back up to check validation messages
    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, 1200),
    );
    await tester.pumpAndSettle();

    expect(find.text('Task title is required.'), findsOneWidget);
    expect(find.text('Date is required.'), findsOneWidget);
    expect(find.text('Time is required.'), findsOneWidget);
    expect(find.text('Please select or enter a location.'), findsOneWidget);

    provider.dispose();
  });

  testWidgets(
      'HomeScreen renders reminder cards with title, location, date, time, priority and status',
      (WidgetTester tester) async {
    final provider = ReminderProvider();
    await provider.initialize();
    await provider.addPlace(
      Place(
        id: 'p1',
        name: 'Central Market',
        createdAt: DateTime(2026, 12, 28),
      ),
    );
    await provider.addReminder(
      Reminder(
        id: 'r1',
        title: 'Pick up fresh coffee',
        placeId: 'p1',
        trigger: ReminderTrigger.arrive,
        priority: ReminderPriority.high,
        scheduledAt: DateTime(2026, 12, 29, 9, 30),
        createdAt: DateTime(2026, 12, 28),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: ListenableBuilder(
            listenable: provider,
            builder: (context, _) => HomeScreen(provider: provider),
          ),
        ),
      ),
    );

    expect(find.text('Pick up fresh coffee'), findsOneWidget);
    expect(find.text('Arrive · Central Market (200 m)'), findsOneWidget);
    expect(find.text('29/12/2026'), findsOneWidget);
    expect(find.text('09:30'), findsOneWidget);
    expect(find.text('High'), findsWidgets);
    expect(find.text('Active'), findsOneWidget);

    // Complete reminder via menu
    await tester.tap(find.byIcon(Icons.more_vert_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Complete'));
    await tester.pumpAndSettle();
    expect(provider.activeReminders, isEmpty);
    expect(provider.completedReminders.length, 1);

    // Restore reminder via Undo snackbar
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(provider.activeReminders.length, 1);

    // Delete reminder with confirmation dialog
    await tester.tap(find.byIcon(Icons.more_vert_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete reminder?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(provider.reminders, isEmpty);

    provider.dispose();
  });

  test('ReminderFilter filters by status, high priority, location, date and search',
      () {
    final places = [
      Place(id: 'p1', name: 'Office', createdAt: DateTime(2026, 12, 28)),
      Place(id: 'p2', name: 'Market', createdAt: DateTime(2026, 12, 28)),
    ];
    final reminders = [
      Reminder(
        id: 'r1',
        title: 'Submit report',
        placeId: 'p1',
        priority: ReminderPriority.high,
        scheduledAt: DateTime(2026, 12, 29, 9, 0),
        isCompleted: false,
        createdAt: DateTime(2026, 12, 28),
      ),
      Reminder(
        id: 'r2',
        title: 'Buy milk',
        placeId: 'p2',
        priority: ReminderPriority.low,
        scheduledAt: DateTime(2026, 12, 30, 18, 0),
        isCompleted: true,
        createdAt: DateTime(2026, 12, 28),
      ),
    ];

    expect(
      ReminderFilter.apply(
        reminders: reminders,
        places: places,
        status: ReminderStatusFilter.pending,
      ).map((r) => r.id),
      ['r1'],
    );

    expect(
      ReminderFilter.apply(
        reminders: reminders,
        places: places,
        status: ReminderStatusFilter.completed,
      ).map((r) => r.id),
      ['r2'],
    );

    expect(
      ReminderFilter.apply(
        reminders: reminders,
        places: places,
        highPriorityOnly: true,
      ).map((r) => r.id),
      ['r1'],
    );

    expect(
      ReminderFilter.apply(
        reminders: reminders,
        places: places,
        placeId: 'p2',
      ).map((r) => r.id),
      ['r2'],
    );

    expect(
      ReminderFilter.apply(
        reminders: reminders,
        places: places,
        date: DateTime(2026, 12, 29),
      ).map((r) => r.id),
      ['r1'],
    );

    expect(
      ReminderFilter.apply(
        reminders: reminders,
        places: places,
        query: 'market',
      ).map((r) => r.id),
      ['r2'],
    );
  });

  testWidgets(
      'LocationPermissionBanner explains rationale and handles denied/permanentlyDenied',
      (WidgetTester tester) async {
    final provider = ReminderProvider();
    await provider.initialize();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: ListenableBuilder(
            listenable: provider,
            builder: (context, _) =>
                LocationPermissionBanner(provider: provider),
          ),
        ),
      ),
    );

    // Unknown -> tap Enable -> shows rationale dialog -> Allow -> granted
    expect(find.text('Enable location access'), findsOneWidget);
    await tester.tap(find.text('Enable'));
    await tester.pumpAndSettle();
    expect(find.text('Why RemindMeThere needs location'), findsOneWidget);
    await tester.tap(find.text('Allow Location'));
    await tester.pumpAndSettle();
    expect(find.text('Location permission active'), findsOneWidget);

    // Denied state
    provider.setLocationPermissionStatus(LocationPermissionStatus.denied);
    await tester.pumpAndSettle();
    expect(find.text('Location permission denied'), findsOneWidget);

    // Permanently denied state
    provider.setLocationPermissionStatus(
      LocationPermissionStatus.permanentlyDenied,
    );
    await tester.pumpAndSettle();
    expect(find.text('Location permanently denied'), findsOneWidget);
    expect(find.text('Open Settings'), findsOneWidget);

    provider.dispose();
  });

  testWidgets('MapScreen fetches and displays current address and coordinates',
      (WidgetTester tester) async {
    final provider = ReminderProvider();
    await provider.initialize();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: ListenableBuilder(
            listenable: provider,
            builder: (context, _) => MapScreen(provider: provider),
          ),
        ),
      ),
    );

    expect(find.text('Current Location'), findsOneWidget);
    await tester.tap(find.text('Get Location'));
    await tester.pumpAndSettle();

    expect(
      find.text('MG Road, Bengaluru, Karnataka 560001'),
      findsOneWidget,
    );
    expect(find.text('Coordinates: 12.97160, 77.59460'), findsOneWidget);

    // Tap on the interactive map to place a marker
    await tester.scrollUntilVisible(
      find.text('Tap anywhere on map to place a marker'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Tap anywhere on map to place a marker'));
    await tester.pumpAndSettle();
    expect(find.text('Selected'), findsOneWidget);
    expect(find.textContaining('Save Marker'), findsOneWidget);

    provider.dispose();
  });

  test('SimulatedGeofenceService triggers arrive/leave and uses balancedPower',
      () async {
    final geofence = SimulatedGeofenceService();
    final office = Place(
      id: 'office',
      name: 'Office',
      latitude: 12.9716,
      longitude: 77.5946,
      radiusMeters: 200,
      createdAt: DateTime(2026, 12, 28),
    );
    final arriveReminder = Reminder(
      id: 'r-arrive',
      title: 'Clock in',
      placeId: 'office',
      trigger: ReminderTrigger.arrive,
      createdAt: DateTime(2026, 12, 28),
    );
    final leaveReminder = Reminder(
      id: 'r-leave',
      title: 'Lock desk',
      placeId: 'office',
      trigger: ReminderTrigger.leave,
      createdAt: DateTime(2026, 12, 28),
    );

    await geofence.startMonitoring([office]);
    expect(geofence.monitoringMode, GeofenceMonitoringMode.balancedPower);
    expect(geofence.monitoringMode.distanceFilterMeters, 100);

    // Move inside office -> arrive triggers
    final onArrive = await geofence.evaluatePosition(
      latitude: 12.9716,
      longitude: 77.5946,
      places: [office],
      reminders: [arriveReminder, leaveReminder],
    );
    expect(onArrive.map((r) => r.id), ['r-arrive']);

    // Move far away -> leave triggers
    final onLeave = await geofence.evaluatePosition(
      latitude: 13.0500,
      longitude: 77.6500,
      places: [office],
      reminders: [arriveReminder, leaveReminder],
    );
    expect(onLeave.map((r) => r.id), ['r-leave']);

    // Duplicate trigger within cooldown is prevented
    final duplicate = await geofence.simulateEvent(
      place: office,
      trigger: ReminderTrigger.arrive,
      reminders: [arriveReminder],
    );
    expect(duplicate, isEmpty);
  });

  test('NotificationService requests permission, shows alert and emits tap',
      () async {
    final notifications = LogNotificationService();
    await notifications.initialize();

    expect(
      await notifications.checkPermission(),
      NotificationPermissionStatus.unknown,
    );
    expect(
      await notifications.requestPermission(),
      NotificationPermissionStatus.granted,
    );

    final reminder = Reminder(
      id: 'n1',
      title: 'Pick up parcel',
      trigger: ReminderTrigger.arrive,
      createdAt: DateTime(2026, 12, 28),
    );

    final tappedIds = <String>[];
    final sub = notifications.onNotificationTap.listen(tappedIds.add);

    await notifications.showReminderAlert(reminder, placeName: 'Post Office');
    expect(notifications.history.length, 1);
    expect(notifications.history.first.body, 'Arrived at Post Office');

    notifications.simulateTap('n1');
    await Future<void>.delayed(Duration.zero);
    expect(tappedIds, ['n1']);

    await sub.cancel();
    notifications.dispose();
  });

  testWidgets('SharedRemindersScreen displays ownership, status and creates invite',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(body: SharedRemindersScreen()),
      ),
    );

    expect(find.text('Pick up groceries & milk'), findsOneWidget);
    expect(find.text('Accepted'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);

    await tester.tap(find.text('Invite'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'Bring snacks');
    await tester.enterText(find.byType(TextFormField).at(1), 'Bakery');
    await tester.enterText(find.byType(TextFormField).at(2), 'Sam');
    await tester.tap(find.text('Create & Copy Invite'));
    await tester.pumpAndSettle();

    expect(find.text('Bring snacks'), findsOneWidget);
  });

  testWidgets('AnalyticsScreen displays totals, pending/completed and category stats',
      (WidgetTester tester) async {
    final provider = ReminderProvider();
    await provider.initialize();
    await provider.addReminder(
      Reminder(
        id: 'a1',
        title: 'Buy milk',
        category: ReminderCategory.shopping,
        isCompleted: true,
        createdAt: DateTime(2026, 12, 28),
      ),
    );
    await provider.addReminder(
      Reminder(
        id: 'a2',
        title: 'Submit assignment',
        category: ReminderCategory.college,
        isCompleted: false,
        createdAt: DateTime(2026, 12, 28),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: AnalyticsScreen(provider: provider),
      ),
    );

    expect(find.text('Total Reminders'), findsOneWidget);
    expect(find.text('Completed Tasks'), findsOneWidget);
    expect(find.text('Pending Tasks'), findsOneWidget);
    expect(find.text('50%'), findsWidgets);
    expect(find.text('Category Statistics'), findsOneWidget);
    expect(find.text('Shopping'), findsOneWidget);
    expect(find.text('College'), findsOneWidget);

    provider.dispose();
  });

  testWidgets('CalendarScreen displays reminders for selected date and opens add',
      (WidgetTester tester) async {
    final provider = ReminderProvider();
    await provider.initialize();
    final now = DateTime.now();
    await provider.addReminder(
      Reminder(
        id: 'cal-1',
        title: 'Dentist appointment',
        scheduledAt: DateTime(now.year, now.month, now.day, 15, 0),
        createdAt: now,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: CalendarScreen(provider: provider),
      ),
    );

    expect(find.text('Calendar'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Dentist appointment'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Dentist appointment'), findsOneWidget);

    provider.dispose();
  });

  testWidgets('SettingsScreen displays all required settings sections',
      (WidgetTester tester) async {
    final provider = ReminderProvider();
    await provider.initialize();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: SettingsScreen(provider: provider),
      ),
    );

    expect(find.text('Theme Selection'), findsOneWidget);
    expect(find.text('Notification Preferences'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Location Settings'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Location Settings'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Privacy Information'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Privacy Information'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('App Information'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('App Information'), findsOneWidget);

    provider.dispose();
  });

  test('PrefsLocalStorageService persists reminders offline across restarts',
      () async {
    final firstSession = ReminderProvider();
    await firstSession.initialize();
    await firstSession.addReminder(
      Reminder(
        id: 'db-1',
        title: 'Offline task',
        category: ReminderCategory.work,
        createdAt: DateTime(2026, 12, 28),
      ),
    );
    await firstSession.updateReminder(
      firstSession.reminders.first.copyWith(title: 'Offline task edited'),
    );
    firstSession.dispose();

    // New provider instance reads persisted data from SharedPreferences
    final secondSession = ReminderProvider();
    await secondSession.initialize();
    expect(secondSession.reminders.length, 1);
    expect(secondSession.reminders.first.title, 'Offline task edited');

    await secondSession.deleteReminder('db-1');
    secondSession.dispose();

    final thirdSession = ReminderProvider();
    await thirdSession.initialize();
    expect(thirdSession.reminders, isEmpty);
    thirdSession.dispose();
  });
}
