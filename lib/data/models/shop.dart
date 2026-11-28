import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'converters.dart';

part 'shop.freezed.dart';
part 'shop.g.dart';

/// Cat�gorie de commerce. Affich�e dans les filtres client.
enum ShopCategory {
  bakery,
  grocery,
  butcher,
  pharmacy,
  florist,
  tobacco,
  other,
}

/// Adresse physique d'un magasin.
/// Le champ [geo] est optionnel — pas de g�olocalisation dans cette version.
@freezed
sealed class ShopAddress with _$ShopAddress {
  const factory ShopAddress({
    required String street,
    required String city,
    required String postalCode,
    @NullableGeoPointConverter() GeoPoint? geo,
  }) = _ShopAddress;

  factory ShopAddress.fromJson(Map<String, dynamic> json) =>
      _$ShopAddressFromJson(json);
}

/// Statistiques d�normalis�es pour �viter des agr�gations co�teuses.
@freezed
sealed class ShopStats with _$ShopStats {
  const factory ShopStats({
    @Default(0) int productCount,
    @Default(0) int pendingOrders,
  }) = _ShopStats;

  factory ShopStats.fromJson(Map<String, dynamic> json) =>
      _$ShopStatsFromJson(json);
}

/// Un magasin. Isol� des autres via [id] (shopId).
@freezed
sealed class Shop with _$Shop {
  const Shop._();

  const factory Shop({
    required String id,
    required String name,
    required ShopCategory category,
    required String ownerId,
    required ShopAddress address,
    String? phone,

    /// Token encod� dans le QR code de la vitrine. Permet au client de
    /// scanner et d'�tre redirig� directement vers le catalogue.
    required String qrToken,

    /// Horaires format�s. Cl�s : mon, tue, wed, thu, fri, sat, sun.
    /// Valeur : "HH:mm-HH:mm" ou "closed".
    @Default(<String, String>{}) Map<String, String> openingHours,
    @Default(true) bool isOpen,

    /// Blocage administratif par le super admin : le magasin devient
    /// invisible/indisponible côté client, quel que soit [isOpen]. Le
    /// commerçant ne peut pas lever ce blocage lui-même.
    @Default(false) bool blockedByAdmin,
    String? logoUrl,
    @Default(ShopStats()) ShopStats stats,
    @TimestampConverter() required DateTime createdAt,
    @NullableTimestampConverter() DateTime? updatedAt,
  }) = _Shop;

  factory Shop.fromJson(Map<String, dynamic> json) => _$ShopFromJson(json);

  /// Helper pour charger un [Shop] depuis un `DocumentSnapshot` Firestore.
  /// Construit le Shop directement (sans passer par fromJson) pour éviter
  /// les casts durs du code généré sur des champs potentiellement null.
  factory Shop.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;

    // Map.from() : Firestore renvoie les maps imbriquées en Map<String, Object>,
    // pas Map<String, dynamic> — la conversion explicite est obligatoire.
    final rawAddress = data['address'] is Map
        ? Map<String, dynamic>.from(data['address'] as Map)
        : <String, dynamic>{};

    final address = ShopAddress(
      street: (rawAddress['street'] as String?) ?? '',
      city: (rawAddress['city'] as String?) ?? '',
      postalCode: (rawAddress['postalCode'] as String?) ?? '',
    );

    // Catégorie : fallback sur 'other' si valeur inconnue ou absente.
    final categoryRaw = data['category'] as String?;
    final category = ShopCategory.values.firstWhere(
      (e) => e.name == categoryRaw,
      orElse: () => ShopCategory.other,
    );

    // createdAt : Firestore Timestamp → DateTime.
    final createdAtRaw = data['createdAt'];
    final createdAt = createdAtRaw is Timestamp
        ? createdAtRaw.toDate()
        : DateTime.now();

    final updatedAtRaw = data['updatedAt'];
    final updatedAt =
        updatedAtRaw is Timestamp ? updatedAtRaw.toDate() : null;

    // Stats (map optionnel).
    final rawStats = data['stats'] is Map
        ? Map<String, dynamic>.from(data['stats'] as Map)
        : <String, dynamic>{};

    return Shop(
      id: doc.id,
      name: (data['name'] as String?) ?? 'Sans nom',
      category: category,
      ownerId: (data['ownerId'] as String?) ?? '',
      address: address,
      phone: data['phone'] as String?,
      qrToken: (data['qrToken'] as String?) ?? '',
      isOpen: data['isOpen'] as bool? ?? true,
      blockedByAdmin: data['blockedByAdmin'] as bool? ?? false,
      logoUrl: data['logoUrl'] as String?,
      stats: ShopStats(
        productCount: (rawStats['productCount'] as num?)?.toInt() ?? 0,
        pendingOrders: (rawStats['pendingOrders'] as num?)?.toInt() ?? 0,
      ),
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  /// Payload s�rialis� pour Firestore (sans le champ [id] qui est le docId).
  Map<String, dynamic> toFirestore() {
    final json = toJson();
    json.remove('id');
    return json;
  }
}
