/// Catégories de produits utilisées côté client et commerçant.
class ProductCategory {
  const ProductCategory({
    required this.key,
    required this.label,
  });

  final String key;
  final String label;

  /// Chemin de l'image représentant la catégorie (déposée par le commerçant
  /// dans assets/images/categories/). Convention : même nom que [key].
  /// Tant que le fichier n'existe pas, les widgets qui l'affichent basculent
  /// automatiquement sur une icône — aucun code à changer après l'ajout.
  String get imageAsset => 'assets/images/categories/$key.jpg';

  /// Vrai pour la boucherie et les fruits & légumes : produits frais sans
  /// code-barres → on saute le scan et on ajoute directement photo + prix.
  bool get noScanRequired => key == 'boucherie' || key == 'fruits_legumes';

  /// Vrai pour les produits vendus au poids (prix au kilo, sélection
  /// par palier de [kWeightStepGrams] grammes côté client).
  bool get soldByWeight => key == 'boucherie' || key == 'fruits_legumes';

  /// Vrai pour les catégories proposant un prix dégressif « dès 2 kg ».
  /// Réservé à la boucherie (pas les fruits & légumes).
  bool get supportsBulkPrice => key == 'boucherie';
}

/// Palier de sélection pour les produits vendus au poids.
const int kWeightStepGrams = 250;

/// Seuil de poids à partir duquel le prix dégressif ([Product.bulkPrice])
/// s'applique automatiquement.
const int kBulkThresholdGrams = 2000;

/// Vrai si la catégorie [categoryKey] se vend au poids.
bool isSoldByWeight(String? categoryKey) =>
    categoryFromKey(categoryKey)?.soldByWeight ?? false;

/// Formate un poids en grammes : 250 → "250 g", 1000 → "1 kg", 1250 → "1,25 kg".
String formatWeight(int grams) {
  if (grams < 1000) return '$grams g';
  var s = (grams / 1000).toStringAsFixed(2);
  if (s.endsWith('00')) {
    s = s.substring(0, s.length - 3);
  } else if (s.endsWith('0')) {
    s = s.substring(0, s.length - 1);
  }
  return '${s.replaceAll('.', ',')} kg';
}

const kProductCategories = [
  ProductCategory(key: 'promotions',      label: 'Promotions'),
  ProductCategory(key: 'epicerie',        label: 'Épicerie'),
  ProductCategory(key: 'fruits_legumes',  label: 'Fruits et légumes'),
  ProductCategory(key: 'frais',           label: 'Frais'),
  ProductCategory(key: 'boissons',        label: 'Boissons'),
  ProductCategory(key: 'surgeles',        label: 'Surgelés'),
  ProductCategory(key: 'confiserie',      label: 'Confiserie'),
  ProductCategory(key: 'boucherie',       label: 'Boucherie'),
  ProductCategory(key: 'hygiene_beaute',  label: 'Hygiène et beauté'),
  ProductCategory(key: 'menager',         label: 'Produits ménagers'),
];

/// Retourne une [ProductCategory] depuis sa clé, ou null si inconnue.
ProductCategory? categoryFromKey(String? key) {
  if (key == null) return null;
  for (final c in kProductCategories) {
    if (c.key == key) return c;
  }
  return null;
}
