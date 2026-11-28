// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'shop.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ShopAddress {

 String get street; String get city; String get postalCode;@NullableGeoPointConverter() GeoPoint? get geo;
/// Create a copy of ShopAddress
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShopAddressCopyWith<ShopAddress> get copyWith => _$ShopAddressCopyWithImpl<ShopAddress>(this as ShopAddress, _$identity);

  /// Serializes this ShopAddress to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShopAddress&&(identical(other.street, street) || other.street == street)&&(identical(other.city, city) || other.city == city)&&(identical(other.postalCode, postalCode) || other.postalCode == postalCode)&&(identical(other.geo, geo) || other.geo == geo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,street,city,postalCode,geo);

@override
String toString() {
  return 'ShopAddress(street: $street, city: $city, postalCode: $postalCode, geo: $geo)';
}


}

/// @nodoc
abstract mixin class $ShopAddressCopyWith<$Res>  {
  factory $ShopAddressCopyWith(ShopAddress value, $Res Function(ShopAddress) _then) = _$ShopAddressCopyWithImpl;
@useResult
$Res call({
 String street, String city, String postalCode,@NullableGeoPointConverter() GeoPoint? geo
});




}
/// @nodoc
class _$ShopAddressCopyWithImpl<$Res>
    implements $ShopAddressCopyWith<$Res> {
  _$ShopAddressCopyWithImpl(this._self, this._then);

  final ShopAddress _self;
  final $Res Function(ShopAddress) _then;

/// Create a copy of ShopAddress
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? street = null,Object? city = null,Object? postalCode = null,Object? geo = freezed,}) {
  return _then(_self.copyWith(
street: null == street ? _self.street : street // ignore: cast_nullable_to_non_nullable
as String,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,postalCode: null == postalCode ? _self.postalCode : postalCode // ignore: cast_nullable_to_non_nullable
as String,geo: freezed == geo ? _self.geo : geo // ignore: cast_nullable_to_non_nullable
as GeoPoint?,
  ));
}

}


/// Adds pattern-matching-related methods to [ShopAddress].
extension ShopAddressPatterns on ShopAddress {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShopAddress value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShopAddress() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShopAddress value)  $default,){
final _that = this;
switch (_that) {
case _ShopAddress():
return $default(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShopAddress value)?  $default,){
final _that = this;
switch (_that) {
case _ShopAddress() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String street,  String city,  String postalCode, @NullableGeoPointConverter()  GeoPoint? geo)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShopAddress() when $default != null:
return $default(_that.street,_that.city,_that.postalCode,_that.geo);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String street,  String city,  String postalCode, @NullableGeoPointConverter()  GeoPoint? geo)  $default,) {final _that = this;
switch (_that) {
case _ShopAddress():
return $default(_that.street,_that.city,_that.postalCode,_that.geo);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String street,  String city,  String postalCode, @NullableGeoPointConverter()  GeoPoint? geo)?  $default,) {final _that = this;
switch (_that) {
case _ShopAddress() when $default != null:
return $default(_that.street,_that.city,_that.postalCode,_that.geo);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ShopAddress implements ShopAddress {
  const _ShopAddress({required this.street, required this.city, required this.postalCode, @NullableGeoPointConverter() this.geo});
  factory _ShopAddress.fromJson(Map<String, dynamic> json) => _$ShopAddressFromJson(json);

@override final  String street;
@override final  String city;
@override final  String postalCode;
@override@NullableGeoPointConverter() final  GeoPoint? geo;

/// Create a copy of ShopAddress
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShopAddressCopyWith<_ShopAddress> get copyWith => __$ShopAddressCopyWithImpl<_ShopAddress>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ShopAddressToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShopAddress&&(identical(other.street, street) || other.street == street)&&(identical(other.city, city) || other.city == city)&&(identical(other.postalCode, postalCode) || other.postalCode == postalCode)&&(identical(other.geo, geo) || other.geo == geo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,street,city,postalCode,geo);

@override
String toString() {
  return 'ShopAddress(street: $street, city: $city, postalCode: $postalCode, geo: $geo)';
}


}

/// @nodoc
abstract mixin class _$ShopAddressCopyWith<$Res> implements $ShopAddressCopyWith<$Res> {
  factory _$ShopAddressCopyWith(_ShopAddress value, $Res Function(_ShopAddress) _then) = __$ShopAddressCopyWithImpl;
@override @useResult
$Res call({
 String street, String city, String postalCode,@NullableGeoPointConverter() GeoPoint? geo
});




}
/// @nodoc
class __$ShopAddressCopyWithImpl<$Res>
    implements _$ShopAddressCopyWith<$Res> {
  __$ShopAddressCopyWithImpl(this._self, this._then);

  final _ShopAddress _self;
  final $Res Function(_ShopAddress) _then;

/// Create a copy of ShopAddress
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? street = null,Object? city = null,Object? postalCode = null,Object? geo = freezed,}) {
  return _then(_ShopAddress(
street: null == street ? _self.street : street // ignore: cast_nullable_to_non_nullable
as String,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,postalCode: null == postalCode ? _self.postalCode : postalCode // ignore: cast_nullable_to_non_nullable
as String,geo: freezed == geo ? _self.geo : geo // ignore: cast_nullable_to_non_nullable
as GeoPoint?,
  ));
}


}


