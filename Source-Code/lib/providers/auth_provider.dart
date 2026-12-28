import 'package:flutter/material.dart';

import '../models/auth_user.dart';
import '../services/auth_service.dart';

/// Reactive state manager wrapping [AuthService].
class AuthProvider extends ChangeNotifier {
  AuthProvider({AuthService? authService})
      : _authService = authService ?? DemoAuthService();

  final AuthService _authService;

  AuthUser? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  bool get isDemoMode => _authService.isDemoMode;
  AuthUser? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> signIn({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    return _runAuthAction(
      () => _authService.signIn(
        email: email,
        password: password,
        rememberMe: rememberMe,
      ),
    );
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    return _runAuthAction(
      () => _authService.register(
        fullName: fullName,
        email: email,
        password: password,
      ),
    );
  }

  Future<bool> continueAsGuest() async {
    return _runAuthAction(_authService.continueAsGuest);
  }

  Future<String?> sendPasswordReset(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authService.sendPasswordReset(email);
      return null;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      return e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _currentUser = null;
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> _runAuthAction(Future<AuthUser> Function() action) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentUser = await action();
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
