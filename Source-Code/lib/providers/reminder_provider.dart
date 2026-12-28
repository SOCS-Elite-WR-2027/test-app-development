import 'package:flutter/material.dart';

import '../models/app_settings.dart';
import '../models/place.dart';
import '../models/reminder.dart';
import '../services/geofence_service.dart';
import '../services/local_storage_service.dart';
import '../services/location_permission_service.dart';
import '../services/location_service.dart';
import '../services/notification_service.dart';

/// Central state manager for RemindMeThere (reminders, places, and settings).
class ReminderProvider extends ChangeNotifier {
  ReminderProvider({
    LocalStorageService? storage,
    GeofenceService? geofenceService,
    NotificationService? notificationService,
    LocationPermissionService? permissionService,
    LocationService? locationService,
  })  : _storage = storage ?? PrefsLocalStorageService(),
        _geofenceService = geofenceService ?? SimulatedGeofenceService(),
        _notificationService = notificationService ?? LogNotificationService(),
        _permissionService =
            permissionService ?? SafeLocationPermissionService() {
    _locationService = locationService ??
        SafeLocationService(permissionService: _permissionService);
  }

  final LocalStorageService _storage;
  final GeofenceService _geofenceService;
  final NotificationService _notificationService;
  final LocationPermissionService _permissionService;
  late final LocationService _locationService;

  List<Reminder> _reminders = [];
  List<Place> _places = [];
  AppSettings _settings = const AppSettings();
  LocationPermissionStatus _locationPermissionStatus =
      LocationPermissionStatus.unknown;
  NotificationPermissionStatus _notificationPermissionStatus =
      NotificationPermissionStatus.unknown;
  LocationResult? _currentLocation;
  bool _isFetchingLocation = false;
  String? _locationError;
  bool _isLoaded = false;

  bool get isLoaded => _isLoaded;
  LocationPermissionStatus get locationPermissionStatus =>
      _locationPermissionStatus;
  NotificationPermissionStatus get notificationPermissionStatus =>
      _notificationPermissionStatus;
  Stream<String> get onNotificationTap =>
      _notificationService.onNotificationTap;
  Stream<LocalNotificationPayload> get onNotificationShown =>
      _notificationService.onNotificationShown;
  LocationResult? get currentLocation => _currentLocation;
  bool get isFetchingLocation => _isFetchingLocation;
  String? get locationError => _locationError;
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
    _locationPermissionStatus = await _permissionService.checkStatus();
    _notificationPermissionStatus =
        await _notificationService.checkPermission();
    await _notificationService.initialize();
    await _geofenceService.startMonitoring(_places);
    _isLoaded = true;
    notifyListeners();
  }

  Future<LocationPermissionStatus> requestLocationPermission() async {
    _locationPermissionStatus = await _permissionService.requestPermission();
    notifyListeners();
    return _locationPermissionStatus;
  }

  Future<bool> openLocationSettings() async {
    return _permissionService.openAppSettings();
  }

  void setLocationPermissionStatus(LocationPermissionStatus status) {
    _locationPermissionStatus = status;
    notifyListeners();
  }

  Future<void> fetchCurrentLocation() async {
    _isFetchingLocation = true;
    _locationError = null;
    notifyListeners();

    try {
      _currentLocation = await _locationService.getCurrentLocation();
      _locationPermissionStatus = await _permissionService.checkStatus();
    } on LocationException catch (e) {
      _locationError = e.message;
      _locationPermissionStatus = await _permissionService.checkStatus();
    } catch (_) {
      _locationError = 'Unable to fetch current location. Please try again.';
    } finally {
      _isFetchingLocation = false;
      notifyListeners();
    }
  }

  Reminder? findReminderById(String id) {
    for (final reminder in _reminders) {
      if (reminder.id == id) return reminder;
    }
    return null;
  }

  Future<NotificationPermissionStatus> requestNotificationPermission() async {
    _notificationPermissionStatus =
        await _notificationService.requestPermission();
    notifyListeners();
    return _notificationPermissionStatus;
  }

  void simulateNotificationTap(String reminderId) {
    _notificationService.simulateTap(reminderId);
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

  Future<List<Reminder>> simulateGeofenceTrigger({
    required Place place,
    required ReminderTrigger trigger,
  }) async {
    final matched = await _geofenceService.simulateEvent(
      place: place,
      trigger: trigger,
      reminders: _reminders,
    );
    for (final reminder in matched) {
      await _notificationService.showReminderAlert(
        reminder,
        placeName: place.name,
      );
    }
    return matched;
  }

  Future<void> clearAllData() async {
    _reminders = [];
    _places = [];
    _settings = const AppSettings();
    await _storage.clearAll();
    notifyListeners();
  }
}
