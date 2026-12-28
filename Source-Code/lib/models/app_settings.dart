import 'package:flutter/material.dart';

import '../utils/constants.dart';

/// Persisted user preferences for RemindMeThere.
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.defaultRadiusMeters = AppConstants.defaultRadiusMeters,
    this.geofenceSimulationEnabled = true,
  });

  final ThemeMode themeMode;
  final double defaultRadiusMeters;
  final bool geofenceSimulationEnabled;

  AppSettings copyWith({
    ThemeMode? themeMode,
    double? defaultRadiusMeters,
    bool? geofenceSimulationEnabled,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      defaultRadiusMeters: defaultRadiusMeters ?? this.defaultRadiusMeters,
      geofenceSimulationEnabled:
          geofenceSimulationEnabled ?? this.geofenceSimulationEnabled,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'themeMode': themeMode.name,
      'defaultRadiusMeters': defaultRadiusMeters,
      'geofenceSimulationEnabled': geofenceSimulationEnabled,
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
    );
  }
}
