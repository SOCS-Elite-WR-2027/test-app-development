import 'dart:math';

import '../models/place.dart';
import '../models/reminder.dart';

/// Battery-conscious monitoring profiles for geofence location updates.
enum GeofenceMonitoringMode {
  /// ~100m distance filter, 60s interval — recommended default for battery life.
  balancedPower,

  /// ~250m distance filter, 3m interval — minimal battery drain.
  lowPower,

  /// ~25m distance filter, 15s interval — highest responsiveness.
  highAccuracy;

  int get distanceFilterMeters {
    switch (this) {
      case GeofenceMonitoringMode.balancedPower:
        return 100;
      case GeofenceMonitoringMode.lowPower:
        return 250;
      case GeofenceMonitoringMode.highAccuracy:
        return 25;
    }
  }

  Duration get updateInterval {
    switch (this) {
      case GeofenceMonitoringMode.balancedPower:
        return const Duration(seconds: 60);
      case GeofenceMonitoringMode.lowPower:
        return const Duration(minutes: 3);
      case GeofenceMonitoringMode.highAccuracy:
        return const Duration(seconds: 15);
    }
  }
}

/// Abstraction over platform geofencing (Android GPS vs Web/desktop simulator).
abstract class GeofenceService {
  GeofenceMonitoringMode get monitoringMode;
  Future<void> startMonitoring(
    List<Place> places, {
    GeofenceMonitoringMode mode = GeofenceMonitoringMode.balancedPower,
  });
  Future<void> stopMonitoring();

  /// Evaluates a new coordinate against [places] and returns reminders whose
  /// [ReminderTrigger.arrive] or [ReminderTrigger.leave] condition fired.
  Future<List<Reminder>> evaluatePosition({
    required double latitude,
    required double longitude,
    required List<Place> places,
    required List<Reminder> reminders,
  });

  Future<List<Reminder>> simulateEvent({
    required Place place,
    required ReminderTrigger trigger,
    required List<Reminder> reminders,
  });
}

/// Battery-conscious geofence evaluator & simulator safe on Android and Web.
class SimulatedGeofenceService implements GeofenceService {
  SimulatedGeofenceService({
    this.triggerCooldown = const Duration(minutes: 5),
  });

  final Duration triggerCooldown;
  GeofenceMonitoringMode _mode = GeofenceMonitoringMode.balancedPower;
  final Set<String> _insidePlaceIds = {};
  final Map<String, DateTime> _lastTriggeredAt = {};

  @override
  GeofenceMonitoringMode get monitoringMode => _mode;

  @override
  Future<void> startMonitoring(
    List<Place> places, {
    GeofenceMonitoringMode mode = GeofenceMonitoringMode.balancedPower,
  }) async {
    _mode = mode;
  }

  @override
  Future<void> stopMonitoring() async {
    _insidePlaceIds.clear();
    _lastTriggeredAt.clear();
  }

  @override
  Future<List<Reminder>> evaluatePosition({
    required double latitude,
    required double longitude,
    required List<Place> places,
    required List<Reminder> reminders,
  }) async {
    final triggered = <Reminder>[];

    for (final place in places) {
      final distance = _haversineMeters(
        latitude,
        longitude,
        place.latitude,
        place.longitude,
      );
      final isInside = distance <= place.radiusMeters;
      final wasInside = _insidePlaceIds.contains(place.id);

      if (isInside && !wasInside) {
        _insidePlaceIds.add(place.id);
        for (final r in reminders) {
          if (!r.isCompleted &&
              r.placeId == place.id &&
              r.trigger == ReminderTrigger.arrive &&
              distance <= r.radiusMeters &&
              _canTrigger(r.id)) {
            _lastTriggeredAt[r.id] = DateTime.now();
            triggered.add(r);
          }
        }
      } else if (!isInside && wasInside) {
        _insidePlaceIds.remove(place.id);
        for (final r in reminders) {
          if (!r.isCompleted &&
              r.placeId == place.id &&
              r.trigger == ReminderTrigger.leave &&
              _canTrigger(r.id)) {
            _lastTriggeredAt[r.id] = DateTime.now();
            triggered.add(r);
          }
        }
      }
    }

    return triggered;
  }

  bool _canTrigger(String reminderId) {
    final last = _lastTriggeredAt[reminderId];
    if (last == null) return true;
    return DateTime.now().difference(last) >= triggerCooldown;
  }

  @override
  Future<List<Reminder>> simulateEvent({
    required Place place,
    required ReminderTrigger trigger,
    required List<Reminder> reminders,
  }) async {
    final matched = <Reminder>[];
    for (final r in reminders) {
      if (!r.isCompleted &&
          r.placeId == place.id &&
          r.trigger == trigger &&
          _canTrigger(r.id)) {
        _lastTriggeredAt[r.id] = DateTime.now();
        matched.add(r);
      }
    }
    return matched;
  }

  double _haversineMeters(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const earthRadiusMeters = 6371000.0;
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(lat1)) *
            cos(_toRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadiusMeters * c;
  }

  double _toRadians(double degrees) => degrees * pi / 180.0;
}
