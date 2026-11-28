import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/product_categories.dart';
import '../../../data/models/models.dart';
import '../../../data/repositories/product_repository.dart';
import 'add_product_screen.dart';
import '../../../core/utils/money.dart';
import '../../../core/theme/app_theme.dart';

/// Liste des produits du magasin côté commerçant.
/// Permet d'activer/désactiver et de supprimer des produits.
class MerchantProductsScreen extends ConsumerStatefulWidget {
  const MerchantProductsScreen({super.key, required this.shopId});
  final String shopId;

  @override
  ConsumerState<MerchantProductsScreen> createState() =>
      _MerchantProductsScreenState();
}

class _MerchantProductsScreenState
    extends ConsumerState<MerchantProductsScreen> {
  /// Catégories dépliées (toutes repliées par défaut).
  final _expanded = <String>{};

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(allShopProductsProvider(widget.shopId));

    return productsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Erreur : $e')),
      data: (products) {
        if (products.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(LucideIcons300.package,
                    size: 64,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.3)),
                const SizedBox(height: 16),
                const Text(
                  'Aucun produit.\nAppuyez sur + pour en ajouter un.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15),
                ),
              ],
            ),
          );
        }

        // Regrouper les produits par catégorie.
        final byCat = <String?, List<Product>>{};
        for (final p in products) {
          byCat.putIfAbsent(p.category, () => []).add(p);
        }

        // Catégories connues dans l'ordre défini, puis les produits sans
        // catégorie reconnue regroupés sous « Autres ».
        final knownKeys = kProductCategories
            .map((c) => c.key)
            .where((k) => byCat.containsKey(k))
            .toList();
        final unknownItems = <Product>[];
        for (final entry in byCat.entries) {
          if (categoryFromKey(entry.key) == null) {
            unknownItems.addAll(entry.value);
          }
        }

        final rows = <Widget>[];
        void addSection(String key, String label, List<Product> items) {
          items.sort((a, b) => a.name.compareTo(b.name));
          final open = _expanded.contains(key);
          rows.add(_CategoryHeader(
            label: label,
            count: items.length,
            expanded: open,
            onTap: () => setState(() {
              if (!_expanded.remove(key)) _expanded.add(key);
            }),
          ));
          if (!open) return;
          for (var i = 0; i < items.length; i++) {
            rows.add(_ProductTile(product: items[i]));
            if (i < items.length - 1) {
              rows.add(const Divider(height: 1, indent: 72));
            }
          }
        }

        for (final key in knownKeys) {
          addSection(key,categoryFromKey(key)!.label, [...byCat[key]!]);
        }
        if (unknownItems.isNotEmpty) {
          addSection('_autres','Autres', unknownItems);
        }

        return ListView(
          padding: const EdgeInsets.only(bottom: 16),
          children: rows,
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// En-tête de catégorie
// ---------------------------------------------------------------------------

class _CategoryHeader extends StatelessWidget {
  const _CategoryHeader({
    required this.label,
    required this.count,
    required this.expanded,
    required this.onTap,
  });
  final String label;
  final int count;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.surfaceContainerHighest,
      child: InkWell(
        onTap: onTap,
        child: Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: cs.onSurface,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: cs.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$count',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: cs.primary,
              ),
            ),
          ),
          const SizedBox(width: 6),
          AnimatedRotation(
            turns: expanded ? 0.5 : 0,
            duration: const Duration(milliseconds: 150),
            child: Icon(LucideIcons300.chevronDown, color: cs.onSurfaceVariant),
          ),
        ],
      ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Tuile produit
// ---------------------------------------------------------------------------

