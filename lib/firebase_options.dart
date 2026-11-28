// À régénérer pour chaque client : `flutterfire configure --platforms=web`
// (ou remplacer les TODO_* à la main, mêmes valeurs que web/firebase-messaging-sw.js).
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show kIsWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    throw UnsupportedError(
      'Cette PWA cible uniquement le web. '
      'Lance avec `flutter run -d chrome` ou `flutter build web`.',
    );
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'TODO_API_KEY',
    appId: 'TODO_APP_ID',
    messagingSenderId: 'TODO_MESSAGING_SENDER_ID',
    projectId: 'TODO_PROJECT_ID',
    authDomain: 'TODO_PROJECT_ID.firebaseapp.com',
    storageBucket: 'TODO_PROJECT_ID.firebasestorage.app',
    measurementId: 'TODO_MEASUREMENT_ID',
  );
}
