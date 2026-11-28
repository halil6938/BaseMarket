import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:click_collect_base/app.dart';
import 'package:click_collect_base/features/mode_switch/mode_controller.dart';

void main() {
  testWidgets('Launch smoke : mode client par d�faut affiche l\'accueil client',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: const ClickCollectApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Mes magasins'), findsOneWidget);
    expect(find.byIcon(Icons.storefront_outlined), findsOneWidget);
  });
}
