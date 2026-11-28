import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'features/mode_switch/mode_controller.dart';
import 'firebase_options.dart';

Future<void> main() async {
  // URLs sans « # » (mon-app.web.app/order/123 au lieu de /#/order/123) :
  // indispensable pour que les liens des notifications (récap commande,
  // campagne) ouvrent la bonne page. Le rewrite ** → index.html du hosting
  // sert l'app quelle que soit l'URL demandée.
  usePathUrlStrategy();

  WidgetsFlutterBinding.ensureInitialized();

  // Initialisation Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Sur web, les notifs push en arrière-plan sont gérées par le service worker
  // `web/firebase-messaging-sw.js`. Pas de handler Dart à enregistrer.

  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const ClickCollectApp(),
    ),
  );
}
