import 'constants.dart';

/// Input validation helpers for auth, reminder, and place forms.
class Validators {
  Validators._();

  static final RegExp _emailPattern = RegExp(
    r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$',
  );
  static final RegExp _hasLetter = RegExp(r'[A-Za-z]');
  static final RegExp _hasDigit = RegExp(r'\d');

  static String? requiredText(String? value, {String fieldName = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required.';
    }
    return null;
  }

  static String? fullName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Full name is required.';
    }
    if (trimmed.length < 2) {
      return 'Enter at least 2 characters for your name.';
    }
    return null;
  }

  static String? email(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Email address is required.';
    }
    if (!_emailPattern.hasMatch(trimmed)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  static String? password(
    String? value, {
    int minLength = 6,
    bool requireLetterAndNumber = false,
  }) {
    final text = value ?? '';
    if (text.isEmpty) {
      return 'Password is required.';
    }
    if (text.length < minLength) {
      return 'Password must be at least $minLength characters.';
    }
    if (requireLetterAndNumber &&
        (!_hasLetter.hasMatch(text) || !_hasDigit.hasMatch(text))) {
      return 'Include at least one letter and one number.';
    }
    return null;
  }

  static String? confirmPassword(String? value, String originalPassword) {
    final text = value ?? '';
    if (text.isEmpty) {
      return 'Please confirm your password.';
    }
    if (text != originalPassword) {
      return 'Passwords do not match.';
    }
    return null;
  }

  /// Returns a password strength score from 0 (empty) to 3 (strong).
  static int passwordStrength(String value) {
    if (value.isEmpty) return 0;
    var score = 0;
    if (value.length >= 6) score++;
    if (_hasLetter.hasMatch(value) && _hasDigit.hasMatch(value)) score++;
    if (value.length >= 10 || RegExp(r'[^A-Za-z0-9]').hasMatch(value)) score++;
    return score;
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
