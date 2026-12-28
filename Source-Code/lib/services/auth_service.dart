import '../models/auth_user.dart';
import '../utils/id_generator.dart';
import '../utils/validators.dart';

/// User-facing authentication error.
class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Authentication service contract.
///
/// Swap [DemoAuthService] with a Firebase-backed implementation once
/// `firebase_core`, `firebase_auth`, and platform config files are added.
abstract class AuthService {
  bool get isDemoMode;
  AuthUser? get currentUser;

  Future<AuthUser> signIn({
    required String email,
    required String password,
    bool rememberMe = false,
  });

  Future<AuthUser> register({
    required String fullName,
    required String email,
    required String password,
  });

  Future<AuthUser> continueAsGuest();

  Future<void> sendPasswordReset(String email);

  Future<void> signOut();
}

/// Clearly labelled demo authentication service for local/offline development.
///
/// IMPORTANT: This implementation **never stores passwords** in memory or on disk.
/// It only tracks non-sensitive session metadata (display name and email) so
/// auth flows can be exercised safely without Firebase configured.
class DemoAuthService implements AuthService {
  DemoAuthService({this.simulatedDelay = const Duration(milliseconds: 300)});

  final Duration simulatedDelay;

  final Map<String, String> _registeredDisplayNamesByEmail = {};
  AuthUser? _currentUser;

  @override
  bool get isDemoMode => true;

  @override
  AuthUser? get currentUser => _currentUser;

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final emailError = Validators.email(normalizedEmail);
    if (emailError != null) {
      throw AuthException(emailError);
    }
    final passwordError = Validators.password(password);
    if (passwordError != null) {
      throw AuthException(passwordError);
    }

    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    final displayName = _registeredDisplayNamesByEmail[normalizedEmail] ??
        _deriveNameFromEmail(normalizedEmail);

    // Password is validated above and intentionally discarded — never stored.
    final user = AuthUser(
      id: IdGenerator.generate(),
      displayName: displayName,
      email: normalizedEmail,
      isGuest: false,
      isDemoMode: true,
      rememberMe: rememberMe,
      signedInAt: DateTime.now(),
    );
    _currentUser = user;
    return user;
  }

  @override
  Future<AuthUser> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final nameError = Validators.fullName(fullName);
    if (nameError != null) {
      throw AuthException(nameError);
    }
    final normalizedEmail = email.trim().toLowerCase();
    final emailError = Validators.email(normalizedEmail);
    if (emailError != null) {
      throw AuthException(emailError);
    }
    final passwordError = Validators.password(
      password,
      requireLetterAndNumber: true,
    );
    if (passwordError != null) {
      throw AuthException(passwordError);
    }

    if (_registeredDisplayNamesByEmail.containsKey(normalizedEmail)) {
      throw const AuthException(
        'An account with this email already exists in Demo Mode.',
      );
    }

    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    final trimmedName = fullName.trim();
    // Only non-sensitive profile metadata is remembered for this session.
    _registeredDisplayNamesByEmail[normalizedEmail] = trimmedName;

    final user = AuthUser(
      id: IdGenerator.generate(),
      displayName: trimmedName,
      email: normalizedEmail,
      isGuest: false,
      isDemoMode: true,
      rememberMe: true,
      signedInAt: DateTime.now(),
    );
    _currentUser = user;
    return user;
  }

  @override
  Future<AuthUser> continueAsGuest() async {
    final user = AuthUser(
      id: 'guest-${IdGenerator.generate()}',
      displayName: 'Guest User',
      email: 'guest@local.demo',
      isGuest: true,
      isDemoMode: true,
      rememberMe: false,
      signedInAt: DateTime.now(),
    );
    _currentUser = user;
    return user;
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    final normalizedEmail = email.trim().toLowerCase();
    final emailError = Validators.email(normalizedEmail);
    if (emailError != null) {
      throw AuthException(emailError);
    }
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
  }

  String _deriveNameFromEmail(String email) {
    final localPart = email.split('@').first;
    final parts = localPart
        .split(RegExp(r'[._-]+'))
        .where((part) => part.isNotEmpty)
        .map(
          (part) => part[0].toUpperCase() + part.substring(1),
        )
        .toList();
    return parts.isEmpty ? 'Demo User' : parts.join(' ');
  }
}
