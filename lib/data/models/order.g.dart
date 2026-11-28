// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_OrderStatusChange _$OrderStatusChangeFromJson(Map<String, dynamic> json) =>
    _OrderStatusChange(
      status: $enumDecode(_$OrderStatusEnumMap, json['status']),
      at: const TimestampConverter().fromJson(json['at'] as Object),
      note: json['note'] as String?,
    );

Map<String, dynamic> _$OrderStatusChangeToJson(_OrderStatusChange instance) =>
    <String, dynamic>{
      'status': _$OrderStatusEnumMap[instance.status]!,
      'at': const TimestampConverter().toJson(instance.at),
      'note': instance.note,
    };

const _$OrderStatusEnumMap = {
  OrderStatus.pending: 'pending',
  OrderStatus.preparing: 'preparing',
  OrderStatus.ready: 'ready',
  OrderStatus.completed: 'completed',
  OrderStatus.cancelled: 'cancelled',
};

_OrderItem _$OrderItemFromJson(Map<String, dynamic> json) => _OrderItem(
  productId: json['productId'] as String,
  name: json['name'] as String,
  price: (json['price'] as num).toDouble(),
  qty: (json['qty'] as num).toInt(),
  scanned: json['scanned'] as bool? ?? false,
  finalQty: (json['finalQty'] as num?)?.toInt(),
  finalPrice: (json['finalPrice'] as num?)?.toDouble(),
);

Map<String, dynamic> _$OrderItemToJson(_OrderItem instance) =>
    <String, dynamic>{
      'productId': instance.productId,
      'name': instance.name,
      'price': instance.price,
      'qty': instance.qty,
      'scanned': instance.scanned,
      'finalQty': instance.finalQty,
      'finalPrice': instance.finalPrice,
    };

_Order _$OrderFromJson(Map<String, dynamic> json) => _Order(
  id: json['id'] as String,
  shopId: json['shopId'] as String,
  shopName: json['shopName'] as String,
  clientId: json['clientId'] as String,
  customerPhone: json['customerPhone'] as String,
  customerName: json['customerName'] as String?,
  items: (json['items'] as List<dynamic>)
      .map((e) => OrderItem.fromJson(e as Map<String, dynamic>))
      .toList(),
  totalEstimated: (json['totalEstimated'] as num).toDouble(),
  totalFinal: (json['totalFinal'] as num?)?.toDouble(),
  currency: json['currency'] as String? ?? 'EUR',
  status:
      $enumDecodeNullable(_$OrderStatusEnumMap, json['status']) ??
      OrderStatus.pending,
  pickupCode: json['pickupCode'] as String?,
  pickupSlot: json['pickupSlot'] as String?,
  createdAt: const TimestampConverter().fromJson(json['createdAt'] as Object),
  readyAt: const NullableTimestampConverter().fromJson(json['readyAt']),
  completedAt: const NullableTimestampConverter().fromJson(json['completedAt']),
  cancelledAt: const NullableTimestampConverter().fromJson(json['cancelledAt']),
  statusHistory:
      (json['statusHistory'] as List<dynamic>?)
          ?.map((e) => OrderStatusChange.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <OrderStatusChange>[],
);

Map<String, dynamic> _$OrderToJson(_Order instance) => <String, dynamic>{
  'id': instance.id,
  'shopId': instance.shopId,
  'shopName': instance.shopName,
  'clientId': instance.clientId,
  'customerPhone': instance.customerPhone,
  'customerName': instance.customerName,
  'items': instance.items,
  'totalEstimated': instance.totalEstimated,
  'totalFinal': instance.totalFinal,
  'currency': instance.currency,
  'status': _$OrderStatusEnumMap[instance.status]!,
  'pickupCode': instance.pickupCode,
  'pickupSlot': instance.pickupSlot,
  'createdAt': const TimestampConverter().toJson(instance.createdAt),
  'readyAt': const NullableTimestampConverter().toJson(instance.readyAt),
  'completedAt': const NullableTimestampConverter().toJson(
    instance.completedAt,
  ),
  'cancelledAt': const NullableTimestampConverter().toJson(
    instance.cancelledAt,
  ),
  'statusHistory': instance.statusHistory,
};
