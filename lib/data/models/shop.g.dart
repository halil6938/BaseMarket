// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shop.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ShopAddress _$ShopAddressFromJson(Map<String, dynamic> json) => _ShopAddress(
  street: json['street'] as String,
  city: json['city'] as String,
  postalCode: json['postalCode'] as String,
  geo: const NullableGeoPointConverter().fromJson(json['geo']),
);

Map<String, dynamic> _$ShopAddressToJson(_ShopAddress instance) =>
    <String, dynamic>{
      'street': instance.street,
      'city': instance.city,
      'postalCode': instance.postalCode,
      'geo': const NullableGeoPointConverter().toJson(instance.geo),
    };

_ShopStats _$ShopStatsFromJson(Map<String, dynamic> json) => _ShopStats(
  productCount: (json['productCount'] as num?)?.toInt() ?? 0,
  pendingOrders: (json['pendingOrders'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$ShopStatsToJson(_ShopStats instance) =>
    <String, dynamic>{
      'productCount': instance.productCount,
      'pendingOrders': instance.pendingOrders,
    };

_Shop _$ShopFromJson(Map<String, dynamic> json) => _Shop(
  id: json['id'] as String,
  name: json['name'] as String,
  category: $enumDecode(_$ShopCategoryEnumMap, json['category']),
  ownerId: json['ownerId'] as String,
  address: ShopAddress.fromJson(json['address'] as Map<String, dynamic>),
  phone: json['phone'] as String?,
  qrToken: json['qrToken'] as String,
  openingHours:
      (json['openingHours'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as String),
      ) ??
      const <String, String>{},
  isOpen: json['isOpen'] as bool? ?? true,
  blockedByAdmin: json['blockedByAdmin'] as bool? ?? false,
  logoUrl: json['logoUrl'] as String?,
  stats: json['stats'] == null
      ? const ShopStats()
      : ShopStats.fromJson(json['stats'] as Map<String, dynamic>),
  createdAt: const TimestampConverter().fromJson(json['createdAt'] as Object),
  updatedAt: const NullableTimestampConverter().fromJson(json['updatedAt']),
);

Map<String, dynamic> _$ShopToJson(_Shop instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'category': _$ShopCategoryEnumMap[instance.category]!,
  'ownerId': instance.ownerId,
  'address': instance.address,
  'phone': instance.phone,
  'qrToken': instance.qrToken,
  'openingHours': instance.openingHours,
  'isOpen': instance.isOpen,
  'blockedByAdmin': instance.blockedByAdmin,
  'logoUrl': instance.logoUrl,
  'stats': instance.stats,
  'createdAt': const TimestampConverter().toJson(instance.createdAt),
  'updatedAt': const NullableTimestampConverter().toJson(instance.updatedAt),
};

const _$ShopCategoryEnumMap = {
  ShopCategory.bakery: 'bakery',
  ShopCategory.grocery: 'grocery',
  ShopCategory.butcher: 'butcher',
  ShopCategory.pharmacy: 'pharmacy',
  ShopCategory.florist: 'florist',
  ShopCategory.tobacco: 'tobacco',
  ShopCategory.other: 'other',
};
