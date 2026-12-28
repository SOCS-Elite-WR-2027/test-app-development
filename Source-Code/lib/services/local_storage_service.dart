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

/// Default in-memory implementation used during scaffolding and tests.
/// Replace or back with `shared_preferences` in Milestone M2.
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
