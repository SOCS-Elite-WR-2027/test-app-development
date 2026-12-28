import 'constants.dart';

/// Input validation helpers for reminder and place forms.
class Validators {
  Validators._();

  static String? requiredText(String? value, {String fieldName = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required.';
    }
    return null;
  }

  static String? radiusMeters(double? value) {
    if (value == null) {
      return 'Radius is required.';
    }
    if (value < AppConstants.minRadiusMeters ||
        value > AppConstants.maxRadiusMeters) {
      return 'Radius must be between '
          '${AppConstants.minRadiusMeters.toInt()} m and '
          '${AppConstants.maxRadiusMeters.toInt()} m.';
    }
    return null;
  }
}
