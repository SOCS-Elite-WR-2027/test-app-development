import 'location_permission_service.dart';

/// Current geographic position and human-readable address.
class LocationResult {
  const LocationResult({
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.fetchedAt,
  });

  final double latitude;
  final double longitude;
  final String address;
  final DateTime fetchedAt;

  String get formattedCoordinates =>
      '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}';
}

/// User-facing error when obtaining the current location fails.
class LocationException implements Exception {
  const LocationException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Service contract for obtaining the user's current location with permission.
abstract class LocationService {
  Future<LocationResult> getCurrentLocation();
}

/// Safe default implementation that checks/requests permission via
/// [LocationPermissionService] and returns a simulated coordinate & address
/// when running without a native GPS plugin.
class SafeLocationService implements LocationService {
  SafeLocationService({
    required LocationPermissionService permissionService,
    this.simulatedDelay = const Duration(milliseconds: 250),
  }) : _permissionService = permissionService;

  final LocationPermissionService _permissionService;
  final Duration simulatedDelay;

  @override
  Future<LocationResult> getCurrentLocation() async {
    var status = await _permissionService.checkStatus();
    if (status == LocationPermissionStatus.unknown ||
        status == LocationPermissionStatus.denied) {
      status = await _permissionService.requestPermission();
    }

    if (status == LocationPermissionStatus.permanentlyDenied) {
      throw const LocationException(
        'Location permission is permanently denied. Enable it in App Settings.',
      );
    }
    if (status == LocationPermissionStatus.serviceDisabled) {
      throw const LocationException(
        'Location services are turned off. Please enable GPS.',
      );
    }
    if (status != LocationPermissionStatus.granted) {
      throw const LocationException(
        'Location permission is required to get your current address.',
      );
    }

    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    return LocationResult(
      latitude: 12.97160,
      longitude: 77.59460,
      address: 'MG Road, Bengaluru, Karnataka 560001',
      fetchedAt: DateTime.now(),
    );
  }
}
