import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/product_categories.dart';
import '../../../data/models/models.dart';
import '../../../features/mode_switch/mode_controller.dart';

const _kCartKey = 'cart_lines';

/// Ligne du panier en mémoire.
///
/// Pour les produits vendus au poids (boucherie, fruits & légumes),
/// [qty] représente le nombre de paliers de [kWeightStepGrams] grammes
/// et [Product.price] est le prix au kilo.
class CartLine {
  const CartLine({required this.product, required this.qty});
  final Product product;
  final int qty;

  CartLine copyWith({int? qty}) =>
      CartLine(product: product, qty: qty ?? this.qty);

  /// Vrai si le produit se vend au poids (palier de 250 g, prix au kilo).
  bool get byWeight => isSoldByWeight(product.category);

  /// Poids total de la ligne en grammes (produits au poids uniquement).
  int get grams => qty * kWeightStepGrams;

  /// Quantité affichable : "750 g" pour le poids, "3" pour l'unité.
  String get qtyLabel => byWeight ? formatWeight(grams) : '$qty';

  /// Vrai si le prix dégressif est atteint (≥ 2 kg et bulkPrice défini).
  /// La promo ponctuelle ([Product.salePrice]) désactive entièrement le
  /// dégressif : le prix promo s'applique alors à tous les paliers.
  bool get bulkApplied =>
      byWeight &&
      product.salePrice == null &&
      product.bulkPrice != null &&
      grams >= kBulkThresholdGrams;

  /// Prix au kilo de base : promo ponctuelle ([Product.salePrice]) si définie,
  /// sinon prix normal au kilo.
  double get basePricePerKg => product.salePrice ?? product.price;

  /// Prix au kilo effectif : prix dégressif dès 2 kg (hors promo),
  /// sinon prix de base (promo incluse, appliquée à tous les paliers).
  double get activePricePerKg =>
      bulkApplied ? product.bulkPrice! : basePricePerKg;

  /// Prix unitaire effectif (promo ponctuelle si définie, sinon prix normal).
  double get activeUnitPrice => product.salePrice ?? product.price;

  double get subtotal =>
      byWeight ? activePricePerKg * grams / 1000 : activeUnitPrice * qty;

  Map<String, dynamic> toJson() => {
        'product': _productToJson(product),
        'qty': qty,
      };

  factory CartLine.fromJson(Map<String, dynamic> json) => CartLine(
        product: _productFromJson(json['product'] as Map<String, dynamic>),
        qty: json['qty'] as int,
      );

  /// Sérialisation plate du Product : DateTime → ISO string (jsonEncode-safe).
  static Map<String, dynamic> _productToJson(Product p) => {
        'id': p.id,
        'shopId': p.shopId,
        'name': p.name,
        'description': p.description,
        'price': p.price,
        'bulkPrice': p.bulkPrice,
        'salePrice': p.salePrice,
        'currency': p.currency,
        'ean': p.ean,
        'imageUrl': p.imageUrl,
        'category': p.category,
        'isAvailable': p.isAvailable,
        'stockHint': p.stockHint.name,
        'createdAt': p.createdAt.toIso8601String(),
        'updatedAt': p.updatedAt?.toIso8601String(),
      };

  static Product _productFromJson(Map<String, dynamic> j) => Product(
        id: j['id'] as String,
        shopId: j['shopId'] as String,
        name: j['name'] as String,
        description: j['description'] as String?,
        price: (j['price'] as num).toDouble(),
        bulkPrice: (j['bulkPrice'] as num?)?.toDouble(),
        salePrice: (j['salePrice'] as num?)?.toDouble(),
        currency: j['currency'] as String? ?? 'EUR',
        ean: j['ean'] as String?,
        imageUrl: j['imageUrl'] as String?,
        category: j['category'] as String?,
        isAvailable: j['isAvailable'] as bool? ?? true,
        stockHint: StockHint.values.firstWhere(
          (e) => e.name == (j['stockHint'] as String?),
          orElse: () => StockHint.ok,
        ),
        createdAt: DateTime.parse(j['createdAt'] as String),
        updatedAt: j['updatedAt'] != null
            ? DateTime.parse(j['updatedAt'] as String)
            : null,
      );
}

