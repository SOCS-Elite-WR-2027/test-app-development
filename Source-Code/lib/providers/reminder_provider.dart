import 'package:flutter/material.dart';

import '../models/app_settings.dart';
import '../models/place.dart';
import '../models/reminder.dart';
import '../services/geofence_service.dart';
import '../services/local_storage_service.dart';
import '../services/notification_service.dart';

/// Central state manager for RemindMeThere (reminders, places, and settings).
class ReminderProvider extends ChangeNotifier {
  ReminderProvider({
    LocalStorageService? storage,
    GeofenceService? geofenceService,
    NotificationService? notificationService,
  })  : _storage = storage ?? InMemoryStorageService(),
        _geofenceService = geofenceService ?? SimulatedGeofenceService(),
        _notificationService = notificationService ?? LogNotificationService();

  final LocalStorageService _storage;
  final GeofenceService _geofenceService;
  final NotificationService _notificationService;

  List<Reminder> _reminders = [];
  List<Place> _places = [];
  AppSettings _settings = const AppSettings();
  bool _isLoaded = false;

  bool get isLoaded => _isLoaded;
  List<Reminder> get reminders => List.unmodifiable(_reminders);
  List<Reminder> get activeReminders =>
      _reminders.where((r) => !r.isCompleted).toList();
  List<Reminder> get completedReminders =>
      _reminders.where((r) => r.isCompleted).toList();
  List<Place> get places => List.unmodifiable(_places);
  AppSettings get settings => _settings;

  Future<void> initialize() async {
    _reminders = List.of(await _storage.loadReminders());
    _places = List.of(await _storage.loadPlaces());
    _settings = await _storage.loadSettings();
    await _notificationService.initialize();
    await _geofenceService.startMonitoring(_places);
    _isLoaded = true;
    notifyListeners();
  }

  Place? findPlaceById(String? id) {
    if (id == null) return null;
    for (final place in _places) {
      if (place.id == id) return place;
    }
    return null;
  }

  Future<void> addReminder(Reminder reminder) async {
    _reminders.insert(0, reminder);
    await _storage.saveReminders(_reminders);
    notifyListeners();
  }

  Future<void> updateReminder(Reminder updated) async {
    final index = _reminders.indexWhere((r) => r.id == updated.id);
    if (index == -1) return;
    _reminders[index] = updated;
    await _storage.saveReminders(_reminders);
    notifyListeners();
  }

  Future<void> toggleReminderCompleted(String id) async {
    final index = _reminders.indexWhere((r) => r.id == id);
    if (index == -1) return;
    final current = _reminders[index];
    final completed = !current.isCompleted;
    _reminders[index] = current.copyWith(
      isCompleted: completed,
      completedAt: completed ? DateTime.now() : null,
      clearCompletedAt: !completed,
    );
    await _storage.saveReminders(_reminders);
    notifyListeners();
  }

  Future<void> deleteReminder(String id) async {
    _reminders.removeWhere((r) => r.id == id);
    await _storage.saveReminders(_reminders);
    notifyListeners();
  }

  Future<void> addPlace(Place place) async {
    _places.add(place);
    await _storage.savePlaces(_places);
    notifyListeners();
  }

  Future<void> updatePlace(Place updated) async {
    final index = _places.indexWhere((p) => p.id == updated.id);
    if (index == -1) return;
    _places[index] = updated;
    await _storage.savePlaces(_places);
    notifyListeners();
  }

  Future<void> deletePlace(String id) async {
    _places.removeWhere((p) => p.id == id);
    await _storage.savePlaces(_places);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _settings = _settings.copyWith(themeMode: mode);
    await _storage.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> updateSettings(AppSettings updated) async {
    _settings = updated;
    await _storage.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> clearAllData() async {
    _reminders = [];
    _places = [];
    _settings = const AppSettings();
    await _storage.clearAll();
    notifyListeners();
  }
}
