import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Mode actif de l'app : l'utilisateur peut basculer librement c�t� client
/// ou c�t� commer�ant. L'acc�s aux fonctions commer�ant reste gate� par
/// `AppUser.ownedShopId` (d�fini c�t� Firestore).
enum AppMode { client, merchant }

const String _kPrefsKey = 'app_mode';

/// Provider expos� � l'app pour �crire la [SharedPreferences] initialis�e.
/// D�fini dans [main.dart] via `overrideWithValue`.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError(
    'sharedPreferencesProvider doit �tre override dans main()',
  ),
);

/// Contr�leur du mode actif. Persist� via SharedPreferences.
class ModeController extends StateNotifier<AppMode> {
  ModeController(this._prefs) : super(_read(_prefs));

  final SharedPreferences _prefs;

  static AppMode _read(SharedPreferences prefs) {
    final raw = prefs.getString(_kPrefsKey);
    return switch (raw) {
      'merchant' => AppMode.merchant,
      _ => AppMode.client,
    };
  }

  Future<void> setMode(AppMode mode) async {
    state = mode;
    await _prefs.setString(_kPrefsKey, mode.name);
  }
}

final modeControllerProvider =
    StateNotifierProvider<ModeController, AppMode>((ref) {
  return ModeController(ref.watch(sharedPreferencesProvider));
});
