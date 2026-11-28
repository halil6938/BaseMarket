import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/firestore_paths.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../models/models.dart';

/// Accès Firestore pour les commandes.
class OrderRepository {
  OrderRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection(FirestorePaths.orders);

  // ── Streams ───────────────────────────────────────────────────────────────

  /// Commandes actives d'un magasin (pending | preparing | ready).
  Stream<List<Order>> watchActiveOrders(String shopId) {
    return _col
        .where('shopId', isEqualTo: shopId)
        .where('status', whereIn: ['pending', 'preparing', 'ready'])
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) {
              try {
                return Order.fromFirestore(doc);
              } catch (e) {
                return null;
              }
            })
            .whereType<Order>()
            .toList());
  }

  // ── Mutations ─────────────────────────────────────────────────────────────

  /// Met à jour le statut et les champs d'horodatage associés.
  Future<void> updateStatus(
    String orderId,
    OrderStatus newStatus, {
    String? pickupCode,
  }) async {
    final data = <String, dynamic>{
      'status': newStatus.name,
    };

    switch (newStatus) {
      case OrderStatus.ready:
        data['readyAt'] = FieldValue.serverTimestamp();
        if (pickupCode != null) data['pickupCode'] = pickupCode;
      case OrderStatus.completed:
        data['completedAt'] = FieldValue.serverTimestamp();
      case OrderStatus.cancelled:
        data['cancelledAt'] = FieldValue.serverTimestamp();
      default:
        break;
    }

    await _col.doc(orderId).update(data);
  }

  /// Remplace la liste d'articles d'une commande (ajout / suppression).
  Future<void> updateOrderItems(
      String orderId, List<Map<String, dynamic>> items) async {
    await _col.doc(orderId).update({'items': items});
  }

  /// Réservations par créneau d'un magasin, tenues à jour par la Cloud
  /// Function syncSlotCounts (un client ne peut pas lire les commandes des
  /// autres pour compter lui-même). Lecture publique.
  Stream<Map<String, int>> watchSlotCounts(String shopId) {
    return _db
        .collection(FirestorePaths.slotCounts)
        .doc(shopId)
        .snapshots()
        .map((doc) => _parseCounts(doc.data()));
  }

  /// Lecture unique (serveur) du nombre de réservations d'un créneau.
  Future<int> fetchSlotCount(String shopId, String slot) async {
    final doc = await _db
        .collection(FirestorePaths.slotCounts)
        .doc(shopId)
        .get(const GetOptions(source: Source.server));
    return _parseCounts(doc.data())[slot] ?? 0;
  }

  static Map<String, int> _parseCounts(Map<String, dynamic>? data) {
    final raw = data?['counts'];
    if (raw is! Map) return {};
    return raw.map((k, v) => MapEntry(k as String, (v as num).toInt()));
  }

  /// Commandes d'un magasin depuis une date donnée — utilisé par le récap
  /// commerçant (regroupement jour / semaine / mois côté client).
  Stream<List<Order>> watchShopOrdersSince(String shopId, DateTime since) {
    return _col
        .where('shopId', isEqualTo: shopId)
        .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(since))
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) {
              try {
                return Order.fromFirestore(doc);
              } catch (_) {
                return null;
              }
            })
            .whereType<Order>()
            .toList());
  }

  /// Stream d'une commande précise (récap client temps réel).
  Stream<Order?> watchOrder(String orderId) {
    return _col.doc(orderId).snapshots().map((doc) {
      if (!doc.exists) return null;
      try {
        return Order.fromFirestore(doc);
      } catch (_) {
        return null;
      }
    });
  }

  /// Historique des commandes d'un client (toutes, plus récentes d'abord).
  /// Tri côté client pour éviter un index composite (clientId + createdAt).
  Stream<List<Order>> watchClientOrders(String clientId) {
    return _col
        .where('clientId', isEqualTo: clientId)
        .snapshots()
        .map((snap) {
      final orders = snap.docs
          .map((doc) {
            try {
              return Order.fromFirestore(doc);
            } catch (_) {
              return null;
            }
          })
          .whereType<Order>()
          .toList();
      orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return orders;
    });
  }
}

// ── Providers ─────────────────────────────────────────────────────────────

final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  return OrderRepository(FirebaseFirestore.instance);
});

// Les flux de commandes (lecture protégée) dépendent de [currentUidProvider] :
// ils sont recréés à chaque connexion / déconnexion / changement de compte,
// au lieu de garder une erreur permission-denied reçue pendant la déconnexion.

/// Stream des commandes actives pour un magasin donné.
final activeOrdersProvider =
    StreamProvider.family<List<Order>, String>((ref, shopId) {
  if (ref.watch(currentUidProvider) == null || shopId.isEmpty) {
    return Stream.value(const []);
  }
  return ref.watch(orderRepositoryProvider).watchActiveOrders(shopId);
});

/// Réservations par créneau d'un magasin (lecture publique).
final slotBookingsProvider =
    StreamProvider.autoDispose.family<Map<String, int>, String>((ref, shopId) {
  return ref.watch(orderRepositoryProvider).watchSlotCounts(shopId);
});

/// Stream de l'historique des commandes d'un client.
final clientOrdersProvider =
    StreamProvider.autoDispose.family<List<Order>, String>((ref, clientId) {
  if (ref.watch(currentUidProvider) == null) return Stream.value(const []);
  return ref.watch(orderRepositoryProvider).watchClientOrders(clientId);
});

/// Stream d'une commande unique (récap client).
final orderProvider =
    StreamProvider.autoDispose.family<Order?, String>((ref, orderId) {
  if (ref.watch(currentUidProvider) == null) return Stream.value(null);
  return ref.watch(orderRepositoryProvider).watchOrder(orderId);
});

/// Commandes du magasin sur les 12 derniers mois — source unique du récap
/// commerçant. La date de début est calée sur un début de mois pour rester
/// stable (sinon le provider serait recréé à chaque rebuild).
final shopOrdersHistoryProvider =
    StreamProvider.family<List<Order>, String>((ref, shopId) {
  if (ref.watch(currentUidProvider) == null) return Stream.value(const []);
  final now = DateTime.now();
  final since = DateTime(now.year, now.month - 11, 1);
  return ref.watch(orderRepositoryProvider).watchShopOrdersSince(shopId, since);
});
