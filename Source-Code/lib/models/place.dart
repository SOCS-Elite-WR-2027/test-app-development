import '../utils/constants.dart';

/// A saved geographic place that location-based reminders can attach to.
class Place {
  const Place({
    required this.id,
    required this.name,
    this.label = '',
    this.latitude = 0.0,
    this.longitude = 0.0,
    this.radiusMeters = AppConstants.defaultRadiusMeters,
    this.iconKey = 'place',
    required this.createdAt,
  });

  final String id;
  final String name;
  final String label;
  final double latitude;
  final double longitude;
  final double radiusMeters;
  final String iconKey;
  final DateTime createdAt;

  Place copyWith({
    String? id,
    String? name,
    String? label,
    double? latitude,
    double? longitude,
    double? radiusMeters,
    String? iconKey,
    DateTime? createdAt,
  }) {
    return Place(
      id: id ?? this.id,
      name: name ?? this.name,
      label: label ?? this.label,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      radiusMeters: radiusMeters ?? this.radiusMeters,
      iconKey: iconKey ?? this.iconKey,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'label': label,
      'latitude': latitude,
      'longitude': longitude,
      'radiusMeters': radiusMeters,
      'iconKey': iconKey,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Place.fromJson(Map<String, dynamic> json) {
    return Place(
      id: json['id'] as String,
      name: json['name'] as String,
      label: (json['label'] as String?) ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      radiusMeters: (json['radiusMeters'] as num?)?.toDouble() ??
          AppConstants.defaultRadiusMeters,
      iconKey: (json['iconKey'] as String?) ?? 'place',
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
