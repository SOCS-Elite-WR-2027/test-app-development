import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings.dart';
import '../models/place.dart';
import '../models/reminder.dart';

/// Contract for offline-first persistence of reminders, places, and settings.
abstract class LocalStorageService {
  Future<List<Reminder>> loadReminders();
  Future<void> saveReminders(List<Reminder> reminders);

  Future<List<Place>> loadPlaces();
  Future<void> savePlaces(List<Place> places);

  Future<AppSettings> loadSettings();
  Future<void> saveSettings(AppSettings settings);

  Future<void> clearAll();
}

/// Persistent offline-first storage backed by `SharedPreferences` (Android & Web).
class PrefsLocalStorageService implements LocalStorageService {
  static const _remindersKey = 'rmt_reminders_v1';
  static const _placesKey = 'rmt_places_v1';
  static const _settingsKey = 'rmt_settings_v1';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  @override
  Future<List<Reminder>> loadReminders() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_remindersKey);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => Reminder.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> saveReminders(List<Reminder> reminders) async {
    final prefs = await _prefs;
    final encoded = jsonEncode(reminders.map((r) => r.toJson()).toList());
    await prefs.setString(_remindersKey, encoded);
  }

  @override
  Future<List<Place>> loadPlaces() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_placesKey);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => Place.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> savePlaces(List<Place> places) async {
    final prefs = await _prefs;
    final encoded = jsonEncode(places.map((p) => p.toJson()).toList());
    await prefs.setString(_placesKey, encoded);
  }

  @override
  Future<AppSettings> loadSettings() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_settingsKey);
    if (raw == null || raw.isEmpty) return const AppSettings();
    return AppSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  @override
  Future<void> saveSettings(AppSettings settings) async {
    final prefs = await _prefs;
    await prefs.setString(_settingsKey, jsonEncode(settings.toJson()));
  }

  @override
  Future<void> clearAll() async {
    final prefs = await _prefs;
    await prefs.remove(_remindersKey);
    await prefs.remove(_placesKey);
    await prefs.remove(_settingsKey);
  }
}

/// In-memory implementation used for fast isolated unit/widget tests.
class InMemoryStorageService implements LocalStorageService {
  List<Reminder> _reminders = [];
  List<Place> _places = [];
  AppSettings _settings = const AppSettings();

  @override
  Future<List<Reminder>> loadReminders() async => List.unmodifiable(_reminders);

  @override
  Future<void> saveReminders(List<Reminder> reminders) async {
    _reminders = List.of(reminders);
  }

  @override
  Future<List<Place>> loadPlaces() async => List.unmodifiable(_places);

  @override
  Future<void> savePlaces(List<Place> places) async {
    _places = List.of(places);
  }

  @override
  Future<AppSettings> loadSettings() async => _settings;

  @override
  Future<void> saveSettings(AppSettings settings) async {
    _settings = settings;
  }

  @override
  Future<void> clearAll() async {
    _reminders = [];
    _places = [];
    _settings = const AppSettings();
  }
}
