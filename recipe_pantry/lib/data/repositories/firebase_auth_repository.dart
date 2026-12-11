import 'package:firebase_auth/firebase_auth.dart';
import 'auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  final FirebaseAuth _auth;

  FirebaseAuthRepository(this._auth);

  AppUser? _mapUser(User? user) {
    if (user == null) return null;
    return AppUser(
      uid: user.uid,
      email: user.email,
      isAnonymous: user.isAnonymous,
    );
  }

  @override
  Stream<AppUser?> watchAuthState() => _auth.authStateChanges().map(_mapUser);

  @override
  AppUser? get currentUser => _mapUser(_auth.currentUser);

  @override
  Future<void> signInWithEmail(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException(_friendlyError(e.code));
    }
  }

  @override
  Future<void> registerWithEmail(String email, String password) async {
    try {
      final user = _auth.currentUser;
      if (user != null && user.isAnonymous) {
        final cred = EmailAuthProvider.credential(
          email: email.trim(),
          password: password,
        );
        await user.linkWithCredential(cred);
      } else {
        await _auth.createUserWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
      }
    } on FirebaseAuthException catch (e) {
      throw AuthException(_friendlyError(e.code));
    }
  }

  @override
  Future<void> ensureGuestSession() async {
    if (_auth.currentUser != null) return;
    try {
      await _auth.signInAnonymously();
    } on FirebaseAuthException catch (e) {
      throw AuthException(_friendlyError(e.code));
    }
  }

  @override
  Future<void> signOutToGuest() async {
    await _auth.signOut();
    await _auth.signInAnonymously();
  }

  String _friendlyError(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Invalid email address.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'email-already-in-use':
      case 'credential-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password is too weak (minimum 6 characters).';
      case 'admin-restricted-operation':
      case 'operation-not-allowed':
        return 'Enable Anonymous sign-in in Firebase Console (Authentication → Sign-in method).';
      case 'network-request-failed':
        return 'No internet connection.';
      default:
        return 'Authentication failed ($code).';
    }
  }
}