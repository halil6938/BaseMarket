// Recalcul serveur des lignes d'une commande à partir des produits.
// Miroir de CartLine (lib/features/client/cart/cart_provider.dart) : garder
// les deux en phase si les règles de prix changent.

const WEIGHT_STEP_GRAMS = 250; // kWeightStepGrams
const BULK_THRESHOLD_GRAMS = 2000; // kBulkThresholdGrams
const BY_WEIGHT_CATEGORIES = ['boucherie', 'fruits_legumes'];
const MAX_QTY = 99;
const MAX_GRAMS = 20000;

const round2 = (x) => Math.round(x * 100) / 100;

/** "750 g", "1 kg", "1,25 kg" — comme formatWeight() côté app. */
function formatWeight(grams) {
  if (grams < 1000) return `${grams} g`;
  const s = String(Number((grams / 1000).toFixed(2)));
  return `${s.replace('.', ',')} kg`;
}

/**
 * Renvoie { items, total } recalculés, ou { error } si la commande doit être
 * refusée. `products` : Map productId -> données du document products/{id}.
 */
function priceOrder(order, products) {
  const out = [];
  for (const item of order.items || []) {
    const p = products.get(item && item.productId);
    if (!p) return { error: `produit inconnu (${item && item.productId})` };
    if (p.shopId !== order.shopId) return { error: `produit ${item.productId} d'un autre magasin` };
    if (p.isAvailable === false) return { error: `produit ${item.productId} indisponible` };
    if (typeof p.price !== 'number') return { error: `produit ${item.productId} sans prix` };

    const base = typeof p.salePrice === 'number' ? p.salePrice : p.price;
    const promo = typeof p.salePrice === 'number';

    if (BY_WEIGHT_CATEGORIES.includes(p.category)) {
      // Ancienne version de l'app sans `grams` : poids déduit du prix envoyé,
      // arrondi au palier. Le client ne choisit que le poids, jamais le prix au kilo.
      let grams = Number.isInteger(item.grams)
        ? item.grams
        : Math.round(((Number(item.price) || 0) / base) * 1000 / WEIGHT_STEP_GRAMS) * WEIGHT_STEP_GRAMS;
      if (grams <= 0 || grams > MAX_GRAMS || grams % WEIGHT_STEP_GRAMS !== 0) {
        return { error: `poids invalide pour ${item.productId}` };
      }
      const bulk = !promo && typeof p.bulkPrice === 'number' && grams >= BULK_THRESHOLD_GRAMS;
      const perKg = bulk ? p.bulkPrice : base;
      out.push({
        productId: item.productId,
        name: `${p.name} (${formatWeight(grams)})`,
        price: round2(perKg * grams / 1000),
        qty: 1,
        grams,
        scanned: false,
      });
    } else {
      if (!Number.isInteger(item.qty) || item.qty <= 0 || item.qty > MAX_QTY) {
        return { error: `quantité invalide pour ${item.productId}` };
      }
      out.push({
        productId: item.productId,
        name: promo ? `${p.name} (promo)` : p.name,
        price: base,
        qty: item.qty,
        scanned: false,
      });
    }
  }
  if (out.length === 0) return { error: 'commande vide' };
  const total = round2(out.reduce((s, i) => s + i.price * i.qty, 0));
  return { items: out, total };
}

module.exports = { priceOrder, formatWeight };
