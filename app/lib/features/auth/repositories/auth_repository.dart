import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef AuthSession = ({String uid, bool emailVerified});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(FirebaseAuth.instance);
});

final authStateProvider = StreamProvider<AuthSession?>((ref) {
  return ref.watch(authRepositoryProvider).sessionChanges;
});

class AuthRepository {
  final FirebaseAuth _auth;

  AuthRepository(this._auth);

  User? get currentUser => _auth.currentUser;

  Stream<AuthSession?> get sessionChanges {
    return _auth.userChanges().map((user) {
      if (user == null) return null;

      return (uid: user.uid, emailVerified: user.emailVerified);
    });
  }

  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<UserCredential> register({
    required String email,
    required String password,
  }) {
    return _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> resetPassword(String email) {
    return _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> sendVerificationEmail() async {
    final user = _auth.currentUser;

    if (user == null) {
      throw StateError('No hay una sesión activa.');
    }

    await user.sendEmailVerification();
  }

  Future<bool> reloadUser() async {
    await _auth.currentUser?.reload();

    final user = _auth.currentUser;

    if (user != null && user.emailVerified) {
      await user.getIdToken(true);
      return true;
    }

    return false;
  }

  Future<void> signOut() {
    return _auth.signOut();
  }
}
