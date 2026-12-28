import '../models/place.dart';
import '../models/reminder.dart';

/// Abstraction over platform geofencing (Android GPS vs Web/desktop simulator).
abstract class GeofenceService {
  Future<void> startMonitoring(List<Place> places);
  Future<void> stopMonitoring();
  Future<List<Reminder>> simulateEvent({
    required Place place,
    required ReminderTrigger trigger,
    required List<Reminder> reminders,
  });
}

/// No-op/simulation implementation safe to run on both Android and Web.
class SimulatedGeofenceService implements GeofenceService {
  @override
  Future<void> startMonitoring(List<Place> places) async {
    // Platform geofencing listener will be integrated here when enabled.
  }

  @override
  Future<void> stopMonitoring() async {}

  @override
  Future<List<Reminder>> simulateEvent({
    required Place place,
    required ReminderTrigger trigger,
    required List<Reminder> reminders,
  }) async {
    return reminders
        .where(
          (r) =>
              !r.isCompleted &&
              r.placeId == place.id &&
              r.trigger == trigger,
        )
        .toList();
  }
}
