// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'product.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Product {

 String get id; String get shopId; String get name; String? get description;/// Prix TTC en EUR (double). Exemple : 1.20 pour 1,20 �.
/// Pour les produits vendus au poids : prix au kilo.
 double get price;/// Prix au kilo promotionnel, appliqué automatiquement dès que la
/// sélection atteint 2 kg (produits vendus au poids uniquement).
 double? get bulkPrice;/// Prix promotionnel ponctuel (tous produits). Quand défini, remplace
/// [price] dans le panier et déclenche l'affichage dans la section Promotions.
 double? get salePrice; String get currency;/// Code-barres EAN-13 (nullable si produit sans code).
 String? get ean; String? get imageUrl;/// Cat�gorie libre (bread, drinks, fruits...). Sert au tri/filtrage.
 String? get category;/// Toggle rapide pour cacher un produit sans le supprimer.
 bool get isAvailable; StockHint get stockHint;@TimestampConverter() DateTime get createdAt;@NullableTimestampConverter() DateTime? get updatedAt;
/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductCopyWith<Product> get copyWith => _$ProductCopyWithImpl<Product>(this as Product, _$identity);

  /// Serializes this Product to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Product&&(identical(other.id, id) || other.id == id)&&(identical(other.shopId, shopId) || other.shopId == shopId)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.price, price) || other.price == price)&&(identical(other.bulkPrice, bulkPrice) || other.bulkPrice == bulkPrice)&&(identical(other.salePrice, salePrice) || other.salePrice == salePrice)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.ean, ean) || other.ean == ean)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.category, category) || other.category == category)&&(identical(other.isAvailable, isAvailable) || other.isAvailable == isAvailable)&&(identical(other.stockHint, stockHint) || other.stockHint == stockHint)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,shopId,name,description,price,bulkPrice,salePrice,currency,ean,imageUrl,category,isAvailable,stockHint,createdAt,updatedAt);

@override
String toString() {
  return 'Product(id: $id, shopId: $shopId, name: $name, description: $description, price: $price, bulkPrice: $bulkPrice, salePrice: $salePrice, currency: $currency, ean: $ean, imageUrl: $imageUrl, category: $category, isAvailable: $isAvailable, stockHint: $stockHint, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class $ProductCopyWith<$Res>  {
  factory $ProductCopyWith(Product value, $Res Function(Product) _then) = _$ProductCopyWithImpl;
@useResult
$Res call({
 String id, String shopId, String name, String? description, double price, double? bulkPrice, double? salePrice, String currency, String? ean, String? imageUrl, String? category, bool isAvailable, StockHint stockHint,@TimestampConverter() DateTime createdAt,@NullableTimestampConverter() DateTime? updatedAt
});




}
/// @nodoc
class _$ProductCopyWithImpl<$Res>
    implements $ProductCopyWith<$Res> {
  _$ProductCopyWithImpl(this._self, this._then);

  final Product _self;
  final $Res Function(Product) _then;

/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? shopId = null,Object? name = null,Object? description = freezed,Object? price = null,Object? bulkPrice = freezed,Object? salePrice = freezed,Object? currency = null,Object? ean = freezed,Object? imageUrl = freezed,Object? category = freezed,Object? isAvailable = null,Object? stockHint = null,Object? createdAt = null,Object? updatedAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,shopId: null == shopId ? _self.shopId : shopId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as double,bulkPrice: freezed == bulkPrice ? _self.bulkPrice : bulkPrice // ignore: cast_nullable_to_non_nullable
as double?,salePrice: freezed == salePrice ? _self.salePrice : salePrice // ignore: cast_nullable_to_non_nullable
as double?,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,ean: freezed == ean ? _self.ean : ean // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,isAvailable: null == isAvailable ? _self.isAvailable : isAvailable // ignore: cast_nullable_to_non_nullable
as bool,stockHint: null == stockHint ? _self.stockHint : stockHint // ignore: cast_nullable_to_non_nullable
as StockHint,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [Product].
extension ProductPatterns on Product {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Product value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Product() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Product value)  $default,){
final _that = this;
switch (_that) {
case _Product():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Product value)?  $default,){
final _that = this;
switch (_that) {
case _Product() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String shopId,  String name,  String? description,  double price,  double? bulkPrice,  double? salePrice,  String currency,  String? ean,  String? imageUrl,  String? category,  bool isAvailable,  StockHint stockHint, @TimestampConverter()  DateTime createdAt, @NullableTimestampConverter()  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Product() when $default != null:
return $default(_that.id,_that.shopId,_that.name,_that.description,_that.price,_that.bulkPrice,_that.salePrice,_that.currency,_that.ean,_that.imageUrl,_that.category,_that.isAvailable,_that.stockHint,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String shopId,  String name,  String? description,  double price,  double? bulkPrice,  double? salePrice,  String currency,  String? ean,  String? imageUrl,  String? category,  bool isAvailable,  StockHint stockHint, @TimestampConverter()  DateTime createdAt, @NullableTimestampConverter()  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _Product():
return $default(_that.id,_that.shopId,_that.name,_that.description,_that.price,_that.bulkPrice,_that.salePrice,_that.currency,_that.ean,_that.imageUrl,_that.category,_that.isAvailable,_that.stockHint,_that.createdAt,_that.updatedAt);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String shopId,  String name,  String? description,  double price,  double? bulkPrice,  double? salePrice,  String currency,  String? ean,  String? imageUrl,  String? category,  bool isAvailable,  StockHint stockHint, @TimestampConverter()  DateTime createdAt, @NullableTimestampConverter()  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _Product() when $default != null:
return $default(_that.id,_that.shopId,_that.name,_that.description,_that.price,_that.bulkPrice,_that.salePrice,_that.currency,_that.ean,_that.imageUrl,_that.category,_that.isAvailable,_that.stockHint,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Product extends Product {
  const _Product({required this.id, required this.shopId, required this.name, this.description, required this.price, this.bulkPrice, this.salePrice, this.currency = 'EUR', this.ean, this.imageUrl, this.category, this.isAvailable = true, this.stockHint = StockHint.ok, @TimestampConverter() required this.createdAt, @NullableTimestampConverter() this.updatedAt}): super._();
  factory _Product.fromJson(Map<String, dynamic> json) => _$ProductFromJson(json);

@override final  String id;
@override final  String shopId;
@override final  String name;
@override final  String? description;
/// Prix TTC en EUR (double). Exemple : 1.20 pour 1,20 �.
/// Pour les produits vendus au poids : prix au kilo.
@override final  double price;
/// Prix au kilo promotionnel, appliqué automatiquement dès que la
/// sélection atteint 2 kg (produits vendus au poids uniquement).
@override final  double? bulkPrice;
/// Prix promotionnel ponctuel (tous produits). Quand défini, remplace
/// [price] dans le panier et déclenche l'affichage dans la section Promotions.
@override final  double? salePrice;
@override@JsonKey() final  String currency;
/// Code-barres EAN-13 (nullable si produit sans code).
@override final  String? ean;
@override final  String? imageUrl;
/// Cat�gorie libre (bread, drinks, fruits...). Sert au tri/filtrage.
@override final  String? category;
/// Toggle rapide pour cacher un produit sans le supprimer.
@override@JsonKey() final  bool isAvailable;
@override@JsonKey() final  StockHint stockHint;
@override@TimestampConverter() final  DateTime createdAt;
@override@NullableTimestampConverter() final  DateTime? updatedAt;

/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductCopyWith<_Product> get copyWith => __$ProductCopyWithImpl<_Product>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProductToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Product&&(identical(other.id, id) || other.id == id)&&(identical(other.shopId, shopId) || other.shopId == shopId)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.price, price) || other.price == price)&&(identical(other.bulkPrice, bulkPrice) || other.bulkPrice == bulkPrice)&&(identical(other.salePrice, salePrice) || other.salePrice == salePrice)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.ean, ean) || other.ean == ean)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.category, category) || other.category == category)&&(identical(other.isAvailable, isAvailable) || other.isAvailable == isAvailable)&&(identical(other.stockHint, stockHint) || other.stockHint == stockHint)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,shopId,name,description,price,bulkPrice,salePrice,currency,ean,imageUrl,category,isAvailable,stockHint,createdAt,updatedAt);

