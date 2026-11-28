import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;
import 'package:uuid/uuid.dart';

import '../../core/constants/firestore_paths.dart';
import '../models/models.dart';

/// Accès aux produits dans Firestore + upload photos dans Storage.
class ProductRepository {
  ProductRepository(this._firestore, this._storage);
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection(FirestorePaths.products);

  // ── Lecture ──────────────────────────────────────────────────────────────

  /// Stream des produits disponibles d'un magasin, triés par nom.
  Stream<List<Product>> watchShopProducts(String shopId) {
    return _collection
        .where('shopId', isEqualTo: shopId)
        .snapshots()
        .map((snap) {
      final products = <Product>[];
      for (final doc in snap.docs) {
        try {
          final p = Product.fromFirestore(doc);
          if (p.isAvailable) products.add(p);
        } catch (e) {
          debugPrint('⚠️ Erreur parsing product ${doc.id}: $e');
        }
      }
      products.sort((a, b) => a.name.compareTo(b.name));
      return products;
    });
  }

  /// Stream de TOUS les produits d'un magasin (y compris indisponibles) —
  /// utilisé par le commerçant pour gérer son catalogue.
  Stream<List<Product>> watchAllShopProducts(String shopId) {
    return _collection
        .where('shopId', isEqualTo: shopId)
        .snapshots()
        .map((snap) {
      final products = <Product>[];
      for (final doc in snap.docs) {
        try {
          products.add(Product.fromFirestore(doc));
        } catch (e) {
          debugPrint('⚠️ Erreur parsing product ${doc.id}: $e');
        }
      }
      products.sort((a, b) => a.name.compareTo(b.name));
      return products;
    });
  }

  // ── Écriture ─────────────────────────────────────────────────────────────

  /// Crée un nouveau produit. Upload la photo si [imageBytes] est fourni.
  /// Retourne le produit créé avec son ID et l'URL de l'image.
  Future<Product> createProduct({
    required String shopId,
    required String name,
    required double price,
    double? bulkPrice,
    double? salePrice,
    String? description,
    String? category,
    String? ean,
    Uint8List? imageBytes,
    String? offImageUrl, // image Open Food Facts si pas de photo prise
  }) async {
    final id = const Uuid().v4();
    String? imageUrl;

    if (imageBytes != null) {
      imageUrl = await _uploadProductImage(shopId, id, imageBytes);
    } else if (offImageUrl != null) {
      imageUrl = offImageUrl; // utilise l'image OFF directement
    }

    final now = DateTime.now();
    final product = Product(
      id: id,
      shopId: shopId,
      name: name,
      price: price,
      bulkPrice: bulkPrice,
      salePrice: salePrice,
      description: description,
      category: category,
      ean: ean,
      imageUrl: imageUrl,
      isAvailable: true,
      createdAt: now,
    );

    await _collection.doc(id).set(product.toFirestore());
    return product;
  }

  /// Met à jour les informations d'un produit existant.
  Future<void> updateProduct({
    required Product product,
    required String name,
    required double price,
    double? bulkPrice,
    double? salePrice,
    String? description,
    String? category,
    Uint8List? imageBytes,
    String? existingImageUrl,
  }) async {
    String? imageUrl = existingImageUrl;

    if (imageBytes != null) {
      imageUrl = await _uploadProductImage(product.shopId, product.id, imageBytes);
    }

    await _collection.doc(product.id).update({
      'name': name,
      'price': price,
      'bulkPrice': bulkPrice,
      'salePrice': salePrice,
      'description': description,
      'category': category,
      'imageUrl': imageUrl,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Active ou retire la promotion sur un produit (sans toucher aux autres champs).
  Future<void> setSalePrice(String productId, double? salePrice) async {
    await _collection.doc(productId).update({
      'salePrice': salePrice,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Enregistre le code-barres d'un produit (association depuis le scan).
  Future<void> setEan(String productId, String ean) async {
    await _collection.doc(productId).update({
      'ean': ean,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Met à jour la disponibilité d'un produit (toggle ON/OFF).
  Future<void> setAvailability(String productId, bool isAvailable) async {
    await _collection.doc(productId).update({
      'isAvailable': isAvailable,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Supprime un produit et sa photo dans Storage.
  Future<void> deleteProduct(Product product) async {
    await _collection.doc(product.id).delete();
    if (product.imageUrl != null) {
      try {
        await _storage.refFromURL(product.imageUrl!).delete();
      } catch (_) {
        // Ignore si la photo n'existe plus
      }
    }
  }

  // ── Privé ─────────────────────────────────────────────────────────────────

  /// Compresse et upload une photo produit vers Firebase Storage.
  /// Retourne l'URL de téléchargement publique.
  Future<String> _uploadProductImage(
    String shopId,
    String productId,
    Uint8List imageBytes,
  ) async {
    // Compression Dart-pure : redimensionne à 800px max et encode en JPEG q=72.
    // Fait hors du thread principal pour ne pas freezer l'UI.
    final compressed = await compute(_compressImage, imageBytes);

    final ref = _storage.ref('products/$shopId/$productId.jpg');
    await ref.putData(
      compressed,
      SettableMetadata(contentType: 'image/jpeg'),
    );

    return await ref.getDownloadURL();
  }

  /// Fonction top-level pour compute() : décode, redimensionne, ré-encode en JPEG.
  static Uint8List _compressImage(Uint8List bytes) {
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return bytes;

    // Redimensionne si > 800px sur le côté le plus long, garde le ratio
    final resized = (decoded.width > 800 || decoded.height > 800)
        ? img.copyResize(
            decoded,
            width: decoded.width >= decoded.height ? 800 : null,
            height: decoded.height > decoded.width ? 800 : null,
          )
        : decoded;

    return Uint8List.fromList(img.encodeJpg(resized, quality: 72));
  }
}

// ---------------------------------------------------------------------------
// Providers Riverpod
// ---------------------------------------------------------------------------

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepository(
    FirebaseFirestore.instance,
    FirebaseStorage.instance,
  );
});

/// Stream des produits disponibles d'un magasin — consommé par ShopCatalogScreen.
final shopProductsProvider =
    StreamProvider.family<List<Product>, String>((ref, shopId) {
  return ref.watch(productRepositoryProvider).watchShopProducts(shopId);
});

/// Stream de tous les produits d'un magasin — consommé par le commerçant.
final allShopProductsProvider =
    StreamProvider.family<List<Product>, String>((ref, shopId) {
  return ref.watch(productRepositoryProvider).watchAllShopProducts(shopId);
});
