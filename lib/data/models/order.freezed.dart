// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'order.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$OrderStatusChange {

 OrderStatus get status;@TimestampConverter() DateTime get at; String? get note;
/// Create a copy of OrderStatusChange
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderStatusChangeCopyWith<OrderStatusChange> get copyWith => _$OrderStatusChangeCopyWithImpl<OrderStatusChange>(this as OrderStatusChange, _$identity);

  /// Serializes this OrderStatusChange to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderStatusChange&&(identical(other.status, status) || other.status == status)&&(identical(other.at, at) || other.at == at)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,status,at,note);

@override
String toString() {
  return 'OrderStatusChange(status: $status, at: $at, note: $note)';
}


}

/// @nodoc
abstract mixin class $OrderStatusChangeCopyWith<$Res>  {
  factory $OrderStatusChangeCopyWith(OrderStatusChange value, $Res Function(OrderStatusChange) _then) = _$OrderStatusChangeCopyWithImpl;
@useResult
$Res call({
 OrderStatus status,@TimestampConverter() DateTime at, String? note
});




}
/// @nodoc
class _$OrderStatusChangeCopyWithImpl<$Res>
    implements $OrderStatusChangeCopyWith<$Res> {
  _$OrderStatusChangeCopyWithImpl(this._self, this._then);

  final OrderStatusChange _self;
  final $Res Function(OrderStatusChange) _then;

/// Create a copy of OrderStatusChange
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? at = null,Object? note = freezed,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OrderStatus,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [OrderStatusChange].
extension OrderStatusChangePatterns on OrderStatusChange {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderStatusChange value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderStatusChange() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderStatusChange value)  $default,){
final _that = this;
switch (_that) {
case _OrderStatusChange():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderStatusChange value)?  $default,){
final _that = this;
switch (_that) {
case _OrderStatusChange() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( OrderStatus status, @TimestampConverter()  DateTime at,  String? note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderStatusChange() when $default != null:
return $default(_that.status,_that.at,_that.note);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( OrderStatus status, @TimestampConverter()  DateTime at,  String? note)  $default,) {final _that = this;
switch (_that) {
case _OrderStatusChange():
return $default(_that.status,_that.at,_that.note);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( OrderStatus status, @TimestampConverter()  DateTime at,  String? note)?  $default,) {final _that = this;
switch (_that) {
case _OrderStatusChange() when $default != null:
return $default(_that.status,_that.at,_that.note);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OrderStatusChange implements OrderStatusChange {
  const _OrderStatusChange({required this.status, @TimestampConverter() required this.at, this.note});
  factory _OrderStatusChange.fromJson(Map<String, dynamic> json) => _$OrderStatusChangeFromJson(json);

@override final  OrderStatus status;
@override@TimestampConverter() final  DateTime at;
@override final  String? note;

/// Create a copy of OrderStatusChange
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderStatusChangeCopyWith<_OrderStatusChange> get copyWith => __$OrderStatusChangeCopyWithImpl<_OrderStatusChange>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderStatusChangeToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderStatusChange&&(identical(other.status, status) || other.status == status)&&(identical(other.at, at) || other.at == at)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,status,at,note);

@override
String toString() {
  return 'OrderStatusChange(status: $status, at: $at, note: $note)';
}


}

/// @nodoc
abstract mixin class _$OrderStatusChangeCopyWith<$Res> implements $OrderStatusChangeCopyWith<$Res> {
  factory _$OrderStatusChangeCopyWith(_OrderStatusChange value, $Res Function(_OrderStatusChange) _then) = __$OrderStatusChangeCopyWithImpl;
@override @useResult
$Res call({
 OrderStatus status,@TimestampConverter() DateTime at, String? note
});




}
/// @nodoc
class __$OrderStatusChangeCopyWithImpl<$Res>
    implements _$OrderStatusChangeCopyWith<$Res> {
  __$OrderStatusChangeCopyWithImpl(this._self, this._then);

  final _OrderStatusChange _self;
  final $Res Function(_OrderStatusChange) _then;

/// Create a copy of OrderStatusChange
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? at = null,Object? note = freezed,}) {
  return _then(_OrderStatusChange(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OrderStatus,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$OrderItem {

 String get productId; String get name; double get price; int get qty;/// Pass� � true quand le commer�ant a scann� l'article physique.
 bool get scanned;/// Quantit� ajust�e apr�s appel client (rupture partielle).
 int? get finalQty;/// Prix ajust� (ex : au poids effectif pour un produit frais).
 double? get finalPrice;
/// Create a copy of OrderItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderItemCopyWith<OrderItem> get copyWith => _$OrderItemCopyWithImpl<OrderItem>(this as OrderItem, _$identity);

  /// Serializes this OrderItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderItem&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.name, name) || other.name == name)&&(identical(other.price, price) || other.price == price)&&(identical(other.qty, qty) || other.qty == qty)&&(identical(other.scanned, scanned) || other.scanned == scanned)&&(identical(other.finalQty, finalQty) || other.finalQty == finalQty)&&(identical(other.finalPrice, finalPrice) || other.finalPrice == finalPrice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,productId,name,price,qty,scanned,finalQty,finalPrice);

@override
String toString() {
  return 'OrderItem(productId: $productId, name: $name, price: $price, qty: $qty, scanned: $scanned, finalQty: $finalQty, finalPrice: $finalPrice)';
}


}

/// @nodoc
abstract mixin class $OrderItemCopyWith<$Res>  {
  factory $OrderItemCopyWith(OrderItem value, $Res Function(OrderItem) _then) = _$OrderItemCopyWithImpl;
@useResult
$Res call({
 String productId, String name, double price, int qty, bool scanned, int? finalQty, double? finalPrice
});




}
/// @nodoc
class _$OrderItemCopyWithImpl<$Res>
    implements $OrderItemCopyWith<$Res> {
  _$OrderItemCopyWithImpl(this._self, this._then);

  final OrderItem _self;
  final $Res Function(OrderItem) _then;

/// Create a copy of OrderItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? productId = null,Object? name = null,Object? price = null,Object? qty = null,Object? scanned = null,Object? finalQty = freezed,Object? finalPrice = freezed,}) {
  return _then(_self.copyWith(
productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as double,qty: null == qty ? _self.qty : qty // ignore: cast_nullable_to_non_nullable
as int,scanned: null == scanned ? _self.scanned : scanned // ignore: cast_nullable_to_non_nullable
as bool,finalQty: freezed == finalQty ? _self.finalQty : finalQty // ignore: cast_nullable_to_non_nullable
as int?,finalPrice: freezed == finalPrice ? _self.finalPrice : finalPrice // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [OrderItem].
extension OrderItemPatterns on OrderItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderItem value)  $default,){
final _that = this;
switch (_that) {
case _OrderItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderItem value)?  $default,){
final _that = this;
switch (_that) {
case _OrderItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String productId,  String name,  double price,  int qty,  bool scanned,  int? finalQty,  double? finalPrice)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderItem() when $default != null:
return $default(_that.productId,_that.name,_that.price,_that.qty,_that.scanned,_that.finalQty,_that.finalPrice);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String productId,  String name,  double price,  int qty,  bool scanned,  int? finalQty,  double? finalPrice)  $default,) {final _that = this;
switch (_that) {
case _OrderItem():
return $default(_that.productId,_that.name,_that.price,_that.qty,_that.scanned,_that.finalQty,_that.finalPrice);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String productId,  String name,  double price,  int qty,  bool scanned,  int? finalQty,  double? finalPrice)?  $default,) {final _that = this;
switch (_that) {
case _OrderItem() when $default != null:
return $default(_that.productId,_that.name,_that.price,_that.qty,_that.scanned,_that.finalQty,_that.finalPrice);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OrderItem extends OrderItem {
  const _OrderItem({required this.productId, required this.name, required this.price, required this.qty, this.scanned = false, this.finalQty, this.finalPrice}): super._();
  factory _OrderItem.fromJson(Map<String, dynamic> json) => _$OrderItemFromJson(json);

@override final  String productId;
@override final  String name;
@override final  double price;
@override final  int qty;
/// Pass� � true quand le commer�ant a scann� l'article physique.
@override@JsonKey() final  bool scanned;
/// Quantit� ajust�e apr�s appel client (rupture partielle).
@override final  int? finalQty;
/// Prix ajust� (ex : au poids effectif pour un produit frais).
@override final  double? finalPrice;

/// Create a copy of OrderItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderItemCopyWith<_OrderItem> get copyWith => __$OrderItemCopyWithImpl<_OrderItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderItemToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderItem&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.name, name) || other.name == name)&&(identical(other.price, price) || other.price == price)&&(identical(other.qty, qty) || other.qty == qty)&&(identical(other.scanned, scanned) || other.scanned == scanned)&&(identical(other.finalQty, finalQty) || other.finalQty == finalQty)&&(identical(other.finalPrice, finalPrice) || other.finalPrice == finalPrice));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,productId,name,price,qty,scanned,finalQty,finalPrice);

@override
String toString() {
  return 'OrderItem(productId: $productId, name: $name, price: $price, qty: $qty, scanned: $scanned, finalQty: $finalQty, finalPrice: $finalPrice)';
}


}

/// @nodoc
abstract mixin class _$OrderItemCopyWith<$Res> implements $OrderItemCopyWith<$Res> {
  factory _$OrderItemCopyWith(_OrderItem value, $Res Function(_OrderItem) _then) = __$OrderItemCopyWithImpl;
@override @useResult
$Res call({
 String productId, String name, double price, int qty, bool scanned, int? finalQty, double? finalPrice
});




}
/// @nodoc
class __$OrderItemCopyWithImpl<$Res>
    implements _$OrderItemCopyWith<$Res> {
  __$OrderItemCopyWithImpl(this._self, this._then);

  final _OrderItem _self;
  final $Res Function(_OrderItem) _then;

/// Create a copy of OrderItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? productId = null,Object? name = null,Object? price = null,Object? qty = null,Object? scanned = null,Object? finalQty = freezed,Object? finalPrice = freezed,}) {
  return _then(_OrderItem(
productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as double,qty: null == qty ? _self.qty : qty // ignore: cast_nullable_to_non_nullable
as int,scanned: null == scanned ? _self.scanned : scanned // ignore: cast_nullable_to_non_nullable
as bool,finalQty: freezed == finalQty ? _self.finalQty : finalQty // ignore: cast_nullable_to_non_nullable
as int?,finalPrice: freezed == finalPrice ? _self.finalPrice : finalPrice // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}


/// @nodoc
mixin _$Order {

 String get id; String get shopId;/// D�norm�, �vite une lecture suppl�mentaire pour l'historique client.
 String get shopName; String get clientId; String get customerPhone; String? get customerName; List<OrderItem> get items;/// Total estim� au moment de la commande.
 double get totalEstimated;/// Total calcul� apr�s scan complet ; null tant que non finalis�.
 double? get totalFinal; String get currency; OrderStatus get status;/// Code 4 chiffres, g�n�r� c�t� client quand le statut passe � ready.
 String? get pickupCode;/// Créneau horaire de retrait choisi par le client (ex : "10h30 – 11h00").
 String? get pickupSlot;@TimestampConverter() DateTime get createdAt;@NullableTimestampConverter() DateTime? get readyAt;@NullableTimestampConverter() DateTime? get completedAt;@NullableTimestampConverter() DateTime? get cancelledAt; List<OrderStatusChange> get statusHistory;
/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderCopyWith<Order> get copyWith => _$OrderCopyWithImpl<Order>(this as Order, _$identity);

  /// Serializes this Order to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Order&&(identical(other.id, id) || other.id == id)&&(identical(other.shopId, shopId) || other.shopId == shopId)&&(identical(other.shopName, shopName) || other.shopName == shopName)&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.customerPhone, customerPhone) || other.customerPhone == customerPhone)&&(identical(other.customerName, customerName) || other.customerName == customerName)&&const DeepCollectionEquality().equals(other.items, items)&&(identical(other.totalEstimated, totalEstimated) || other.totalEstimated == totalEstimated)&&(identical(other.totalFinal, totalFinal) || other.totalFinal == totalFinal)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.status, status) || other.status == status)&&(identical(other.pickupCode, pickupCode) || other.pickupCode == pickupCode)&&(identical(other.pickupSlot, pickupSlot) || other.pickupSlot == pickupSlot)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.readyAt, readyAt) || other.readyAt == readyAt)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.cancelledAt, cancelledAt) || other.cancelledAt == cancelledAt)&&const DeepCollectionEquality().equals(other.statusHistory, statusHistory));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,shopId,shopName,clientId,customerPhone,customerName,const DeepCollectionEquality().hash(items),totalEstimated,totalFinal,currency,status,pickupCode,pickupSlot,createdAt,readyAt,completedAt,cancelledAt,const DeepCollectionEquality().hash(statusHistory));

@override
String toString() {
  return 'Order(id: $id, shopId: $shopId, shopName: $shopName, clientId: $clientId, customerPhone: $customerPhone, customerName: $customerName, items: $items, totalEstimated: $totalEstimated, totalFinal: $totalFinal, currency: $currency, status: $status, pickupCode: $pickupCode, pickupSlot: $pickupSlot, createdAt: $createdAt, readyAt: $readyAt, completedAt: $completedAt, cancelledAt: $cancelledAt, statusHistory: $statusHistory)';
}


}

/// @nodoc
abstract mixin class $OrderCopyWith<$Res>  {
  factory $OrderCopyWith(Order value, $Res Function(Order) _then) = _$OrderCopyWithImpl;
@useResult
$Res call({
 String id, String shopId, String shopName, String clientId, String customerPhone, String? customerName, List<OrderItem> items, double totalEstimated, double? totalFinal, String currency, OrderStatus status, String? pickupCode, String? pickupSlot,@TimestampConverter() DateTime createdAt,@NullableTimestampConverter() DateTime? readyAt,@NullableTimestampConverter() DateTime? completedAt,@NullableTimestampConverter() DateTime? cancelledAt, List<OrderStatusChange> statusHistory
});




}
/// @nodoc
class _$OrderCopyWithImpl<$Res>
    implements $OrderCopyWith<$Res> {
  _$OrderCopyWithImpl(this._self, this._then);

  final Order _self;
  final $Res Function(Order) _then;

/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? shopId = null,Object? shopName = null,Object? clientId = null,Object? customerPhone = null,Object? customerName = freezed,Object? items = null,Object? totalEstimated = null,Object? totalFinal = freezed,Object? currency = null,Object? status = null,Object? pickupCode = freezed,Object? pickupSlot = freezed,Object? createdAt = null,Object? readyAt = freezed,Object? completedAt = freezed,Object? cancelledAt = freezed,Object? statusHistory = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,shopId: null == shopId ? _self.shopId : shopId // ignore: cast_nullable_to_non_nullable
as String,shopName: null == shopName ? _self.shopName : shopName // ignore: cast_nullable_to_non_nullable
as String,clientId: null == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String,customerPhone: null == customerPhone ? _self.customerPhone : customerPhone // ignore: cast_nullable_to_non_nullable
as String,customerName: freezed == customerName ? _self.customerName : customerName // ignore: cast_nullable_to_non_nullable
as String?,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<OrderItem>,totalEstimated: null == totalEstimated ? _self.totalEstimated : totalEstimated // ignore: cast_nullable_to_non_nullable
as double,totalFinal: freezed == totalFinal ? _self.totalFinal : totalFinal // ignore: cast_nullable_to_non_nullable
as double?,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OrderStatus,pickupCode: freezed == pickupCode ? _self.pickupCode : pickupCode // ignore: cast_nullable_to_non_nullable
as String?,pickupSlot: freezed == pickupSlot ? _self.pickupSlot : pickupSlot // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,readyAt: freezed == readyAt ? _self.readyAt : readyAt // ignore: cast_nullable_to_non_nullable
as DateTime?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,cancelledAt: freezed == cancelledAt ? _self.cancelledAt : cancelledAt // ignore: cast_nullable_to_non_nullable
as DateTime?,statusHistory: null == statusHistory ? _self.statusHistory : statusHistory // ignore: cast_nullable_to_non_nullable
as List<OrderStatusChange>,
  ));
}

}


/// Adds pattern-matching-related methods to [Order].
extension OrderPatterns on Order {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Order value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Order() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Order value)  $default,){
final _that = this;
switch (_that) {
case _Order():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Order value)?  $default,){
final _that = this;
switch (_that) {
case _Order() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String shopId,  String shopName,  String clientId,  String customerPhone,  String? customerName,  List<OrderItem> items,  double totalEstimated,  double? totalFinal,  String currency,  OrderStatus status,  String? pickupCode,  String? pickupSlot, @TimestampConverter()  DateTime createdAt, @NullableTimestampConverter()  DateTime? readyAt, @NullableTimestampConverter()  DateTime? completedAt, @NullableTimestampConverter()  DateTime? cancelledAt,  List<OrderStatusChange> statusHistory)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Order() when $default != null:
return $default(_that.id,_that.shopId,_that.shopName,_that.clientId,_that.customerPhone,_that.customerName,_that.items,_that.totalEstimated,_that.totalFinal,_that.currency,_that.status,_that.pickupCode,_that.pickupSlot,_that.createdAt,_that.readyAt,_that.completedAt,_that.cancelledAt,_that.statusHistory);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String shopId,  String shopName,  String clientId,  String customerPhone,  String? customerName,  List<OrderItem> items,  double totalEstimated,  double? totalFinal,  String currency,  OrderStatus status,  String? pickupCode,  String? pickupSlot, @TimestampConverter()  DateTime createdAt, @NullableTimestampConverter()  DateTime? readyAt, @NullableTimestampConverter()  DateTime? completedAt, @NullableTimestampConverter()  DateTime? cancelledAt,  List<OrderStatusChange> statusHistory)  $default,) {final _that = this;
switch (_that) {
case _Order():
return $default(_that.id,_that.shopId,_that.shopName,_that.clientId,_that.customerPhone,_that.customerName,_that.items,_that.totalEstimated,_that.totalFinal,_that.currency,_that.status,_that.pickupCode,_that.pickupSlot,_that.createdAt,_that.readyAt,_that.completedAt,_that.cancelledAt,_that.statusHistory);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String shopId,  String shopName,  String clientId,  String customerPhone,  String? customerName,  List<OrderItem> items,  double totalEstimated,  double? totalFinal,  String currency,  OrderStatus status,  String? pickupCode,  String? pickupSlot, @TimestampConverter()  DateTime createdAt, @NullableTimestampConverter()  DateTime? readyAt, @NullableTimestampConverter()  DateTime? completedAt, @NullableTimestampConverter()  DateTime? cancelledAt,  List<OrderStatusChange> statusHistory)?  $default,) {final _that = this;
switch (_that) {
case _Order() when $default != null:
return $default(_that.id,_that.shopId,_that.shopName,_that.clientId,_that.customerPhone,_that.customerName,_that.items,_that.totalEstimated,_that.totalFinal,_that.currency,_that.status,_that.pickupCode,_that.pickupSlot,_that.createdAt,_that.readyAt,_that.completedAt,_that.cancelledAt,_that.statusHistory);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Order extends Order {
  const _Order({required this.id, required this.shopId, required this.shopName, required this.clientId, required this.customerPhone, this.customerName, required final  List<OrderItem> items, required this.totalEstimated, this.totalFinal, this.currency = 'EUR', this.status = OrderStatus.pending, this.pickupCode, this.pickupSlot, @TimestampConverter() required this.createdAt, @NullableTimestampConverter() this.readyAt, @NullableTimestampConverter() this.completedAt, @NullableTimestampConverter() this.cancelledAt, final  List<OrderStatusChange> statusHistory = const <OrderStatusChange>[]}): _items = items,_statusHistory = statusHistory,super._();
  factory _Order.fromJson(Map<String, dynamic> json) => _$OrderFromJson(json);

@override final  String id;
@override final  String shopId;
/// D�norm�, �vite une lecture suppl�mentaire pour l'historique client.
@override final  String shopName;
@override final  String clientId;
@override final  String customerPhone;
@override final  String? customerName;
 final  List<OrderItem> _items;
@override List<OrderItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

/// Total estim� au moment de la commande.
@override final  double totalEstimated;
/// Total calcul� apr�s scan complet ; null tant que non finalis�.
@override final  double? totalFinal;
@override@JsonKey() final  String currency;
@override@JsonKey() final  OrderStatus status;
/// Code 4 chiffres, g�n�r� c�t� client quand le statut passe � ready.
@override final  String? pickupCode;
/// Créneau horaire de retrait choisi par le client (ex : "10h30 – 11h00").
@override final  String? pickupSlot;
@override@TimestampConverter() final  DateTime createdAt;
@override@NullableTimestampConverter() final  DateTime? readyAt;
@override@NullableTimestampConverter() final  DateTime? completedAt;
@override@NullableTimestampConverter() final  DateTime? cancelledAt;
 final  List<OrderStatusChange> _statusHistory;
@override@JsonKey() List<OrderStatusChange> get statusHistory {
  if (_statusHistory is EqualUnmodifiableListView) return _statusHistory;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_statusHistory);
}


/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderCopyWith<_Order> get copyWith => __$OrderCopyWithImpl<_Order>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Order&&(identical(other.id, id) || other.id == id)&&(identical(other.shopId, shopId) || other.shopId == shopId)&&(identical(other.shopName, shopName) || other.shopName == shopName)&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.customerPhone, customerPhone) || other.customerPhone == customerPhone)&&(identical(other.customerName, customerName) || other.customerName == customerName)&&const DeepCollectionEquality().equals(other._items, _items)&&(identical(other.totalEstimated, totalEstimated) || other.totalEstimated == totalEstimated)&&(identical(other.totalFinal, totalFinal) || other.totalFinal == totalFinal)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.status, status) || other.status == status)&&(identical(other.pickupCode, pickupCode) || other.pickupCode == pickupCode)&&(identical(other.pickupSlot, pickupSlot) || other.pickupSlot == pickupSlot)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.readyAt, readyAt) || other.readyAt == readyAt)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.cancelledAt, cancelledAt) || other.cancelledAt == cancelledAt)&&const DeepCollectionEquality().equals(other._statusHistory, _statusHistory));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,shopId,shopName,clientId,customerPhone,customerName,const DeepCollectionEquality().hash(_items),totalEstimated,totalFinal,currency,status,pickupCode,pickupSlot,createdAt,readyAt,completedAt,cancelledAt,const DeepCollectionEquality().hash(_statusHistory));

