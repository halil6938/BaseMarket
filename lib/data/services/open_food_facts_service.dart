import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/constants/app_info.dart';

/// Informations récupérées depuis Open Food Facts pour un code-barres EAN.
class FoodFactsResult {
  const FoodFactsResult({
    required this.name,
    this.quantity,
    this.imageUrl,
    this.category,
  });

  final String name;
  final String? quantity;   // ex : "250 g", "1 L"
  final String? imageUrl;
  final String? category;
}

/// Interroge les bases ouvertes « Open *Facts » (gratuites, sans clé), en
/// cascade jusqu'à trouver le produit :
///   1. Open Food Facts     → alimentaire
///   2. Open Beauty Facts   → hygiène, cosmétiques
///   3. Open Products Facts → droguerie et tout le reste
///
/// Les trois partagent la même API et le même format de réponse.
/// Retourne [null] si le code-barres est inconnu partout, ou en cas d'échec.
class OpenFoodFactsService {
  static const _bases = [
    'https://world.openfoodfacts.org/api/v0/product',
    'https://world.openbeautyfacts.org/api/v0/product',
    'https://world.openproductsfacts.org/api/v0/product',
  ];
  static const _userAgent = 'ClickCollect/1.0 (${AppInfo.contactEmail})';

  Future<FoodFactsResult?> lookup(String barcode) async {
    for (final base in _bases) {
      final result = await _lookupIn(base, barcode);
      if (result != null) return result;
    }
    return null;
  }

  /// Interroge une base précise. Un produit non trouvé renvoie une réponse
  /// immédiate (status 0) : la cascade reste donc rapide.
  Future<FoodFactsResult?> _lookupIn(String baseUrl, String barcode) async {
    try {
      final uri = Uri.parse('$baseUrl/$barcode.json');
      final response = await http.get(
        uri,
        headers: {'User-Agent': _userAgent},
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode != 200) return null;

      final json = jsonDecode(response.body) as Map<String, dynamic>;
      if (json['status'] != 1) return null; // produit non trouvé

      final product = json['product'] as Map<String, dynamic>;

      // Préférence : nom FR > nom générique
      final rawName = (product['product_name_fr'] as String?)?.trim() ??
          (product['product_name'] as String?)?.trim() ??
          '';
      if (rawName.isEmpty) return null;

      // Marque (ex: "Lesieur", "Président") — on prend la première si plusieurs
      final brandRaw = (product['brands'] as String?)?.trim() ?? '';
      final brand = brandRaw.contains(',')
          ? brandRaw.split(',').first.trim()
          : brandRaw;

      // Nom complet : "Mayonnaise Lesieur"
      // On évite la duplication si le nom contient déjà la marque
      final name = (brand.isNotEmpty &&
              !rawName.toLowerCase().contains(brand.toLowerCase()))
          ? '$rawName $brand'
          : rawName;

      final quantity = (product['quantity'] as String?)?.trim();
      final imageUrl = (product['image_front_url'] as String?)?.trim();

      // Catégorie simplifiée (premier tag lisible)
      String? category;
      final tags = product['categories_tags'] as List<dynamic>?;
      if (tags != null && tags.isNotEmpty) {
        final tag = tags.last.toString(); // ex: "en:breads"
        category = tag.contains(':') ? tag.split(':').last : tag;
      }

      return FoodFactsResult(
        name: name, // ex: "Mayonnaise Lesieur"
        quantity: quantity,
        imageUrl: imageUrl,
        category: category,
      );
    } catch (_) {
      return null;
    }
  }
}
