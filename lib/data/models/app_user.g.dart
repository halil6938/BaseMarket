// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AppUser _$AppUserFromJson(Map<String, dynamic> json) => _AppUser(
  uid: json['uid'] as String,
  role:
      $enumDecodeNullable(_$AppUserRoleEnumMap, json['role']) ??
      AppUserRole.client,
  displayName: json['displayName'] as String?,
  firstName: json['firstName'] as String?,
  lastName: json['lastName'] as String?,
  phone: json['phone'] as String?,
  email: json['email'] as String?,
  fcmTokens:
      (json['fcmTokens'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  favoriteShops:
      (json['favoriteShops'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  ownedShopId: json['ownedShopId'] as String?,
  createdAt: const NullableTimestampConverter().fromJson(json['createdAt']),
  lastSeenAt: const NullableTimestampConverter().fromJson(json['lastSeenAt']),
);

Map<String, dynamic> _$AppUserToJson(_AppUser instance) => <String, dynamic>{
  'uid': instance.uid,
  'role': _$AppUserRoleEnumMap[instance.role]!,
  'displayName': instance.displayName,
  'firstName': instance.firstName,
  'lastName': instance.lastName,
  'phone': instance.phone,
  'email': instance.email,
  'fcmTokens': instance.fcmTokens,
  'favoriteShops': instance.favoriteShops,
  'ownedShopId': instance.ownedShopId,
  'createdAt': const NullableTimestampConverter().toJson(instance.createdAt),
  'lastSeenAt': const NullableTimestampConverter().toJson(instance.lastSeenAt),
};

const _$AppUserRoleEnumMap = {
  AppUserRole.client: 'client',
  AppUserRole.merchant: 'merchant',
  AppUserRole.admin: 'admin',
  AppUserRole.superadmin: 'superadmin',
};
