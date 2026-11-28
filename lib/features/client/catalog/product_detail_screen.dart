import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';

import '../../../core/constants/product_categories.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/pickup_ticket.dart';
import '../../../core/widgets/shrinkable_title.dart';
import '../../../data/models/models.dart';
import '../cart/add_to_cart.dart';
import '../cart/cart_provider.dart';
import 'shop_catalog_screen.dart' show ProductPhoto;

/// Fiche produit : photo en entier, infos, ajout au panier.
class ProductDetailScreen extends ConsumerWidget {
  const ProductDetailScreen({super.key, required this.product});
  final Product product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.read(cartProvider.notifier);
    final qty = ref.watch(cartProvider.select((lines) => lines
        .where((l) => l.product.id == product.id)
        .fold(0, (s, l) => s + l.qty)));
    final cat = categoryFromKey(product.category);
    final byWeight = cat?.soldByWeight ?? false;
    final unit = byWeight ? ' le kg' : '';

    // Prix dégressif : appliqué dès 2 kg, SAUF si une promo ponctuelle est
    // active — dans ce cas le prix promo s'applique à tous les paliers.
    final grams = qty * kWeightStepGrams;
    final onSale = product.salePrice != null;
    final bulkActive = byWeight &&
        !onSale &&
        product.bulkPrice != null &&
        grams >= kBulkThresholdGrams;
    final pricePerKg =
        bulkActive ? product.bulkPrice! : (product.salePrice ?? product.price);

    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (cat != null)
          Text(cat.label,
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.muted)),
        const SizedBox(height: 4),
        Text(product.name,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500)),
        if (product.description != null &&
            product.description!.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(product.description!,
              style: const TextStyle(fontSize: 15, color: AppTheme.text2)),
        ],
        const SizedBox(height: 20),

        // Prix
        if (onSale)
          Text(
            '${eur(product.price)}$unit',
            style: AppTheme.mono(
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                    color: AppTheme.muted)
                .copyWith(decoration: TextDecoration.lineThrough),
          ),
        Text.rich(TextSpan(children: [
          TextSpan(
            text: eur(product.salePrice ?? product.price),
            style: AppTheme.mono(fontSize: 28),
          ),
          TextSpan(
            text: unit,
            style: AppTheme.mono(
                fontSize: 15,
                fontWeight: FontWeight.w400,
                color: AppTheme.muted),
          ),
        ])),

        // Prix dégressif (masqué si promo active)
        if (byWeight && !onSale && product.bulkPrice != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppTheme.card,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppTheme.line),
            ),
            child: Row(
              children: [
                Icon(
                  bulkActive ? LucideIcons300.circleCheck : LucideIcons300.tag,
                  size: 16,
                  color: bulkActive ? AppTheme.accent : AppTheme.text2,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    bulkActive
                        ? 'Prix dégressif appliqué : ${eur(product.bulkPrice!)} le kg'
                        : 'Prix dégressif : ${eur(product.bulkPrice!)} le kg '
                            'dès ${formatWeight(kBulkThresholdGrams)}',
                    style: const TextStyle(fontSize: 14, color: AppTheme.text2),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        if (byWeight)
          Text(
            'Vendu au poids, par palier de ${formatWeight(kWeightStepGrams)}',
            style: const TextStyle(fontSize: 13, color: AppTheme.text2),
          ),
        const Row(
          children: [
            Icon(LucideIcons300.wallet, size: 16, color: AppTheme.muted),
            SizedBox(width: 8),
            Expanded(
              child: Text('Prix indicatif, vous payez en magasin au retrait',
                  style: TextStyle(fontSize: 13, color: AppTheme.muted)),
            ),
          ],
        ),
        const SizedBox(height: 32),

        // Bouton panier
        if (qty == 0)
          Pressable(
            child: FilledButton.icon(
              onPressed: () => addToCart(context, ref, product),
              icon: const Icon(LucideIcons300.shoppingBag, size: 16),
              label: Text(
                  byWeight ? 'Ajouter 250 g au panier' : 'Ajouter au panier'),
            ),
          )
        else
          _LargeStepper(
            label: byWeight ? formatWeight(grams) : '$qty',
            sublabel: byWeight ? eur(pricePerKg * grams / 1000) : null,
            isLast: qty == 1,
            onAdd: () => cart.add(product),
            onRemove: () => cart.remove(product.id),
          ),
      ],
    );

    final photo = ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: ProductPhoto(url: product.imageUrl, padding: 24),
    );

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Retour',
          icon: const Icon(LucideIcons300.arrowLeft),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: ShrinkableTitle(cat?.label ?? ''),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          // Grand écran : photo et informations côte à côte.
          if (constraints.maxWidth >= 900) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(32, 16, 32, 48),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 5,
                        child: AspectRatio(aspectRatio: 1, child: photo),
                      ),
                      const SizedBox(width: 40),
                      Expanded(flex: 6, child: details),
                    ],
                  ),
                ),
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
            children: [
              AspectRatio(aspectRatio: 1, child: photo),
              const SizedBox(height: 20),
              details,
            ],
          );
        },
      ),
    );
  }
}

class _LargeStepper extends StatelessWidget {
  const _LargeStepper({
    required this.label,
    this.sublabel,
    required this.isLast,
    required this.onAdd,
    required this.onRemove,
  });

  final String label;
  final String? sublabel;
  final bool isLast;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    Widget btn(IconData icon, String tip, VoidCallback onTap) => IconButton(
          tooltip: tip,
          onPressed: onTap,
          icon: Icon(icon, size: 20),
          constraints: const BoxConstraints.tightFor(width: 48, height: 48),
        );

    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: AppTheme.raised,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          btn(isLast ? LucideIcons300.trash2 : LucideIcons300.minus,
              isLast ? 'Retirer du panier' : 'Retirer', onRemove),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(label, style: AppTheme.mono(fontSize: 17)),
                if (sublabel != null)
                  Text(sublabel!,
                      style: AppTheme.mono(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: AppTheme.text2)),
              ],
            ),
          ),
          btn(LucideIcons300.plus, 'Ajouter', onAdd),
        ],
      ),
    );
  }
}