/// État du panier persisté dans SharedPreferences.
class CartNotifier extends StateNotifier<List<CartLine>> {
  CartNotifier(this._prefs) : super([]) {
    _load();
  }

  final SharedPreferences _prefs;

  // ── Persistance ───────────────────────────────────────────────────────────

  void _load() {
    final raw = _prefs.getString(_kCartKey);
    if (raw == null) return;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      state = list
          .map((e) => CartLine.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      _prefs.remove(_kCartKey);
    }
  }

  Future<void> _save() async {
    final encoded = jsonEncode(state.map((l) => l.toJson()).toList());
    await _prefs.setString(_kCartKey, encoded);
  }

  // ── Mutations ─────────────────────────────────────────────────────────────

  void add(Product product) {
    final idx = state.indexWhere((l) => l.product.id == product.id);
    if (idx >= 0) {
      final updated = [...state];
      updated[idx] = updated[idx].copyWith(qty: updated[idx].qty + 1);
      state = updated;
    } else {
      state = [...state, CartLine(product: product, qty: 1)];
    }
    _save();
  }

  void remove(String productId) {
    final idx = state.indexWhere((l) => l.product.id == productId);
    if (idx < 0) return;
    final current = state[idx];
    if (current.qty <= 1) {
      state = [...state]..removeAt(idx);
    } else {
      final updated = [...state];
      updated[idx] = current.copyWith(qty: current.qty - 1);
      state = updated;
    }
    _save();
  }

  void clear() {
    state = [];
    _pickupSlot = null;
    _slotShopId = null;
    _prefs.remove(_kCartKey);
  }

  /// Vrai si le panier contient des articles d'un autre magasin que [shopId]
  /// (une commande ne concerne qu'un seul magasin).
  bool hasOtherShopItems(String shopId) =>
      state.any((l) => l.product.shopId != shopId);

  /// Aligne les articles de [shopId] sur le catalogue en ligne : prix, promo,
  /// nom et photo actuels ; retire les produits supprimés ou indisponibles.
  /// Retourne vrai si un prix a changé ou si un article a été retiré.
  bool syncWithCatalog(String shopId, List<Product> live) {
    final byId = {for (final p in live) p.id: p};
    var priceChanged = false;
    var modified = false;
    final next = <CartLine>[];
    for (final l in state) {
      if (l.product.shopId != shopId) {
        next.add(l);
        continue;
      }
      final p = byId[l.product.id];
      if (p == null) {
        priceChanged = true;
        modified = true;
        continue;
      }
      final old = l.product;
      final samePrice = p.price == old.price &&
          p.salePrice == old.salePrice &&
          p.bulkPrice == old.bulkPrice;
      final sameInfo = p.name == old.name &&
          p.category == old.category &&
          p.imageUrl == old.imageUrl;
      if (!samePrice) priceChanged = true;
      if (samePrice && sameInfo) {
        next.add(l);
      } else {
        modified = true;
        next.add(CartLine(product: p, qty: l.qty));
      }
    }
    if (modified) {
      state = next;
      _save();
    }
    return priceChanged;
  }

  // ── Créneau horaire (propre à un magasin) ─────────────────────────────────

  String? _pickupSlot;
  String? _slotShopId;

  /// Créneau choisi pour [shopId] — null s'il avait été choisi dans un autre
  /// magasin.
  String? pickupSlotFor(String shopId) =>
      _slotShopId == shopId ? _pickupSlot : null;

  void setPickupSlot(String shopId, String? slot) {
    _pickupSlot = slot;
    _slotShopId = slot == null ? null : shopId;
    state = [...state]; // force rebuild des widgets qui regardent cartProvider
  }

  // ── Calculs ───────────────────────────────────────────────────────────────

  double get total => state.fold(0.0, (sum, l) => sum + l.subtotal);

  /// Nombre d'articles affiché sur le badge panier : une ligne au poids
  /// compte pour 1 article quel que soit le nombre de paliers.
  int get totalItems =>
      state.fold(0, (sum, l) => sum + (l.byWeight ? 1 : l.qty));

  int qtyOf(String productId) =>
      state.where((l) => l.product.id == productId).firstOrNull?.qty ?? 0;
}

final cartProvider =
    StateNotifierProvider<CartNotifier, List<CartLine>>((ref) {
  return CartNotifier(ref.watch(sharedPreferencesProvider));
});
