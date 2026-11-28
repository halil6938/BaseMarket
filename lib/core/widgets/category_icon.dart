import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';

import '../constants/product_categories.dart';

/// Icône d'une catégorie de produits : affiche la vraie image si elle existe
/// dans assets/images/categories/, sinon retombe sur une icône — sans jamais
/// planter, et sans code à changer une fois l'image ajoutée par le commerçant.
class CategoryIcon extends StatelessWidget {
  const CategoryIcon({super.key, required this.category, required this.size});

  final ProductCategory category;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.22),
      child: Image.asset(
        category.imageAsset,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => SizedBox(
          width: size,
          height: size,
          child: Icon(LucideIcons300.image, size: size * 0.6),
        ),
      ),
    );
  }
}
