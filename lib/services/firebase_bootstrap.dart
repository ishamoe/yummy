import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

/// Safely initializes Firebase.
///
/// Before you run `flutterfire configure`, Firebase won't have platform options
/// yet, so Yummy automatically falls back to Demo Mode instead of crashing.
/// Once configured, set [isReady] automatically becomes `true` and the app
/// switches to live Cloud Firestore + Firebase Auth + Firebase Storage.
class FirebaseBootstrap {
  static bool isReady = false;
  static String? errorMessage;

  static Future<void> initialize() async {
    try {
      await Firebase.initializeApp();
      // Enable offline persistence for Firestore so recipes work offline too.
      FirebaseFirestore.instance.settings = const Settings(
        persistenceEnabled: true,
        cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
      );
      isReady = true;
      errorMessage = null;
    } catch (e) {
      isReady = false;
      errorMessage = e.toString();
    }
  }
}
