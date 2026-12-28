import 'package:flutter/material.dart';

import '../utils/constants.dart';

/// Persisted user preferences for RemindMeThere.
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.defaultRadiusMeters = AppConstants.defaultRadiusMeters,
    this.geofenceSimulationEnabled = true,
    this.pushAlertsEnabled = true,
    this.soundEnabled = true,
  });

  final ThemeMode themeMode;
  final double defaultRadiusMeters;
  final bool geofenceSimulationEnabled;
  final bool pushAlertsEnabled;
  final bool soundEnabled;

  AppSettings copyWith({
    ThemeMode? themeMode,
    double? defaultRadiusMeters,
    bool? geofenceSimulationEnabled,
    bool? pushAlertsEnabled,
    bool? soundEnabled,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      defaultRadiusMeters: defaultRadiusMeters ?? this.defaultRadiusMeters,
      geofenceSimulationEnabled:
          geofenceSimulationEnabled ?? this.geofenceSimulationEnabled,
      pushAlertsEnabled: pushAlertsEnabled ?? this.pushAlertsEnabled,
      soundEnabled: soundEnabled ?? this.soundEnabled,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'themeMode': themeMode.name,
      'defaultRadiusMeters': defaultRadiusMeters,
      'geofenceSimulationEnabled': geofenceSimulationEnabled,
      'pushAlertsEnabled': pushAlertsEnabled,
      'soundEnabled': soundEnabled,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      themeMode: ThemeMode.values.byName(
        (json['themeMode'] as String?) ?? ThemeMode.system.name,
      ),
      defaultRadiusMeters: (json['defaultRadiusMeters'] as num?)?.toDouble() ??
          AppConstants.defaultRadiusMeters,
      geofenceSimulationEnabled:
          (json['geofenceSimulationEnabled'] as bool?) ?? true,
      pushAlertsEnabled: (json['pushAlertsEnabled'] as bool?) ?? true,
      soundEnabled: (json['soundEnabled'] as bool?) ?? true,
    );
  }
}
