// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Product _$ProductFromJson(Map<String, dynamic> json) => _Product(
  id: json['id'] as String,
  shopId: json['shopId'] as String,
  name: json['name'] as String,
  description: json['description'] as String?,
  price: (json['price'] as num).toDouble(),
  bulkPrice: (json['bulkPrice'] as num?)?.toDouble(),
  salePrice: (json['salePrice'] as num?)?.toDouble(),
  currency: json['currency'] as String? ?? 'EUR',
  ean: json['ean'] as String?,
  imageUrl: json['imageUrl'] as String?,
  category: json['category'] as String?,
  isAvailable: json['isAvailable'] as bool? ?? true,
  stockHint:
      $enumDecodeNullable(_$StockHintEnumMap, json['stockHint']) ??
      StockHint.ok,
  createdAt: const TimestampConverter().fromJson(json['createdAt'] as Object),
  updatedAt: const NullableTimestampConverter().fromJson(json['updatedAt']),
);

Map<String, dynamic> _$ProductToJson(_Product instance) => <String, dynamic>{
  'id': instance.id,
  'shopId': instance.shopId,
  'name': instance.name,
  'description': instance.description,
  'price': instance.price,
  'bulkPrice': instance.bulkPrice,
  'salePrice': instance.salePrice,
  'currency': instance.currency,
  'ean': instance.ean,
  'imageUrl': instance.imageUrl,
  'category': instance.category,
  'isAvailable': instance.isAvailable,
  'stockHint': _$StockHintEnumMap[instance.stockHint]!,
  'createdAt': const TimestampConverter().toJson(instance.createdAt),
  'updatedAt': const NullableTimestampConverter().toJson(instance.updatedAt),
};

const _$StockHintEnumMap = {
  StockHint.ok: 'ok',
  StockHint.low: 'low',
  StockHint.out: 'out',
};
