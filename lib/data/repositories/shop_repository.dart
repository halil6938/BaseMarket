import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/firestore_paths.dart';
import '../models/models.dart';

/// Accès aux données des magasins dans Firestore.
class ShopRepository {
  ShopRepository(this._firestore);
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection(FirestorePaths.shops);

  // ── Streams ───────────────────────────────────────────────────────────────

  /// Stream de tous les magasins, triés par nom côté client.
  Stream<List<Shop>> watchAllShops() {
    return _collection.snapshots().map((snap) {
      final shops = <Shop>[];
      for (final doc in snap.docs) {
        try {
          shops.add(Shop.fromFirestore(doc));
        } catch (e) {
          debugPrint('⚠️ Erreur parsing shop ${doc.id}: $e');
        }
      }
      shops.sort((a, b) => a.name.compareTo(b.name));
      return shops;
    });
  }

  /// Stream d'un magasin unique (profil commerçant, statut ouverture).
  Stream<Shop?> watchShop(String shopId) {
    return _collection.doc(shopId).snapshots().map((doc) {
      if (!doc.exists) return null;
      try {
        return Shop.fromFirestore(doc);
      } catch (e) {
        debugPrint('⚠️ Erreur parsing shop $shopId: $e');
        return null;
      }
    });
  }

  // ── Mutations ─────────────────────────────────────────────────────────────

  /// Ouvre ou ferme la boutique (toggle visible côté client).
  Future<void> setIsOpen(String shopId, {required bool isOpen}) async {
    await _collection.doc(shopId).update({'isOpen': isOpen});
  }

  /// Bloque ou débloque un magasin (super admin uniquement — voir les règles
  /// Firestore : le commerçant ne peut pas modifier ce champ lui-même).
  Future<void> setBlockedByAdmin(String shopId, {required bool blocked}) async {
    await _collection.doc(shopId).update({
      'blockedByAdmin': blocked,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Stream des horaires hebdomadaires.
  Stream<Map<String, dynamic>> watchWeeklySchedule(String shopId) {
    return _collection.doc(shopId).snapshots().map((doc) {
      if (!doc.exists) return {};
      final raw = doc.data()?['weeklySchedule'];
      if (raw == null) return {};
      return Map<String, dynamic>.from(raw as Map);
    });
  }

  /// Sauvegarde les horaires hebdomadaires.
  Future<void> setWeeklySchedule(
      String shopId, Map<String, dynamic> schedule) async {
    await _collection.doc(shopId).update({'weeklySchedule': schedule});
  }
}

// ---------------------------------------------------------------------------
// Providers Riverpod
// ---------------------------------------------------------------------------

final shopRepositoryProvider = Provider<ShopRepository>((ref) {
  return ShopRepository(FirebaseFirestore.instance);
});

/// Stream de tous les magasins — consommé par ClientHomeScreen.
final allShopsProvider = StreamProvider<List<Shop>>((ref) {
  return ref.watch(shopRepositoryProvider).watchAllShops();
});

/// Stream d'un magasin unique.
final shopStreamProvider = StreamProvider.family<Shop?, String>((ref, shopId) {
  return ref.watch(shopRepositoryProvider).watchShop(shopId);
});

/// Stream des horaires hebdomadaires d'un magasin.
final shopWeeklyScheduleProvider =
    StreamProvider.family<Map<String, dynamic>, String>((ref, shopId) {
  return ref.watch(shopRepositoryProvider).watchWeeklySchedule(shopId);
});