/// @nodoc
mixin _$ShopStats {

 int get productCount; int get pendingOrders;
/// Create a copy of ShopStats
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShopStatsCopyWith<ShopStats> get copyWith => _$ShopStatsCopyWithImpl<ShopStats>(this as ShopStats, _$identity);

  /// Serializes this ShopStats to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShopStats&&(identical(other.productCount, productCount) || other.productCount == productCount)&&(identical(other.pendingOrders, pendingOrders) || other.pendingOrders == pendingOrders));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,productCount,pendingOrders);

@override
String toString() {
  return 'ShopStats(productCount: $productCount, pendingOrders: $pendingOrders)';
}


}

/// @nodoc
abstract mixin class $ShopStatsCopyWith<$Res>  {
  factory $ShopStatsCopyWith(ShopStats value, $Res Function(ShopStats) _then) = _$ShopStatsCopyWithImpl;
@useResult
$Res call({
 int productCount, int pendingOrders
});




}
/// @nodoc
class _$ShopStatsCopyWithImpl<$Res>
    implements $ShopStatsCopyWith<$Res> {
  _$ShopStatsCopyWithImpl(this._self, this._then);

  final ShopStats _self;
  final $Res Function(ShopStats) _then;

/// Create a copy of ShopStats
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? productCount = null,Object? pendingOrders = null,}) {
  return _then(_self.copyWith(
productCount: null == productCount ? _self.productCount : productCount // ignore: cast_nullable_to_non_nullable
as int,pendingOrders: null == pendingOrders ? _self.pendingOrders : pendingOrders // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ShopStats].
extension ShopStatsPatterns on ShopStats {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShopStats value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShopStats() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShopStats value)  $default,){
final _that = this;
switch (_that) {
case _ShopStats():
return $default(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShopStats value)?  $default,){
final _that = this;
switch (_that) {
case _ShopStats() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int productCount,  int pendingOrders)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShopStats() when $default != null:
return $default(_that.productCount,_that.pendingOrders);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int productCount,  int pendingOrders)  $default,) {final _that = this;
switch (_that) {
case _ShopStats():
return $default(_that.productCount,_that.pendingOrders);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int productCount,  int pendingOrders)?  $default,) {final _that = this;
switch (_that) {
case _ShopStats() when $default != null:
return $default(_that.productCount,_that.pendingOrders);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ShopStats implements ShopStats {
  const _ShopStats({this.productCount = 0, this.pendingOrders = 0});
  factory _ShopStats.fromJson(Map<String, dynamic> json) => _$ShopStatsFromJson(json);

@override@JsonKey() final  int productCount;
@override@JsonKey() final  int pendingOrders;

/// Create a copy of ShopStats
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShopStatsCopyWith<_ShopStats> get copyWith => __$ShopStatsCopyWithImpl<_ShopStats>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ShopStatsToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShopStats&&(identical(other.productCount, productCount) || other.productCount == productCount)&&(identical(other.pendingOrders, pendingOrders) || other.pendingOrders == pendingOrders));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,productCount,pendingOrders);

@override
String toString() {
  return 'ShopStats(productCount: $productCount, pendingOrders: $pendingOrders)';
}


}

/// @nodoc
abstract mixin class _$ShopStatsCopyWith<$Res> implements $ShopStatsCopyWith<$Res> {
  factory _$ShopStatsCopyWith(_ShopStats value, $Res Function(_ShopStats) _then) = __$ShopStatsCopyWithImpl;
@override @useResult
$Res call({
 int productCount, int pendingOrders
});




}
/// @nodoc
class __$ShopStatsCopyWithImpl<$Res>
    implements _$ShopStatsCopyWith<$Res> {
  __$ShopStatsCopyWithImpl(this._self, this._then);

  final _ShopStats _self;
  final $Res Function(_ShopStats) _then;

/// Create a copy of ShopStats
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? productCount = null,Object? pendingOrders = null,}) {
  return _then(_ShopStats(
productCount: null == productCount ? _self.productCount : productCount // ignore: cast_nullable_to_non_nullable
as int,pendingOrders: null == pendingOrders ? _self.pendingOrders : pendingOrders // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$Shop {

 String get id; String get name; ShopCategory get category; String get ownerId; ShopAddress get address; String? get phone;/// Token encod� dans le QR code de la vitrine. Permet au client de
/// scanner et d'�tre redirig� directement vers le catalogue.
 String get qrToken;/// Horaires format�s. Cl�s : mon, tue, wed, thu, fri, sat, sun.
/// Valeur : "HH:mm-HH:mm" ou "closed".
 Map<String, String> get openingHours; bool get isOpen;/// Blocage administratif par le super admin : le magasin devient
/// invisible/indisponible côté client, quel que soit [isOpen]. Le
/// commerçant ne peut pas lever ce blocage lui-même.
 bool get blockedByAdmin; String? get logoUrl; ShopStats get stats;@TimestampConverter() DateTime get createdAt;@NullableTimestampConverter() DateTime? get updatedAt;
/// Create a copy of Shop
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShopCopyWith<Shop> get copyWith => _$ShopCopyWithImpl<Shop>(this as Shop, _$identity);

  /// Serializes this Shop to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Shop&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.category, category) || other.category == category)&&(identical(other.ownerId, ownerId) || other.ownerId == ownerId)&&(identical(other.address, address) || other.address == address)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.qrToken, qrToken) || other.qrToken == qrToken)&&const DeepCollectionEquality().equals(other.openingHours, openingHours)&&(identical(other.isOpen, isOpen) || other.isOpen == isOpen)&&(identical(other.blockedByAdmin, blockedByAdmin) || other.blockedByAdmin == blockedByAdmin)&&(identical(other.logoUrl, logoUrl) || other.logoUrl == logoUrl)&&(identical(other.stats, stats) || other.stats == stats)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,category,ownerId,address,phone,qrToken,const DeepCollectionEquality().hash(openingHours),isOpen,blockedByAdmin,logoUrl,stats,createdAt,updatedAt);

@override
String toString() {
  return 'Shop(id: $id, name: $name, category: $category, ownerId: $ownerId, address: $address, phone: $phone, qrToken: $qrToken, openingHours: $openingHours, isOpen: $isOpen, blockedByAdmin: $blockedByAdmin, logoUrl: $logoUrl, stats: $stats, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class $ShopCopyWith<$Res>  {
  factory $ShopCopyWith(Shop value, $Res Function(Shop) _then) = _$ShopCopyWithImpl;
@useResult
$Res call({
 String id, String name, ShopCategory category, String ownerId, ShopAddress address, String? phone, String qrToken, Map<String, String> openingHours, bool isOpen, bool blockedByAdmin, String? logoUrl, ShopStats stats,@TimestampConverter() DateTime createdAt,@NullableTimestampConverter() DateTime? updatedAt
});


$ShopAddressCopyWith<$Res> get address;$ShopStatsCopyWith<$Res> get stats;

}
/// @nodoc
class _$ShopCopyWithImpl<$Res>
    implements $ShopCopyWith<$Res> {
  _$ShopCopyWithImpl(this._self, this._then);

  final Shop _self;
  final $Res Function(Shop) _then;

/// Create a copy of Shop
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? category = null,Object? ownerId = null,Object? address = null,Object? phone = freezed,Object? qrToken = null,Object? openingHours = null,Object? isOpen = null,Object? blockedByAdmin = null,Object? logoUrl = freezed,Object? stats = null,Object? createdAt = null,Object? updatedAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as ShopCategory,ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as ShopAddress,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,qrToken: null == qrToken ? _self.qrToken : qrToken // ignore: cast_nullable_to_non_nullable
as String,openingHours: null == openingHours ? _self.openingHours : openingHours // ignore: cast_nullable_to_non_nullable
as Map<String, String>,isOpen: null == isOpen ? _self.isOpen : isOpen // ignore: cast_nullable_to_non_nullable
as bool,blockedByAdmin: null == blockedByAdmin ? _self.blockedByAdmin : blockedByAdmin // ignore: cast_nullable_to_non_nullable
as bool,logoUrl: freezed == logoUrl ? _self.logoUrl : logoUrl // ignore: cast_nullable_to_non_nullable
as String?,stats: null == stats ? _self.stats : stats // ignore: cast_nullable_to_non_nullable
as ShopStats,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of Shop
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ShopAddressCopyWith<$Res> get address {
  
  return $ShopAddressCopyWith<$Res>(_self.address, (value) {
    return _then(_self.copyWith(address: value));
  });
}/// Create a copy of Shop
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ShopStatsCopyWith<$Res> get stats {
  
  return $ShopStatsCopyWith<$Res>(_self.stats, (value) {
    return _then(_self.copyWith(stats: value));
  });
}
}


/// Adds pattern-matching-related methods to [Shop].
extension ShopPatterns on Shop {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Shop value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Shop() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Shop value)  $default,){
final _that = this;
switch (_that) {
case _Shop():
return $default(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Shop value)?  $default,){
final _that = this;
switch (_that) {
case _Shop() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  ShopCategory category,  String ownerId,  ShopAddress address,  String? phone,  String qrToken,  Map<String, String> openingHours,  bool isOpen,  bool blockedByAdmin,  String? logoUrl,  ShopStats stats, @TimestampConverter()  DateTime createdAt, @NullableTimestampConverter()  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Shop() when $default != null:
return $default(_that.id,_that.name,_that.category,_that.ownerId,_that.address,_that.phone,_that.qrToken,_that.openingHours,_that.isOpen,_that.blockedByAdmin,_that.logoUrl,_that.stats,_that.createdAt,_that.updatedAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  ShopCategory category,  String ownerId,  ShopAddress address,  String? phone,  String qrToken,  Map<String, String> openingHours,  bool isOpen,  bool blockedByAdmin,  String? logoUrl,  ShopStats stats, @TimestampConverter()  DateTime createdAt, @NullableTimestampConverter()  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _Shop():
return $default(_that.id,_that.name,_that.category,_that.ownerId,_that.address,_that.phone,_that.qrToken,_that.openingHours,_that.isOpen,_that.blockedByAdmin,_that.logoUrl,_that.stats,_that.createdAt,_that.updatedAt);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  ShopCategory category,  String ownerId,  ShopAddress address,  String? phone,  String qrToken,  Map<String, String> openingHours,  bool isOpen,  bool blockedByAdmin,  String? logoUrl,  ShopStats stats, @TimestampConverter()  DateTime createdAt, @NullableTimestampConverter()  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _Shop() when $default != null:
return $default(_that.id,_that.name,_that.category,_that.ownerId,_that.address,_that.phone,_that.qrToken,_that.openingHours,_that.isOpen,_that.blockedByAdmin,_that.logoUrl,_that.stats,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Shop extends Shop {
  const _Shop({required this.id, required this.name, required this.category, required this.ownerId, required this.address, this.phone, required this.qrToken, final  Map<String, String> openingHours = const <String, String>{}, this.isOpen = true, this.blockedByAdmin = false, this.logoUrl, this.stats = const ShopStats(), @TimestampConverter() required this.createdAt, @NullableTimestampConverter() this.updatedAt}): _openingHours = openingHours,super._();
  factory _Shop.fromJson(Map<String, dynamic> json) => _$ShopFromJson(json);

@override final  String id;
@override final  String name;
@override final  ShopCategory category;
@override final  String ownerId;
@override final  ShopAddress address;
@override final  String? phone;
/// Token encod� dans le QR code de la vitrine. Permet au client de
/// scanner et d'�tre redirig� directement vers le catalogue.
@override final  String qrToken;
/// Horaires format�s. Cl�s : mon, tue, wed, thu, fri, sat, sun.
/// Valeur : "HH:mm-HH:mm" ou "closed".
 final  Map<String, String> _openingHours;
/// Horaires format�s. Cl�s : mon, tue, wed, thu, fri, sat, sun.
/// Valeur : "HH:mm-HH:mm" ou "closed".
@override@JsonKey() Map<String, String> get openingHours {
  if (_openingHours is EqualUnmodifiableMapView) return _openingHours;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_openingHours);
}

@override@JsonKey() final  bool isOpen;
/// Blocage administratif par le super admin : le magasin devient
/// invisible/indisponible côté client, quel que soit [isOpen]. Le
/// commerçant ne peut pas lever ce blocage lui-même.
@override@JsonKey() final  bool blockedByAdmin;
@override final  String? logoUrl;
@override@JsonKey() final  ShopStats stats;
@override@TimestampConverter() final  DateTime createdAt;
@override@NullableTimestampConverter() final  DateTime? updatedAt;

/// Create a copy of Shop
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShopCopyWith<_Shop> get copyWith => __$ShopCopyWithImpl<_Shop>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ShopToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Shop&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.category, category) || other.category == category)&&(identical(other.ownerId, ownerId) || other.ownerId == ownerId)&&(identical(other.address, address) || other.address == address)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.qrToken, qrToken) || other.qrToken == qrToken)&&const DeepCollectionEquality().equals(other._openingHours, _openingHours)&&(identical(other.isOpen, isOpen) || other.isOpen == isOpen)&&(identical(other.blockedByAdmin, blockedByAdmin) || other.blockedByAdmin == blockedByAdmin)&&(identical(other.logoUrl, logoUrl) || other.logoUrl == logoUrl)&&(identical(other.stats, stats) || other.stats == stats)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,category,ownerId,address,phone,qrToken,const DeepCollectionEquality().hash(_openingHours),isOpen,blockedByAdmin,logoUrl,stats,createdAt,updatedAt);

@override
String toString() {
  return 'Shop(id: $id, name: $name, category: $category, ownerId: $ownerId, address: $address, phone: $phone, qrToken: $qrToken, openingHours: $openingHours, isOpen: $isOpen, blockedByAdmin: $blockedByAdmin, logoUrl: $logoUrl, stats: $stats, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$ShopCopyWith<$Res> implements $ShopCopyWith<$Res> {
  factory _$ShopCopyWith(_Shop value, $Res Function(_Shop) _then) = __$ShopCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, ShopCategory category, String ownerId, ShopAddress address, String? phone, String qrToken, Map<String, String> openingHours, bool isOpen, bool blockedByAdmin, String? logoUrl, ShopStats stats,@TimestampConverter() DateTime createdAt,@NullableTimestampConverter() DateTime? updatedAt
});


@override $ShopAddressCopyWith<$Res> get address;@override $ShopStatsCopyWith<$Res> get stats;

}
/// @nodoc
class __$ShopCopyWithImpl<$Res>
    implements _$ShopCopyWith<$Res> {
  __$ShopCopyWithImpl(this._self, this._then);

  final _Shop _self;
  final $Res Function(_Shop) _then;

/// Create a copy of Shop
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? category = null,Object? ownerId = null,Object? address = null,Object? phone = freezed,Object? qrToken = null,Object? openingHours = null,Object? isOpen = null,Object? blockedByAdmin = null,Object? logoUrl = freezed,Object? stats = null,Object? createdAt = null,Object? updatedAt = freezed,}) {
  return _then(_Shop(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as ShopCategory,ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as ShopAddress,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,qrToken: null == qrToken ? _self.qrToken : qrToken // ignore: cast_nullable_to_non_nullable
as String,openingHours: null == openingHours ? _self._openingHours : openingHours // ignore: cast_nullable_to_non_nullable
as Map<String, String>,isOpen: null == isOpen ? _self.isOpen : isOpen // ignore: cast_nullable_to_non_nullable
as bool,blockedByAdmin: null == blockedByAdmin ? _self.blockedByAdmin : blockedByAdmin // ignore: cast_nullable_to_non_nullable
as bool,logoUrl: freezed == logoUrl ? _self.logoUrl : logoUrl // ignore: cast_nullable_to_non_nullable
as String?,stats: null == stats ? _self.stats : stats // ignore: cast_nullable_to_non_nullable
as ShopStats,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of Shop
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ShopAddressCopyWith<$Res> get address {
  
  return $ShopAddressCopyWith<$Res>(_self.address, (value) {
    return _then(_self.copyWith(address: value));
  });
}/// Create a copy of Shop
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ShopStatsCopyWith<$Res> get stats {
  
  return $ShopStatsCopyWith<$Res>(_self.stats, (value) {
    return _then(_self.copyWith(stats: value));
  });
}
}

// dart format on
