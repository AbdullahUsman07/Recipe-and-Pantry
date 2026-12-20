class AppUser {
  final String uid;
  final String? email;
  final String? displayName;
  final bool isAnonymous;

  const AppUser({
    required this.uid,
    this.email,
    this.displayName,
    required this.isAnonymous,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppUser &&
          uid == other.uid &&
          email == other.email &&
          displayName == other.displayName &&
          isAnonymous == other.isAnonymous;

  @override
  int get hashCode => Object.hash(uid, email, displayName, isAnonymous);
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
  Future<void> registerWithEmail(
    String email,
    String password,
    String username,
  );
  Future<void> signOut();
}
