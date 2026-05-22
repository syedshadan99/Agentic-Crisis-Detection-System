import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        return web;
    }
  }

  // ── Web config ─────────────────────────────────────────────────
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDummyKeyForHackathon',
    appId: '1:105084261061:web:ciro_hackathon_app',
    messagingSenderId: '105084261061',
    projectId: 'agentic-crisis-detection',
    authDomain: 'agentic-crisis-detection.firebaseapp.com',
    storageBucket: 'agentic-crisis-detection.appspot.com',
    databaseURL: 'https://agentic-crisis-detection-default-rtdb.firebaseio.com',
  );

  // ── Android config ─────────────────────────────────────────────
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDummyKeyForHackathon',
    appId: '1:105084261061:android:ciro_hackathon_app',
    messagingSenderId: '105084261061',
    projectId: 'agentic-crisis-detection',
    storageBucket: 'agentic-crisis-detection.appspot.com',
    databaseURL: 'https://agentic-crisis-detection-default-rtdb.firebaseio.com',
  );

  // ── iOS config (placeholder) ───────────────────────────────────
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDummyKeyForHackathon',
    appId: '1:105084261061:ios:ciro_hackathon_app',
    messagingSenderId: '105084261061',
    projectId: 'agentic-crisis-detection',
    storageBucket: 'agentic-crisis-detection.appspot.com',
    databaseURL: 'https://agentic-crisis-detection-default-rtdb.firebaseio.com',
    iosBundleId: 'com.ciro.app',
  );
}
