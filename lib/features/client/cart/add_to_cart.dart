import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/models.dart';
import 'cart_provider.dart';

/// Ajoute [product] au panier. Si le panier contient déjà des articles d'un
/// autre magasin, propose de le vider : une commande = un seul magasin.
Future<void> addToCart(
    BuildContext context, WidgetRef ref, Product product) async {
  final cart = ref.read(cartProvider.notifier);
  if (cart.hasOtherShopItems(product.shopId)) {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Changer de magasin ?'),
        content: const Text(
          'Votre panier contient des articles d\'un autre magasin. '
          'Une commande ne peut concerner qu\'un seul magasin : '
          'le panier actuel sera vidé.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            child: const Text('Vider et ajouter'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final slot = cart.pickupSlotFor(product.shopId);
    cart.clear();
    if (slot != null) cart.setPickupSlot(product.shopId, slot);
  }
  cart.add(product);
}
