class AppUser {
  final String uid;
  final String? email;
  final bool isAnonymous;

  const AppUser({
    required this.uid,
    this.email,
    required this.isAnonymous,
  });
}

class AuthException implements Exception {
  final String message;
  const AuthException(this.message);

  @override
  String toString() => message;
}

abstract class AuthRepository {
  Stream<AppUser?> watchAuthState();
  AppUser? get currentUser;
  Future<void> ensureGuestSession();
  Future<void> signInWithEmail(String email, String password);
  Future<void> registerWithEmail(String email, String password);
  Future<void> signOutToGuest();
}