@override
String toString() {
  return 'Product(id: $id, shopId: $shopId, name: $name, description: $description, price: $price, bulkPrice: $bulkPrice, salePrice: $salePrice, currency: $currency, ean: $ean, imageUrl: $imageUrl, category: $category, isAvailable: $isAvailable, stockHint: $stockHint, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$ProductCopyWith<$Res> implements $ProductCopyWith<$Res> {
  factory _$ProductCopyWith(_Product value, $Res Function(_Product) _then) = __$ProductCopyWithImpl;
@override @useResult
$Res call({
 String id, String shopId, String name, String? description, double price, double? bulkPrice, double? salePrice, String currency, String? ean, String? imageUrl, String? category, bool isAvailable, StockHint stockHint,@TimestampConverter() DateTime createdAt,@NullableTimestampConverter() DateTime? updatedAt
});




}
/// @nodoc
class __$ProductCopyWithImpl<$Res>
    implements _$ProductCopyWith<$Res> {
  __$ProductCopyWithImpl(this._self, this._then);

  final _Product _self;
  final $Res Function(_Product) _then;

/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? shopId = null,Object? name = null,Object? description = freezed,Object? price = null,Object? bulkPrice = freezed,Object? salePrice = freezed,Object? currency = null,Object? ean = freezed,Object? imageUrl = freezed,Object? category = freezed,Object? isAvailable = null,Object? stockHint = null,Object? createdAt = null,Object? updatedAt = freezed,}) {
  return _then(_Product(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,shopId: null == shopId ? _self.shopId : shopId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as double,bulkPrice: freezed == bulkPrice ? _self.bulkPrice : bulkPrice // ignore: cast_nullable_to_non_nullable
as double?,salePrice: freezed == salePrice ? _self.salePrice : salePrice // ignore: cast_nullable_to_non_nullable
as double?,currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,ean: freezed == ean ? _self.ean : ean // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,isAvailable: null == isAvailable ? _self.isAvailable : isAvailable // ignore: cast_nullable_to_non_nullable
as bool,stockHint: null == stockHint ? _self.stockHint : stockHint // ignore: cast_nullable_to_non_nullable
as StockHint,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
