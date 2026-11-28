import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/firestore_paths.dart';
import '../../../core/constants/product_categories.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/pickup_ticket.dart';
import '../../../core/widgets/shrinkable_title.dart';
import '../../../data/models/models.dart';
import '../../../data/repositories/order_repository.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../data/repositories/shop_repository.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../catalog/shop_catalog_screen.dart' show ProductPhoto, QtyStepper;
import '../catalog/weekly_slot_picker.dart';
import 'cart_provider.dart';
import '../../../core/utils/money.dart';

/// Écran panier : résumé des articles + bouton "Commander".
class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key, required this.shopId, required this.shopName});
  final String shopId;
  final String shopName;

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  bool _ordering = false;
  String? _errorMsg;

  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  /// Aligne le panier sur les prix / disponibilités en ligne.
  void _syncCart(List<Product> products) {
    if (!mounted) return;
    final changed = ref
        .read(cartProvider.notifier)
        .syncWithCatalog(widget.shopId, products);
    if (changed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Votre panier a été mis à jour : des prix ont changé '
              'ou des articles ne sont plus disponibles.'),
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    // Pré-remplir depuis le profil utilisateur
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final products =
          ref.read(shopProductsProvider(widget.shopId)).valueOrNull;
      if (products != null) _syncCart(products);

      final authState = ref.read(authStateProvider).valueOrNull;
      if (authState is Authenticated) {
        final user = authState.user;
        if (user.displayName != null && user.displayName!.isNotEmpty) {
          _nameCtrl.text = user.displayName!;
        }
        if (user.phone != null && user.phone!.isNotEmpty) {
          _phoneCtrl.text = user.phone!;
        }
      }
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _showSlotPicker() async {
    final schedule =
        ref.read(shopWeeklyScheduleProvider(widget.shopId)).valueOrNull;
    if (schedule == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Chargement du planning en cours')),
      );
      return;
    }
    final cart = ref.read(cartProvider.notifier);
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => WeeklySlotPickerSheet(
        shopId: widget.shopId,
        schedule: schedule,
        initialSlot: cart.pickupSlotFor(widget.shopId),
        onSelected: (slot) => Navigator.pop(ctx, slot),
      ),
    );
    if (picked != null) cart.setPickupSlot(widget.shopId, picked);
  }

  Future<void> _placeOrder() async {
    // Valider le formulaire avant tout
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final cart = ref.read(cartProvider.notifier);

    // Créneau obligatoire
    final pickupSlot = cart.pickupSlotFor(widget.shopId);
    if (pickupSlot == null) {
      setState(() =>
          _errorMsg = 'Veuillez d\'abord choisir un créneau de retrait.');
      return;
    }

    if (ref.read(cartProvider).isEmpty) return;
    if (cart.hasOtherShopItems(widget.shopId)) {
      setState(() => _errorMsg =
          'Votre panier contient des articles d\'un autre magasin. '
          'Videz-le puis ajoutez les articles de ce magasin.');
      return;
    }

    // Navigation invité : la connexion n'est demandée qu'à ce moment précis.
    // Le panier, le créneau et le formulaire déjà saisis sont conservés (même
    // écran, mêmes contrôleurs) — l'utilisateur n'a plus qu'à retaper sur
    // "Commander" une fois connecté.
    var authState = ref.read(authStateProvider).valueOrNull;
    if (authState is! Authenticated) {
      await context.push('/auth/client');
      if (!mounted) return;
      authState = ref.read(authStateProvider).valueOrNull;
      if (authState is Authenticated) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content:
                Text('Connecté ! Appuyez de nouveau sur « Commander ».'),
          ),
        );
      }
      return;
    }

    // La commande part au prix du moment : si un prix, une promo ou une
    // disponibilité a changé depuis l'ajout au panier, on met le panier à
    // jour et on laisse le client vérifier le nouveau total.
    final live = ref.read(shopProductsProvider(widget.shopId)).valueOrNull;
    if (live == null) {
      setState(() => _errorMsg =
          'Catalogue en cours de chargement, réessayez dans un instant.');
      return;
    }
    if (cart.syncWithCatalog(widget.shopId, live)) {
      setState(() => _errorMsg =
          'Des prix ou des disponibilités ont changé. Vérifiez votre panier '
          'puis appuyez de nouveau sur « Commander ».');
      return;
    }
    final lines = ref.read(cartProvider);
    if (lines.isEmpty) return;

    final user = authState.user;
    final String phone = _phoneCtrl.text.trim();
    final String name = _nameCtrl.text.trim();

    setState(() {
      _ordering = true;
      _errorMsg = null;
    });

    try {
      // Re-vérification de la capacité du créneau juste avant l'écriture
      // (panier resté ouvert pendant que le créneau se remplit). Si la
      // lecture échoue (hors ligne), les règles Firestore refusent de toute
      // façon une réservation en trop.
      try {
        final slotCount = await ref
            .read(orderRepositoryProvider)
            .fetchSlotCount(widget.shopId, pickupSlot);
        if (slotCount >= kMaxBookingsPerSlot) {
          cart.setPickupSlot(widget.shopId, null);
          if (mounted) {
            setState(() {
              _ordering = false;
              _errorMsg =
                  'Ce créneau vient d\'être complet. Merci d\'en choisir un autre.';
            });
          }
          return;
        }
      } catch (_) {}

      final id = const Uuid().v4();
      final total = ref.read(cartProvider.notifier).total;

      // Sérialisation manuelle des items pour Firestore.
      // Produits au poids : une seule ligne "Nom (750 g)" au prix total
      // calculé depuis le prix au kilo — lisible tel quel par le commerçant.
      final itemsData = lines.map((l) {
        if (l.byWeight) {
          return {
            'productId': l.product.id,
            'name': '${l.product.name} (${formatWeight(l.grams)})',
            'price': double.parse(l.subtotal.toStringAsFixed(2)),
            'qty': 1,
            // Poids choisi : la Cloud Function recalcule le prix à partir de lui.
            'grams': l.grams,
            'scanned': false,
          };
        }
        return {
          'productId': l.product.id,
          'name': l.product.salePrice != null
              ? '${l.product.name} (promo)'
              : l.product.name,
          'price': l.activeUnitPrice,
          'qty': l.qty,
          'scanned': false,
        };
      }).toList();

      final orderData = {
        'shopId': widget.shopId,
        'shopName': widget.shopName,
        'clientId': user.uid,
        'customerPhone': phone,
        'customerName': name,
        'items': itemsData,
        'totalEstimated': total,
        'currency': 'EUR',
        'status': 'pending',
        'statusHistory': [],
        'createdAt': FieldValue.serverTimestamp(),
        'pickupSlot': pickupSlot,
      };

      await FirebaseFirestore.instance
          .collection(FirestorePaths.orders)
          .doc(id)
          .set(orderData);

      await _rememberContact(user, name, phone);

      ref.read(cartProvider.notifier).clear();

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Commande envoyée, le commerçant va la préparer'),
            duration: Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      // Refus des règles Firestore : créneau complet entre-temps, maintenance
      // ou magasin bloqué.
      final denied = e is FirebaseException && e.code == 'permission-denied';
      setState(() {
        _ordering = false;
        _errorMsg = denied
            ? 'Commande refusée : le créneau vient peut-être d\'être complet, '
                'ou le magasin n\'accepte plus de commandes pour le moment. '
                'Choisissez un autre créneau et réessayez.'
            : e.toString();
      });
    }
  }

  /// Enregistre nom/téléphone saisis dans le profil, pour les pré-remplir
  /// à la prochaine commande. Best effort : n'empêche jamais la commande.
  Future<void> _rememberContact(AppUser user, String name, String phone) async {
    if (name == (user.displayName ?? '') && phone == (user.phone ?? '')) {
      return;
    }
    try {
      final parts = name.split(RegExp(r'\s+'));
      await ref.read(authActionsProvider).updateClientProfile(
            uid: user.uid,
            firstName: parts.first,
            lastName: parts.skip(1).join(' '),
            phone: phone,
          );
      ref.invalidate(authStateProvider);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    // Connexion effectuée pendant la session (déclenchée par "Commander") :
    // pré-remplit nom/téléphone si l'utilisateur ne les avait pas encore
    // saisis lui-même.
    // Changement de compte (déconnexion puis autre compte) : on remplace les
    // infos de l'ancien compte au lieu de les garder.
    ref.listen<AsyncValue<AuthState>>(authStateProvider, (prev, next) {
      final user = next.valueOrNull;
      final prevUser = prev?.valueOrNull;
      final prevUid = prevUser is Authenticated ? prevUser.user.uid : null;
      if (user is! Authenticated) {
        if (prevUid != null) {
          _nameCtrl.clear();
          _phoneCtrl.clear();
        }
        return;
      }
      final switched = prevUid != null && prevUid != user.user.uid;
      if (switched || _nameCtrl.text.isEmpty) {
        _nameCtrl.text = user.user.displayName ?? '';
      }
      if (switched || _phoneCtrl.text.isEmpty) {
        _phoneCtrl.text = user.user.phone ?? '';
      }
    });

    // Prix / disponibilités à jour pendant que le panier est affiché.
    ref.watch(shopProductsProvider(widget.shopId));
    ref.listen<AsyncValue<List<Product>>>(
      shopProductsProvider(widget.shopId),
      (_, next) {
        if (next.hasValue) _syncCart(next.requireValue);
      },
    );

    final lines = ref.watch(cartProvider);
    final total = ref.watch(cartProvider.notifier).total;
    final count = ref.watch(cartProvider.notifier).totalItems;
    final selectedSlot =
        ref.watch(cartProvider.notifier).pickupSlotFor(widget.shopId);
    final countLabel = '$count article${count > 1 ? 's' : ''}';

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Retour',
          icon: const Icon(LucideIcons300.arrowLeft),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: const ShrinkableTitle('Panier'),
        actions: [
          if (lines.isNotEmpty)
            TextButton(
              onPressed: () => ref.read(cartProvider.notifier).clear(),
              child: const Text('Vider'),
            ),
          const SizedBox(width: 12),
        ],
      ),
      body: lines.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(LucideIcons300.shoppingBag, color: AppTheme.muted),
                  const SizedBox(height: 12),
                  const Text('Votre panier est vide',
                      style: TextStyle(fontSize: 16)),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    style: TextButton.styleFrom(
                        foregroundColor: AppTheme.accent),
                    child: const Text('Voir les rayons'),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                    children: [
                      for (var i = 0; i < lines.length; i++)
                        _CartLineTile(
                          line: lines[i],
                          last: i == lines.length - 1,
                        ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: () => Navigator.of(context).maybePop(),
                          style: TextButton.styleFrom(
                            foregroundColor: AppTheme.accent,
                            padding: EdgeInsets.zero,
                          ),
                          icon: const Icon(LucideIcons300.plus, size: 16),
                          label: const Text('Continuer mes courses'),
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Retrait, coordonnées, total, commander ──
                Container(
                  decoration: const BoxDecoration(
                    color: AppTheme.card,
                    border: Border(top: BorderSide(color: AppTheme.line)),
                  ),
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                  child: SafeArea(
                    top: false,
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          PickupTicket(
                            slot: selectedSlot,
                            onTap: _showSlotPicker,
                            color: AppTheme.bg,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _LabeledField(
                                  label: 'Nom',
                                  child: TextFormField(
                                    controller: _nameCtrl,
                                    textCapitalization:
                                        TextCapitalization.words,
                                    decoration: _fieldDecoration(
                                        'Pour la commande'),
                                    validator: _required,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _LabeledField(
                                  label: 'Téléphone',
                                  child: TextFormField(
                                    controller: _phoneCtrl,
                                    keyboardType: TextInputType.phone,
                                    decoration:
                                        _fieldDecoration('06 12 34 56 78'),
                                    validator: _required,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Expanded(
                                child: Text(countLabel,
                                    style: const TextStyle(
                                        fontSize: 14, color: AppTheme.text2)),
                              ),
                              Text(eur(total),
                                  style: AppTheme.mono(fontSize: 24)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          const Row(
                            children: [
                              Icon(LucideIcons300.wallet,
                                  size: 16, color: AppTheme.muted),
                              SizedBox(width: 8),
                              Text('Vous payez en magasin, au retrait',
                                  style: TextStyle(
                                      fontSize: 13, color: AppTheme.muted)),
                            ],
                          ),
                          if (_errorMsg != null) ...[
                            const SizedBox(height: 8),
                            Text(_errorMsg!,
                                style: TextStyle(
                                    color:
                                        Theme.of(context).colorScheme.error,
                                    fontSize: 13)),
                          ],
                          const SizedBox(height: 16),
                          Pressable(
                            child: FilledButton.icon(
                              onPressed: _ordering ? null : _placeOrder,
                              icon: _ordering
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white),
                                    )
                                  : const Icon(LucideIcons300.check, size: 16),
                              label: _ordering
                                  ? const Text('Envoi en cours')
                                  : Text.rich(TextSpan(children: [
                                      const TextSpan(text: 'Commander · '),
                                      TextSpan(
                                        text: eur(total),
                                        style: AppTheme.mono(
                                            color: Colors.white),
                                      ),
                                    ])),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  static String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Obligatoire' : null;

  static InputDecoration _fieldDecoration(String hint) => InputDecoration(
        hintText: hint,
        isDense: true,
        fillColor: AppTheme.bg,
      );
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({required this.label, required this.child});
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 13, color: AppTheme.text2)),
          const SizedBox(height: 4),
          child,
        ],
      );
}

// ---------------------------------------------------------------------------
// Ligne de panier
// ---------------------------------------------------------------------------

class _CartLineTile extends ConsumerWidget {
  const _CartLineTile({required this.line, required this.last});
  final CartLine line;
  final bool last;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.read(cartProvider.notifier);
    final product = line.product;
    final muted = AppTheme.mono(
        fontSize: 13, fontWeight: FontWeight.w400, color: AppTheme.muted);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        border: last
            ? null
            : const Border(bottom: BorderSide(color: AppTheme.line)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 56,
            height: 56,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppTheme.line),
            ),
            child: ProductPhoto(url: product.imageUrl, padding: 4),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w500)),
                const SizedBox(height: 2),
                if (line.byWeight)
                  Text(
                    '${eur(line.activePricePerKg)} le kg'
                    '${line.bulkApplied ? ', prix dès 2 kg' : ''}',
                    style: muted,
                  )
                else
                  Text.rich(TextSpan(children: [
                    if (product.salePrice != null) ...[
                      TextSpan(
                        text: eur(product.price),
                        style: muted.copyWith(
                            decoration: TextDecoration.lineThrough),
                      ),
                      const TextSpan(text: '  '),
                    ],
                    TextSpan(
                        text: '${eur(line.activeUnitPrice)} l\'unité',
                        style: muted),
                  ])),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(eur(line.subtotal), style: AppTheme.mono()),
              const SizedBox(height: 8),
              QtyStepper(
                label: line.qtyLabel,
                isLast: line.qty == 1,
                onAdd: () => cart.add(product),
                onRemove: () => cart.remove(product.id),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
