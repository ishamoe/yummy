import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_bootstrap.dart';

class AuthService {
  FirebaseAuth? get _auth =>
      FirebaseBootstrap.isReady ? FirebaseAuth.instance : null;

  User? get currentUser => _auth?.currentUser;

  Stream<User?> get authStateChanges =>
      _auth?.authStateChanges() ?? Stream<User?>.empty();

  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final auth = _auth;
    if (auth == null) {
      throw StateError('Firebase is not configured yet.');
    }
    return auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> signOut() async {
    await _auth?.signOut();
  }

  /// Checks if the signed-in user has a document in Firestore collection `admins/{uid}`.
  /// Create that document in Firebase Console with `{ "enabled": true }` for your account.
  Future<bool> isAdmin(User? user) async {
    if (user == null || !FirebaseBootstrap.isReady) return false;
    try {
      final doc = await FirebaseFirestore.instance
          .collection('admins')
          .doc(user.uid)
          .get();
      return doc.exists && (doc.data()?['enabled'] != false);
    } catch (_) {
      return false;
    }
  }
}
