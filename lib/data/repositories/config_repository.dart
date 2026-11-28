import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Configuration globale de l'application, stockée dans `config/app`.
/// Pilotée par le super admin : rideau de maintenance + message affiché.
class AppConfig {
  const AppConfig({
    this.maintenance = false,
    this.maintenanceMessage = '',
  });

  final bool maintenance;
  final String maintenanceMessage;

  static const _fallbackMessage =
      'Le site est temporairement en maintenance.\nMerci de revenir dans quelques instants.';

  /// Message à afficher (celui du super admin, ou un texte par défaut).
  String get displayMessage =>
      maintenanceMessage.trim().isNotEmpty
          ? maintenanceMessage.trim()
          : _fallbackMessage;
}

/// Accès au document de configuration globale.
class ConfigRepository {
  ConfigRepository(this._firestore);
  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> get _doc =>
      _firestore.collection('config').doc('app');

  /// Stream de la configuration. Si le document n'existe pas encore,
  /// on considère le site comme ouvert (pas de maintenance).
  Stream<AppConfig> watchConfig() {
    return _doc.snapshots().map((snap) {
      final data = snap.data();
      if (data == null) return const AppConfig();
      return AppConfig(
        maintenance: data['maintenance'] as bool? ?? false,
        maintenanceMessage: data['maintenanceMessage'] as String? ?? '',
      );
    });
  }

  /// Active ou lève le rideau de maintenance (super admin uniquement).
  Future<void> setMaintenance({
    required bool enabled,
    required String message,
  }) async {
    await _doc.set({
      'maintenance': enabled,
      'maintenanceMessage': message,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}

// ---------------------------------------------------------------------------
// Providers
// ---------------------------------------------------------------------------

final configRepositoryProvider = Provider<ConfigRepository>((ref) {
  return ConfigRepository(FirebaseFirestore.instance);
});

/// Configuration globale en temps réel (rideau de maintenance).
final appConfigProvider = StreamProvider<AppConfig>((ref) {
  return ref.watch(configRepositoryProvider).watchConfig();
});
