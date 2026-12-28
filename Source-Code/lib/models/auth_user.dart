/// Authenticated user profile. Intentionally never stores passwords.
class AuthUser {
  const AuthUser({
    required this.id,
    required this.displayName,
    required this.email,
    this.isGuest = false,
    this.isDemoMode = true,
    this.rememberMe = false,
    required this.signedInAt,
  });

  final String id;
  final String displayName;
  final String email;
  final bool isGuest;
  final bool isDemoMode;
  final bool rememberMe;
  final DateTime signedInAt;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'displayName': displayName,
      'email': email,
      'isGuest': isGuest,
      'isDemoMode': isDemoMode,
      'rememberMe': rememberMe,
      'signedInAt': signedInAt.toIso8601String(),
    };
  }
}
