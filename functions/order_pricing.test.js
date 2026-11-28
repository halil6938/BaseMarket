// node --test   (depuis functions/)
const test = require('node:test');
const assert = require('node:assert');
const { priceOrder, formatWeight } = require('./order_pricing');

const products = new Map([
  ['pain', { shopId: 'A', name: 'Pain', price: 1.2, category: 'epicerie' }],
  ['soda', { shopId: 'A', name: 'Soda', price: 2, salePrice: 1.5, category: 'boissons' }],
  ['boeuf', { shopId: 'A', name: 'Boeuf', price: 20, bulkPrice: 16, category: 'boucherie' }],
  ['autre', { shopId: 'B', name: 'X', price: 5, category: 'epicerie' }],
  ['off', { shopId: 'A', name: 'Off', price: 5, isAvailable: false }],
]);

test('les prix envoyés par le client sont ignorés', () => {
  const r = priceOrder({ shopId: 'A', items: [
    { productId: 'pain', price: 0.01, qty: 3 },
    { productId: 'soda', price: 0, qty: 2 },
  ] }, products);
  assert.deepStrictEqual(r.items.map((i) => [i.name, i.price, i.qty]),
    [['Pain', 1.2, 3], ['Soda (promo)', 1.5, 2]]);
  assert.strictEqual(r.total, 6.6);
});

test('produit au poids : prix au kilo + dégressif dès 2 kg', () => {
  const small = priceOrder({ shopId: 'A', items: [{ productId: 'boeuf', price: 0, qty: 1, grams: 750 }] }, products);
  assert.strictEqual(small.items[0].price, 15);
  assert.strictEqual(small.items[0].name, 'Boeuf (750 g)');
  const big = priceOrder({ shopId: 'A', items: [{ productId: 'boeuf', price: 0, qty: 1, grams: 2500 }] }, products);
  assert.strictEqual(big.items[0].price, 40);
  assert.strictEqual(big.items[0].name, 'Boeuf (2,5 kg)');
});

test('ancienne app sans grams : poids déduit du prix', () => {
  const r = priceOrder({ shopId: 'A', items: [{ productId: 'boeuf', price: 10, qty: 1 }] }, products);
  assert.strictEqual(r.items[0].grams, 500);
  assert.strictEqual(r.total, 10);
});

test('refus : autre magasin, indisponible, inconnu, quantités invalides', () => {
  const bad = (items) => priceOrder({ shopId: 'A', items }, products).error;
  assert.ok(bad([{ productId: 'autre', qty: 1 }]));
  assert.ok(bad([{ productId: 'off', qty: 1 }]));
  assert.ok(bad([{ productId: 'nope', qty: 1 }]));
  assert.ok(bad([{ productId: 'pain', qty: 0 }]));
  assert.ok(bad([{ productId: 'pain', qty: 1.5 }]));
  assert.ok(bad([{ productId: 'pain', qty: 1000 }]));
  assert.ok(bad([{ productId: 'boeuf', qty: 1, grams: 300 }]));
  assert.ok(bad([]));
});

test('formatWeight identique à l\'app', () => {
  assert.deepStrictEqual([250, 1000, 1250, 1500].map(formatWeight),
    ['250 g', '1 kg', '1,25 kg', '1,5 kg']);
});
