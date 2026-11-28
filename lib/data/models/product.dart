import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'converters.dart';

part 'product.freezed.dart';
part 'product.g.dart';

/// Indication de stock tr�s simple (pas de stock r�el cot� serveur).
/// Permet au commer�ant de signaler un produit "bient�t en rupture".
enum StockHint { ok, low, out }

/// Un produit en vente dans un magasin.
///
/// Collection Firestore plate : `products/{productId}` avec champ [shopId]
/// indexable. Pagination `limit(20) + startAfterDocument` c�t� client.
@freezed
sealed class Product with _$Product {
  const Product._();

  const factory Product({
    required String id,
    required String shopId,
    required String name,
    String? description,

    /// Prix TTC en EUR (double). Exemple : 1.20 pour 1,20 �.
    /// Pour les produits vendus au poids : prix au kilo.
    required double price,

    /// Prix au kilo promotionnel, appliqué automatiquement dès que la
    /// sélection atteint 2 kg (produits vendus au poids uniquement).
    double? bulkPrice,

    /// Prix promotionnel ponctuel (tous produits). Quand défini, remplace
    /// [price] dans le panier et déclenche l'affichage dans la section Promotions.
    double? salePrice,
    @Default('EUR') String currency,

    /// Code-barres EAN-13 (nullable si produit sans code).
    String? ean,
    String? imageUrl,

    /// Cat�gorie libre (bread, drinks, fruits...). Sert au tri/filtrage.
    String? category,

    /// Toggle rapide pour cacher un produit sans le supprimer.
    @Default(true) bool isAvailable,
    @Default(StockHint.ok) StockHint stockHint,
    @TimestampConverter() required DateTime createdAt,
    @NullableTimestampConverter() DateTime? updatedAt,
  }) = _Product;

  factory Product.fromJson(Map<String, dynamic> json) =>
      _$ProductFromJson(json);

  factory Product.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return Product.fromJson({...data, 'id': doc.id});
  }

  Map<String, dynamic> toFirestore() {
    final json = toJson();
    json.remove('id');
    return json;
  }
}
