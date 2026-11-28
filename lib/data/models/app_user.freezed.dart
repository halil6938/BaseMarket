// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_user.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AppUser {

 String get uid; AppUserRole get role; String? get displayName; String? get firstName; String? get lastName; String? get phone; String? get email;/// Tokens FCM multi-device. Utile si on bascule sur la strat�gie B (CF).
 List<String> get fcmTokens;/// Magasins favoris du client (acc�s rapide au catalogue).
 List<String> get favoriteShops;/// shopId poss�d� si ce user est aussi commer�ant. Null sinon.
 String? get ownedShopId;@NullableTimestampConverter() DateTime? get createdAt;@NullableTimestampConverter() DateTime? get lastSeenAt;
/// Create a copy of AppUser
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppUserCopyWith<AppUser> get copyWith => _$AppUserCopyWithImpl<AppUser>(this as AppUser, _$identity);

  /// Serializes this AppUser to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppUser&&(identical(other.uid, uid) || other.uid == uid)&&(identical(other.role, role) || other.role == role)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.email, email) || other.email == email)&&const DeepCollectionEquality().equals(other.fcmTokens, fcmTokens)&&const DeepCollectionEquality().equals(other.favoriteShops, favoriteShops)&&(identical(other.ownedShopId, ownedShopId) || other.ownedShopId == ownedShopId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.lastSeenAt, lastSeenAt) || other.lastSeenAt == lastSeenAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,uid,role,displayName,firstName,lastName,phone,email,const DeepCollectionEquality().hash(fcmTokens),const DeepCollectionEquality().hash(favoriteShops),ownedShopId,createdAt,lastSeenAt);

@override
String toString() {
  return 'AppUser(uid: $uid, role: $role, displayName: $displayName, firstName: $firstName, lastName: $lastName, phone: $phone, email: $email, fcmTokens: $fcmTokens, favoriteShops: $favoriteShops, ownedShopId: $ownedShopId, createdAt: $createdAt, lastSeenAt: $lastSeenAt)';
}


}

