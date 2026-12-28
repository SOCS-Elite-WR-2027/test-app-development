/// Application-wide constants and default configuration values.
class AppConstants {
  AppConstants._();

  static const String appName = 'RemindMeThere';
  static const String appVersion = '1.0.0';

  static const double defaultRadiusMeters = 200;
  static const double minRadiusMeters = 50;
  static const double maxRadiusMeters = 2000;

  static const List<double> radiusPresetsMeters = [
    100,
    200,
    500,
    1000,
  ];
}
