import 'dart:async';

import 'package:flutter/material.dart';

import 'providers/auth_provider.dart';
import 'providers/reminder_provider.dart';
import 'screens/add_edit_reminder_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/map_screen.dart';
import 'screens/my_reminders_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/shared_reminders_screen.dart';
import 'screens/splash_screen.dart';
import 'services/notification_service.dart';
import 'theme/app_theme.dart';
import 'utils/constants.dart';
import 'widgets/app_bottom_nav.dart';

/// Root widget configuring Material 3 themes and navigation shell.
class RemindMeThereApp extends StatefulWidget {
  const RemindMeThereApp({
    super.key,
    this.provider,
    this.authProvider,
  });

  final ReminderProvider? provider;
  final AuthProvider? authProvider;

  @override
  State<RemindMeThereApp> createState() => _RemindMeThereAppState();
}

class _RemindMeThereAppState extends State<RemindMeThereApp> {
  late final ReminderProvider _provider;
  late final AuthProvider _authProvider;
  late final bool _ownsProvider;
  late final bool _ownsAuthProvider;

  @override
  void initState() {
    super.initState();
    _ownsProvider = widget.provider == null;
    _ownsAuthProvider = widget.authProvider == null;
    _provider = widget.provider ?? ReminderProvider();
    _authProvider = widget.authProvider ?? AuthProvider();
    _provider.initialize();
  }

  @override
  void dispose() {
    if (_ownsProvider) {
      _provider.dispose();
    }
    if (_ownsAuthProvider) {
      _authProvider.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _provider,
      builder: (context, _) {
        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: _provider.settings.themeMode,
          home: SplashScreen(
            provider: _provider,
            authProvider: _authProvider,
          ),
        );
      },
    );
  }
}

/// Top-level scaffold hosting the five main navigation sections with smooth transitions.
class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.provider,
    this.authProvider,
  });

  final ReminderProvider provider;
  final AuthProvider? authProvider;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;
  StreamSubscription<String>? _tapSub;
  StreamSubscription<LocalNotificationPayload>? _shownSub;

  @override
  void initState() {
    super.initState();
    _tapSub = widget.provider.onNotificationTap.listen((reminderId) {
      if (!mounted) return;
      final reminder = widget.provider.findReminderById(reminderId);
      if (reminder != null) {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => AddEditReminderScreen(
              provider: widget.provider,
              existingReminder: reminder,
            ),
          ),
        );
      }
    });
    _shownSub = widget.provider.onNotificationShown.listen((payload) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${payload.title} · ${payload.body}'),
          action: SnackBarAction(
            label: 'Open',
            onPressed: () =>
                widget.provider.simulateNotificationTap(payload.reminderId),
          ),
        ),
      );
    });
  }

  @override
  void dispose() {
    _tapSub?.cancel();
    _shownSub?.cancel();
    super.dispose();
  }

  static const _titles = [
    AppConstants.appName,
    'My Reminders',
    'Map',
    'Shared Reminders',
    'Profile',
  ];

  void _openAddReminder() {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondaryAnimation) =>
            AddEditReminderScreen(provider: widget.provider),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.06),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      DashboardScreen(
        key: const ValueKey('nav-dashboard'),
        provider: widget.provider,
        authProvider: widget.authProvider,
        onCreateReminder: _openAddReminder,
        onNavigateToTab: (index) {
          setState(() => _selectedIndex = index);
        },
      ),
      MyRemindersScreen(
        key: const ValueKey('nav-reminders'),
        provider: widget.provider,
      ),
      MapScreen(
        key: const ValueKey('nav-map'),
        provider: widget.provider,
      ),
      const SharedRemindersScreen(key: ValueKey('nav-shared')),
      ProfileScreen(
        key: const ValueKey('nav-profile'),
        provider: widget.provider,
        authProvider: widget.authProvider,
      ),
    ];

    final showFab = widget.provider.isLoaded && (_selectedIndex == 0 || _selectedIndex == 1);

    return Scaffold(
      appBar: AppBar(
        title: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: Text(
            _titles[_selectedIndex],
            key: ValueKey(_titles[_selectedIndex]),
          ),
        ),
      ),
      body: !widget.provider.isLoaded
          ? const Center(child: CircularProgressIndicator())
          : AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.03, 0),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          );
        },
        child: screens[_selectedIndex],
      ),
      floatingActionButton: AnimatedScale(
        duration: const Duration(milliseconds: 200),
        scale: showFab ? 1.0 : 0.0,
        child: FloatingActionButton(
          onPressed: showFab ? _openAddReminder : null,
          tooltip: 'New Reminder',
          child: const Icon(Icons.add_rounded),
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
      ),
    );
  }
}