/// @nodoc
abstract mixin class $AppUserCopyWith<$Res>  {
  factory $AppUserCopyWith(AppUser value, $Res Function(AppUser) _then) = _$AppUserCopyWithImpl;
@useResult
$Res call({
 String uid, AppUserRole role, String? displayName, String? firstName, String? lastName, String? phone, String? email, List<String> fcmTokens, List<String> favoriteShops, String? ownedShopId,@NullableTimestampConverter() DateTime? createdAt,@NullableTimestampConverter() DateTime? lastSeenAt
});




}
/// @nodoc
class _$AppUserCopyWithImpl<$Res>
    implements $AppUserCopyWith<$Res> {
  _$AppUserCopyWithImpl(this._self, this._then);

  final AppUser _self;
  final $Res Function(AppUser) _then;

/// Create a copy of AppUser
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? uid = null,Object? role = null,Object? displayName = freezed,Object? firstName = freezed,Object? lastName = freezed,Object? phone = freezed,Object? email = freezed,Object? fcmTokens = null,Object? favoriteShops = null,Object? ownedShopId = freezed,Object? createdAt = freezed,Object? lastSeenAt = freezed,}) {
  return _then(_self.copyWith(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as AppUserRole,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,firstName: freezed == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String?,lastName: freezed == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,fcmTokens: null == fcmTokens ? _self.fcmTokens : fcmTokens // ignore: cast_nullable_to_non_nullable
as List<String>,favoriteShops: null == favoriteShops ? _self.favoriteShops : favoriteShops // ignore: cast_nullable_to_non_nullable
as List<String>,ownedShopId: freezed == ownedShopId ? _self.ownedShopId : ownedShopId // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastSeenAt: freezed == lastSeenAt ? _self.lastSeenAt : lastSeenAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [AppUser].
extension AppUserPatterns on AppUser {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppUser value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppUser() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppUser value)  $default,){
final _that = this;
switch (_that) {
case _AppUser():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppUser value)?  $default,){
final _that = this;
switch (_that) {
case _AppUser() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String uid,  AppUserRole role,  String? displayName,  String? firstName,  String? lastName,  String? phone,  String? email,  List<String> fcmTokens,  List<String> favoriteShops,  String? ownedShopId, @NullableTimestampConverter()  DateTime? createdAt, @NullableTimestampConverter()  DateTime? lastSeenAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppUser() when $default != null:
return $default(_that.uid,_that.role,_that.displayName,_that.firstName,_that.lastName,_that.phone,_that.email,_that.fcmTokens,_that.favoriteShops,_that.ownedShopId,_that.createdAt,_that.lastSeenAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String uid,  AppUserRole role,  String? displayName,  String? firstName,  String? lastName,  String? phone,  String? email,  List<String> fcmTokens,  List<String> favoriteShops,  String? ownedShopId, @NullableTimestampConverter()  DateTime? createdAt, @NullableTimestampConverter()  DateTime? lastSeenAt)  $default,) {final _that = this;
switch (_that) {
case _AppUser():
return $default(_that.uid,_that.role,_that.displayName,_that.firstName,_that.lastName,_that.phone,_that.email,_that.fcmTokens,_that.favoriteShops,_that.ownedShopId,_that.createdAt,_that.lastSeenAt);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String uid,  AppUserRole role,  String? displayName,  String? firstName,  String? lastName,  String? phone,  String? email,  List<String> fcmTokens,  List<String> favoriteShops,  String? ownedShopId, @NullableTimestampConverter()  DateTime? createdAt, @NullableTimestampConverter()  DateTime? lastSeenAt)?  $default,) {final _that = this;
switch (_that) {
case _AppUser() when $default != null:
return $default(_that.uid,_that.role,_that.displayName,_that.firstName,_that.lastName,_that.phone,_that.email,_that.fcmTokens,_that.favoriteShops,_that.ownedShopId,_that.createdAt,_that.lastSeenAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AppUser extends AppUser {
  const _AppUser({required this.uid, this.role = AppUserRole.client, this.displayName, this.firstName, this.lastName, this.phone, this.email, final  List<String> fcmTokens = const <String>[], final  List<String> favoriteShops = const <String>[], this.ownedShopId, @NullableTimestampConverter() this.createdAt, @NullableTimestampConverter() this.lastSeenAt}): _fcmTokens = fcmTokens,_favoriteShops = favoriteShops,super._();
  factory _AppUser.fromJson(Map<String, dynamic> json) => _$AppUserFromJson(json);

@override final  String uid;
@override@JsonKey() final  AppUserRole role;
@override final  String? displayName;
@override final  String? firstName;
@override final  String? lastName;
@override final  String? phone;
@override final  String? email;
/// Tokens FCM multi-device. Utile si on bascule sur la strat�gie B (CF).
 final  List<String> _fcmTokens;
/// Tokens FCM multi-device. Utile si on bascule sur la strat�gie B (CF).
@override@JsonKey() List<String> get fcmTokens {
  if (_fcmTokens is EqualUnmodifiableListView) return _fcmTokens;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_fcmTokens);
}

/// Magasins favoris du client (acc�s rapide au catalogue).
 final  List<String> _favoriteShops;
/// Magasins favoris du client (acc�s rapide au catalogue).
@override@JsonKey() List<String> get favoriteShops {
  if (_favoriteShops is EqualUnmodifiableListView) return _favoriteShops;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_favoriteShops);
}

/// shopId poss�d� si ce user est aussi commer�ant. Null sinon.
@override final  String? ownedShopId;
@override@NullableTimestampConverter() final  DateTime? createdAt;
@override@NullableTimestampConverter() final  DateTime? lastSeenAt;

/// Create a copy of AppUser
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppUserCopyWith<_AppUser> get copyWith => __$AppUserCopyWithImpl<_AppUser>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppUserToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppUser&&(identical(other.uid, uid) || other.uid == uid)&&(identical(other.role, role) || other.role == role)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.email, email) || other.email == email)&&const DeepCollectionEquality().equals(other._fcmTokens, _fcmTokens)&&const DeepCollectionEquality().equals(other._favoriteShops, _favoriteShops)&&(identical(other.ownedShopId, ownedShopId) || other.ownedShopId == ownedShopId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.lastSeenAt, lastSeenAt) || other.lastSeenAt == lastSeenAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,uid,role,displayName,firstName,lastName,phone,email,const DeepCollectionEquality().hash(_fcmTokens),const DeepCollectionEquality().hash(_favoriteShops),ownedShopId,createdAt,lastSeenAt);

@override
String toString() {
  return 'AppUser(uid: $uid, role: $role, displayName: $displayName, firstName: $firstName, lastName: $lastName, phone: $phone, email: $email, fcmTokens: $fcmTokens, favoriteShops: $favoriteShops, ownedShopId: $ownedShopId, createdAt: $createdAt, lastSeenAt: $lastSeenAt)';
}


}

/// @nodoc
abstract mixin class _$AppUserCopyWith<$Res> implements $AppUserCopyWith<$Res> {
  factory _$AppUserCopyWith(_AppUser value, $Res Function(_AppUser) _then) = __$AppUserCopyWithImpl;
@override @useResult
$Res call({
 String uid, AppUserRole role, String? displayName, String? firstName, String? lastName, String? phone, String? email, List<String> fcmTokens, List<String> favoriteShops, String? ownedShopId,@NullableTimestampConverter() DateTime? createdAt,@NullableTimestampConverter() DateTime? lastSeenAt
});




}
/// @nodoc
class __$AppUserCopyWithImpl<$Res>
    implements _$AppUserCopyWith<$Res> {
  __$AppUserCopyWithImpl(this._self, this._then);

  final _AppUser _self;
  final $Res Function(_AppUser) _then;

/// Create a copy of AppUser
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? uid = null,Object? role = null,Object? displayName = freezed,Object? firstName = freezed,Object? lastName = freezed,Object? phone = freezed,Object? email = freezed,Object? fcmTokens = null,Object? favoriteShops = null,Object? ownedShopId = freezed,Object? createdAt = freezed,Object? lastSeenAt = freezed,}) {
  return _then(_AppUser(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as AppUserRole,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,firstName: freezed == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String?,lastName: freezed == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,fcmTokens: null == fcmTokens ? _self._fcmTokens : fcmTokens // ignore: cast_nullable_to_non_nullable
as List<String>,favoriteShops: null == favoriteShops ? _self._favoriteShops : favoriteShops // ignore: cast_nullable_to_non_nullable
as List<String>,ownedShopId: freezed == ownedShopId ? _self.ownedShopId : ownedShopId // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastSeenAt: freezed == lastSeenAt ? _self.lastSeenAt : lastSeenAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
