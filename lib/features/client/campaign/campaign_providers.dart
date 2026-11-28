import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../mode_switch/mode_controller.dart';

const _kCampaignsLastSeenKey = 'campaigns_last_seen';

/// Stream des campagnes envoyées (status == 'sent'), plus récentes d'abord.
/// Utilisé pour le badge de la cloche ET le fil des promotions.
final sentCampaignsProvider =
    StreamProvider<List<QueryDocumentSnapshot<Map<String, dynamic>>>>((ref) {
  return FirebaseFirestore.instance
      .collection('campaigns')
      .orderBy('createdAt', descending: true)
      .limit(50)
      .snapshots()
      .map((snap) => snap.docs
          .where((d) => (d.data()['status'] as String?) == 'sent')
          .toList());
});

/// Horodatage (ms epoch) de la dernière consultation du fil des promotions
/// sur CET appareil. 0 = jamais consulté.
final campaignsLastSeenProvider = StateProvider<int>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return prefs.getInt(_kCampaignsLastSeenKey) ?? 0;
});

/// Marque le fil des promotions comme consulté (remet le badge à zéro).
void markCampaignsSeen(WidgetRef ref) {
  final now = DateTime.now().millisecondsSinceEpoch;
  ref.read(sharedPreferencesProvider).setInt(_kCampaignsLastSeenKey, now);
  ref.read(campaignsLastSeenProvider.notifier).state = now;
}

/// Nombre de campagnes publiées depuis la dernière consultation.
final unreadCampaignsCountProvider = Provider<int>((ref) {
  final lastSeen = ref.watch(campaignsLastSeenProvider);
  final campaigns = ref.watch(sentCampaignsProvider).valueOrNull ?? [];
  return campaigns.where((d) {
    final ts = d.data()['createdAt'];
    if (ts is! Timestamp) return false;
    return ts.millisecondsSinceEpoch > lastSeen;
  }).length;
});
