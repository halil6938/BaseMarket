import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'converters.dart';

part 'order.freezed.dart';
part 'order.g.dart';

/// Cycle de vie d'une commande.
///
///  pending    -> Commande re�ue, non vue par le commer�ant
///  preparing  -> Le commer�ant a commenc� � pr�parer / scanner
///  ready      -> Pr�te au retrait, [Order.pickupCode] g�n�r�
///  completed  -> Le client a r�cup�r�
///  cancelled  -> Annul�e (apr�s appel client, rupture totale, etc.)
enum OrderStatus { pending, preparing, ready, completed, cancelled }

/// Entr�e trace du changement de statut, append-only.
@freezed
sealed class OrderStatusChange with _$OrderStatusChange {
  const factory OrderStatusChange({
    required OrderStatus status,
    @TimestampConverter() required DateTime at,
    String? note,
  }) = _OrderStatusChange;

  factory OrderStatusChange.fromJson(Map<String, dynamic> json) =>
      _$OrderStatusChangeFromJson(json);
}

/// Ligne de commande, embarqu�e dans le document [Order].
///
/// On fige [name] et [price] au moment de la commande : si le commer�ant
/// change le prix apr�s coup, la commande existante n'est pas affect�e.
@freezed
sealed class OrderItem with _$OrderItem {
  const OrderItem._();

  const factory OrderItem({
    required String productId,
    required String name,
    required double price,
    required int qty,

    /// Pass� � true quand le commer�ant a scann� l'article physique.
    @Default(false) bool scanned,

    /// Quantit� ajust�e apr�s appel client (rupture partielle).
    int? finalQty,

    /// Prix ajust� (ex : au poids effectif pour un produit frais).
    double? finalPrice,
  }) = _OrderItem;

  factory OrderItem.fromJson(Map<String, dynamic> json) =>
      _$OrderItemFromJson(json);

  /// Montant effectif de la ligne : utilise les valeurs finales si pr�sentes.
  double get effectiveAmount {
    final q = finalQty ?? qty;
    final p = finalPrice ?? price;
    return q * p;
  }
}

/// Une commande pass�e par un client aupr�s d'un magasin.
///
/// Collection Firestore plate : `orders/{orderId}`. Requ�tes typiques :
///   - Commer�ant : `shopId == X && status == pending, ordered by createdAt`
///   - Client    : `clientId == me, ordered by createdAt desc`
@freezed
sealed class Order with _$Order {
  const Order._();

  const factory Order({
    required String id,
    required String shopId,

    /// D�norm�, �vite une lecture suppl�mentaire pour l'historique client.
    required String shopName,
    required String clientId,
    required String customerPhone,
    String? customerName,
    required List<OrderItem> items,

    /// Total estim� au moment de la commande.
    required double totalEstimated,

    /// Total calcul� apr�s scan complet ; null tant que non finalis�.
    double? totalFinal,
    @Default('EUR') String currency,
    @Default(OrderStatus.pending) OrderStatus status,

    /// Code 4 chiffres, g�n�r� c�t� client quand le statut passe � ready.
    String? pickupCode,

    /// Créneau horaire de retrait choisi par le client (ex : "10h30 – 11h00").
    String? pickupSlot,
    @TimestampConverter() required DateTime createdAt,
    @NullableTimestampConverter() DateTime? readyAt,
    @NullableTimestampConverter() DateTime? completedAt,
    @NullableTimestampConverter() DateTime? cancelledAt,
    @Default(<OrderStatusChange>[]) List<OrderStatusChange> statusHistory,
  }) = _Order;

  factory Order.fromJson(Map<String, dynamic> json) => _$OrderFromJson(json);

  factory Order.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return Order.fromJson({...data, 'id': doc.id});
  }

  Map<String, dynamic> toFirestore() {
    final json = toJson();
    json.remove('id');
    return json;
  }

  /// Total retenu pour affichage : final si disponible, sinon estim�.
  double get displayTotal => totalFinal ?? totalEstimated;

  int get totalItemCount =>
      items.fold(0, (acc, item) => acc + (item.finalQty ?? item.qty));

  bool get isClosed =>
      status == OrderStatus.completed || status == OrderStatus.cancelled;
}