class _ProductTile extends ConsumerWidget {
  const _ProductTile({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final repo = ref.read(productRepositoryProvider);

    return ListTile(
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: product.imageUrl != null
            ? Image.network(
                product.imageUrl!,
                width: 52,
                height: 52,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    _PlaceholderIcon(colorScheme: colorScheme),
              )
            : _PlaceholderIcon(colorScheme: colorScheme),
      ),
      title: Text(
        product.name,
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
      subtitle: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 6,
        children: [
          if (product.salePrice != null) ...[
            Text(
              '${eur(product.price)}',
              style: TextStyle(
                decoration: TextDecoration.lineThrough,
                color: colorScheme.onSurface.withValues(alpha: 0.4),
                fontSize: 12,
              ),
            ),
            Text(
             '${eur(product.salePrice!)}',
              style: TextStyle(
                color: AppTheme.text,
                fontWeight: FontWeight.w500,
                fontSize: 13,
              ),
            ),
          ] else
            Text(
              '${eur(product.price)}',
              style: TextStyle(
                color: colorScheme.onSurface.withValues(alpha: 0.65),
              ),
            ),
          if (product.description != null)
            Text(
              '·  ${product.description}',
              style: TextStyle(
                color: colorScheme.onSurface.withValues(alpha: 0.55),
                fontSize: 12,
              ),
            ),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Toggle disponibilité
          Switch(
            value: product.isAvailable,
            onChanged: (val) => repo.setAvailability(product.id, val),
          ),
          // Menu actions
          PopupMenuButton<_Action>(
            onSelected: (action) {
              switch (action) {
                case _Action.promo:
                  _showPromoDialog(context, ref);
                case _Action.edit:
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) =>
                        AddProductScreen(shopId: product.shopId, product: product),
                  ));
                case _Action.delete:
                  _confirmDelete(context, ref);
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: _Action.promo,
                child: Row(children: [
                  Icon(
                    LucideIcons300.tag,
                    size: 20,
                    color: product.salePrice != null
                        ? AppTheme.text
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Text(product.salePrice != null
                      ? 'Modifier / retirer la promo'
                      : 'Mettre en promotion'),
                ]),
              ),
              const PopupMenuItem(
                value: _Action.edit,
                child: Row(children: [
                  Icon(LucideIcons300.pencil, size: 20),
                  SizedBox(width: 12),
                  Text('Modifier le produit'),
                ]),
              ),
              PopupMenuItem(
                value: _Action.delete,
                child: Row(children: [
                  Icon(LucideIcons300.trash2,
                      size: 20, color: colorScheme.error),
                  const SizedBox(width: 12),
                  Text('Supprimer',
                      style: TextStyle(color: colorScheme.error)),
                ]),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _showPromoDialog(BuildContext context, WidgetRef ref) async {
    final repo = ref.read(productRepositoryProvider);
    final ctrl = TextEditingController(
      text: product.salePrice?.toStringAsFixed(2) ?? '',
    );
    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(product.salePrice != null
            ? 'Modifier la promotion'
            : 'Mettre en promotion'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Prix normal : ${eur(product.price)}',
                style: TextStyle(
                  fontSize: 13,
                  color: Theme.of(ctx).colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: ctrl,
                autofocus: true,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Prix promotionnel *',
                  suffixText: '€',
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Obligatoire';
                  final p = double.tryParse(v.replaceAll(',', '.'));
                  if (p == null || p <= 0) return 'Prix invalide';
                  if (p >= product.price) return 'Doit être inférieur au prix normal';
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          if (product.salePrice != null)
            TextButton(
              onPressed: () async {
                await repo.setSalePrice(product.id, null);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(ctx).colorScheme.error,
              ),
              child: const Text('Retirer la promo'),
            ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final price = double.parse(ctrl.text.replaceAll(',', '.'));
              await repo.setSalePrice(product.id, price);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Appliquer'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer ce produit ?'),
        content: Text('« ${product.name} » sera définitivement supprimé.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await ref.read(productRepositoryProvider).deleteProduct(product);
    }
  }
}

enum _Action { promo, edit, delete }

class _PlaceholderIcon extends StatelessWidget {
  const _PlaceholderIcon({required this.colorScheme});
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) => Container(
        width: 52,
        height: 52,
        color: colorScheme.surfaceContainerHighest,
        child: Icon(LucideIcons300.image,
            color: colorScheme.onSurface.withValues(alpha: 0.3)),
      );
}