@override
String toString() {
  return 'Order(id: $id, shopId: $shopId, shopName: $shopName, clientId: $clientId, customerPhone: $customerPhone, customerName: $customerName, items: $items, totalEstimated: $totalEstimated, totalFinal: $totalFinal, currency: $currency, status: $status, pickupCode: $pickupCode, pickupSlot: $pickupSlot, createdAt: $createdAt, readyAt: $readyAt, completedAt: $completedAt, cancelledAt: $cancelledAt, statusHistory: $statusHistory)';
}


}

/// @nodoc
abstract mixin class _$OrderCopyWith<$Res> implements $OrderCopyWith<$Res> {
  factory _$OrderCopyWith(_Order value, $Res Function(_Order) _then) = __$OrderCopyWithImpl;
@override @useResult
$Res call({
 String id, String shopId, String shopName, String clientId, String customerPhone, String? customerName, List<OrderItem> items, double totalEstimated, double? totalFinal, String currency, OrderStatus status, String? pickupCode, String? pickupSlot,@TimestampConverter() DateTime createdAt,@NullableTimestampConverter() DateTime? readyAt,@NullableTimestampConverter() DateTime? completedAt,@NullableTimestampConverter() DateTime? cancelledAt, List<OrderStatusChange> statusHistory
});




}
/// @nodoc
class __$OrderCopyWithImpl<$Res>
    implements _$OrderCopyWith<$Res> {
  __$OrderCopyWithImpl(this._self, this._then);

  final _Order _self;
  final $Res Function(_Order) _then;

/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? shopId = null,Object? shopName = null,Object? clientId = null,Object? customerPhone = null,Object? customerName = freezed,Object? items = null,Object? totalEstimated = null,Object? totalFinal = freezed,Object? currency = null,Object? status = null,Object? pickupCode = freezed,Object? pickupSlot = freezed,Object? createdAt = null,Object? readyAt = freezed,Object? completedAt = freezed,Object? cancelledAt = freezed,Object? statusHistory = null,}) {
  return _then(_Order(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,shopId: null == shopId ? _self.shopId : shopId // ignore: cast_nullable_to_non_nullable
as String,shopName: null == shopName ? _self.shopName : shopName // ignore: cast_nullable_to_non_nullable
as String,clientId: null == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String,customerPhone: null == customerPhone ? _self.customerPhone : customerPhone // ignore: cast_nullable_to_non_nullable
as String,customerName: freezed == customerName ? _self.customerName : customerName // ignore: cast_nullable_to_non_nullable
as String?,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<OrderItem>,totalEstimated: null == totalEstimated ? _self.totalEstimated : totalEstimated // ignore: cast_nullable_to_non_nullable
as double,totalFinal: freezed == totalFinal ? _self.totalFinal : totalFinal // ignore: cast_nullable_to_non_nullable
as double?,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OrderStatus,pickupCode: freezed == pickupCode ? _self.pickupCode : pickupCode // ignore: cast_nullable_to_non_nullable
as String?,pickupSlot: freezed == pickupSlot ? _self.pickupSlot : pickupSlot // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,readyAt: freezed == readyAt ? _self.readyAt : readyAt // ignore: cast_nullable_to_non_nullable
as DateTime?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,cancelledAt: freezed == cancelledAt ? _self.cancelledAt : cancelledAt // ignore: cast_nullable_to_non_nullable
as DateTime?,statusHistory: null == statusHistory ? _self._statusHistory : statusHistory // ignore: cast_nullable_to_non_nullable
as List<OrderStatusChange>,
  ));
}


}

// dart format on
