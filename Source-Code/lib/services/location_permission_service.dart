/// Cross-platform location permission states for RemindMeThere.
enum LocationPermissionStatus {
  unknown,
  granted,
  denied,
  permanentlyDenied,
  serviceDisabled,
}

/// Contract for checking, requesting, and opening settings for location permission.
abstract class LocationPermissionService {
  Future<LocationPermissionStatus> checkStatus();
  Future<LocationPermissionStatus> requestPermission();
  Future<bool> openAppSettings();
}

/// Safe default implementation that works on Android & Web without crashing
/// when a native permission plugin is not attached, while supporting full
/// state transitions for testing and simulation.
class SafeLocationPermissionService implements LocationPermissionService {
  SafeLocationPermissionService({
    LocationPermissionStatus initialStatus = LocationPermissionStatus.unknown,
  }) : _status = initialStatus;

  LocationPermissionStatus _status;

  @override
  Future<LocationPermissionStatus> checkStatus() async => _status;

  @override
  Future<LocationPermissionStatus> requestPermission() async {
    if (_status == LocationPermissionStatus.permanentlyDenied ||
        _status == LocationPermissionStatus.serviceDisabled) {
      return _status;
    }
    _status = LocationPermissionStatus.granted;
    return _status;
  }

  @override
  Future<bool> openAppSettings() async => true;
}
