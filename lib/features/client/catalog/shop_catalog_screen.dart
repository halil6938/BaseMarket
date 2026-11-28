import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';

import '../../../core/constants/product_categories.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/pickup_ticket.dart';
import '../../../core/widgets/shrinkable_title.dart';
import '../../../data/models/models.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../data/repositories/shop_repository.dart';
import '../cart/add_to_cart.dart';
import '../cart/cart_provider.dart';
import 'weekly_slot_picker.dart';

const _promotions = ProductCategory(key: 'promotions', label: 'Promotions');

/// Catalogue d'un magasin côté client : ticket de retrait, recherche, rayons
/// puis liste des produits d'un rayon. Le créneau se choisit depuis le
/// ticket (ou au moment de commander), plus jamais automatiquement.
class ShopCatalogScreen extends ConsumerStatefulWidget {
  const ShopCatalogScreen({
    super.key,
    required this.shopId,
    required this.shopName,
  });

  final String shopId;
  final String shopName;

  @override
  ConsumerState<ShopCatalogScreen> createState() => _ShopCatalogScreenState();
}

class _ShopCatalogScreenState extends ConsumerState<ShopCatalogScreen> {
  String? _selectedCategory;
  bool _categorySelected = false; // false = rayons, true = liste produits
  bool _promotionsShown = false;
  String _query = '';
  final _searchCtrl = TextEditingController();
  final _searchFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    // Catalogue déjà en mémoire (retour sur ce magasin) : pas de nouvel
    // événement du flux, on aligne donc le panier tout de suite.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final products =
          ref.read(shopProductsProvider(widget.shopId)).valueOrNull;
      if (products != null) _syncCart(products);
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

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
              'ou des articles ne sont plus disponibles'),
        ),
      );
    }
  }

  // ── Créneau horaire ───────────────────────────────────────────────────────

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
    if (picked == null || !mounted) return;
    cart.setPickupSlot(widget.shopId, picked);

    // Premier créneau choisi : on montre les promotions (1 fois par visite).
    if (_promotionsShown) return;
    _promotionsShown = true;
    final promos =
        (ref.read(shopProductsProvider(widget.shopId)).valueOrNull ?? [])
            .where((p) => p.salePrice != null)
            .toList();
    if (promos.isEmpty) return;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => _PromotionSheet(products: promos),
    );
  }

  void _backToRayons({bool focusSearch = false}) {
    setState(() {
      _categorySelected = false;
      _selectedCategory = null;
    });
    if (focusSearch) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _searchFocus.requestFocus());
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(shopProductsProvider(widget.shopId));
    final shopAsync = ref.watch(shopStreamProvider(widget.shopId));

    ref.listen<AsyncValue<List<Product>>>(
      shopProductsProvider(widget.shopId),
      (_, next) {
        if (next.hasValue) _syncCart(next.requireValue);
      },
    );

    final lines = ref.watch(cartProvider);
    final cartCount = lines.fold(0, (s, l) => s + (l.byWeight ? 1 : l.qty));
    final cartTotal = lines.fold(0.0, (s, l) => s + l.subtotal);
    final slot = ref.watch(cartProvider.notifier).pickupSlotFor(widget.shopId);

    // Un magasin bloqué par l'administration est traité comme indisponible,
    // même si le commerçant l'a laissé « ouvert ».
    final shop = shopAsync.valueOrNull;
    final isOpen = (shop?.isOpen ?? true) && !(shop?.blockedByAdmin ?? false);

    // Route go_router (et non Navigator.push) : indispensable pour que le
    // bouton retour du téléphone revienne bien au catalogue.
    void openCart() => context.push(
          '/shop/${widget.shopId}/cart',
          extra: widget.shopName,
        );

    final ticket = PickupTicket(slot: slot, onTap: _showSlotPicker);
    final categoryLabel = _selectedCategory == null
        ? 'Tous les produits'
        : _selectedCategory == _promotions.key
            ? _promotions.label
            : categoryFromKey(_selectedCategory)?.label ?? '';

    return PopScope(
      // Retour depuis la liste des produits : on revient aux rayons.
      canPop: !_categorySelected,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _categorySelected) _backToRayons();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Retour',
            icon: const Icon(LucideIcons300.arrowLeft),
            onPressed: () => _categorySelected
                ? _backToRayons()
                : Navigator.of(context).maybePop(),
          ),
          title: ShrinkableTitle(
              _categorySelected ? categoryLabel : widget.shopName),
          actions: [
            if (_categorySelected)
              IconButton(
                tooltip: 'Rechercher',
                icon: const Icon(LucideIcons300.search),
                onPressed: () => _backToRayons(focusSearch: true),
              )
            else
              IconButton(
                tooltip: 'Panier',
                onPressed: openCart,
                icon: Badge.count(
                  count: cartCount,
                  isLabelVisible: cartCount > 0,
                  backgroundColor: AppTheme.text,
                  textColor: AppTheme.card,
                  child: const Icon(LucideIcons300.shoppingBag),
                ),
              ),
            const SizedBox(width: 8),
          ],
        ),
        bottomNavigationBar: cartCount == 0 || !isOpen
            ? null
            : _CartBar(count: cartCount, total: cartTotal, onTap: openCart),
        body: !isOpen
            ? _ClosedView(shopName: widget.shopName)
            : productsAsync.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) => _ErrorView(message: e.toString()),
                data: (products) {
                  if (products.isEmpty) return const _EmptyView();
                  if (!_categorySelected) {
                    return _RayonsView(
                      products: products,
                      ticket: ticket,
                      searchCtrl: _searchCtrl,
                      searchFocus: _searchFocus,
                      query: _query,
                      onQuery: (q) => setState(() => _query = q),
                      onCategorySelected: (key) => setState(() {
                        _selectedCategory = key;
                        _categorySelected = true;
                      }),
                    );
                  }
                  return _ProductCatalog(
                    products: products,
                    ticket: ticket,
                    selectedCategory: _selectedCategory,
                    title: categoryLabel,
                    onCategoryChanged: (c) =>
                        setState(() => _selectedCategory = c),
                  );
                },
              ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Rayons : ticket, recherche, grille des rayons
// ---------------------------------------------------------------------------

class _RayonsView extends StatelessWidget {
  const _RayonsView({
    required this.products,
    required this.ticket,
    required this.searchCtrl,
    required this.searchFocus,
    required this.query,
    required this.onQuery,
    required this.onCategorySelected,
  });

  final List<Product> products;
  final Widget ticket;
  final TextEditingController searchCtrl;
  final FocusNode searchFocus;
  final String query;
  final ValueChanged<String> onQuery;
  final ValueChanged<String?> onCategorySelected;

  @override
  Widget build(BuildContext context) {
    final promoCount = products.where((p) => p.salePrice != null).length;
    final presentKeys = products.map((p) => p.category).toSet();
    final rayons = kProductCategories
        .where((c) => c.key != _promotions.key && presentKeys.contains(c.key))
        .toList();
    final q = query.trim().toLowerCase();
    final results = q.isEmpty
        ? const <Product>[]
        : products.where((p) => p.name.toLowerCase().contains(q)).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        ticket,
        const SizedBox(height: 16),
        TextField(
          controller: searchCtrl,
          focusNode: searchFocus,
          onChanged: onQuery,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Rechercher un produit',
            prefixIcon: const Icon(LucideIcons300.search, size: 16),
            enabledBorder: const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(10)),
              borderSide: BorderSide.none,
            ),
            suffixIcon: q.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Effacer',
                    icon: const Icon(LucideIcons300.x, size: 16),
                    onPressed: () {
                      searchCtrl.clear();
                      onQuery('');
                    },
                  ),
          ),
        ),
        if (q.isNotEmpty) ...[
          _SectionHead(
            title: 'Résultats',
            count: '${results.length} produit${results.length > 1 ? 's' : ''}',
          ),
          const SizedBox(height: 12),
          if (results.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Text('Aucun produit ne correspond à votre recherche',
                  style: TextStyle(color: AppTheme.text2)),
            )
          else
            _ProductGrid(products: results, scrollable: false),
        ] else ...[
          if (promoCount > 0) ...[
            const SizedBox(height: 16),
            Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => onCategorySelected(_promotions.key),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(LucideIcons300.tag),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Promotions',
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500)),
                            Text(
                              '$promoCount article${promoCount > 1 ? 's' : ''} en promotion',
                              style: const TextStyle(
                                  fontSize: 14, color: AppTheme.text2),
                            ),
                          ],
                        ),
                      ),
                      const Icon(LucideIcons300.chevronRight,
                          color: AppTheme.muted),
                    ],
                  ),
                ),
              ),
            ),
          ],
          _SectionHead(
            title: 'Rayons',
            count: '${rayons.length} rayon${rayons.length > 1 ? 's' : ''}',
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 16,
              childAspectRatio: 0.66,
            ),
            itemCount: rayons.length,
            itemBuilder: (_, i) => RayonTile(
              category: rayons[i],
              onTap: () => onCategorySelected(rayons[i].key),
            ),
          ),
        ],
      ],
    );
  }
}

class _SectionHead extends StatelessWidget {
  const _SectionHead({required this.title, required this.count});
  final String title;
  final String count;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 24),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: Text(title,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w500)),
            ),
            Text(count,
                style: AppTheme.mono(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: AppTheme.muted)),
          ],
        ),
      );
}

/// Photo du rayon, nom dessous en texte foncé (plus de voile sur l'image).
class RayonTile extends StatelessWidget {
  const RayonTile({required this.category, required this.onTap});
  final ProductCategory category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  category.imageAsset,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    color: AppTheme.raised,
                    child: const Icon(LucideIcons300.image,
                        color: AppTheme.muted),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              category.label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontSize: 14, height: 18 / 14, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Liste des produits d'un rayon
// ---------------------------------------------------------------------------

class _ProductCatalog extends StatelessWidget {
  const _ProductCatalog({
    required this.products,
    required this.ticket,
    required this.selectedCategory,
    required this.title,
    required this.onCategoryChanged,
  });

  final List<Product> products;
  final Widget ticket;
  final String? selectedCategory;
  final String title;
  final ValueChanged<String?> onCategoryChanged;

  @override
  Widget build(BuildContext context) {
    final presentKeys = products.map((p) => p.category).toSet();
    final hasPromos = products.any((p) => p.salePrice != null);
    final categories = [
      if (hasPromos) _promotions,
      ...kProductCategories.where(
          (c) => c.key != _promotions.key && presentKeys.contains(c.key)),
    ];

    final filtered = selectedCategory == null
        ? products
        : selectedCategory == _promotions.key
            ? products.where((p) => p.salePrice != null).toList()
            : products.where((p) => p.category == selectedCategory).toList();

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          sliver: SliverToBoxAdapter(child: ticket),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              children: [
                _FilterChip(
                  label: 'Tous',
                  selected: selectedCategory == null,
                  onTap: () => onCategoryChanged(null),
                ),
                for (final c in categories)
                  _FilterChip(
                    label: c.label,
                    selected: selectedCategory == c.key,
                    onTap: () => onCategoryChanged(c.key),
                  ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverToBoxAdapter(
            child: _SectionHead(
              title: title,
              count:
                  '${filtered.length} produit${filtered.length > 1 ? 's' : ''}',
            ),
          ),
        ),
        if (filtered.isEmpty)
          const SliverPadding(
            padding: EdgeInsets.all(20),
            sliver: SliverToBoxAdapter(
              child: Text('Aucun produit dans ce rayon',
                  style: TextStyle(color: AppTheme.text2)),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            sliver: SliverGrid.builder(
              gridDelegate: _productGridDelegate,
              itemCount: filtered.length,
              itemBuilder: (_, i) => _ProductCard(product: filtered[i]),
            ),
          ),
      ],
    );
  }
}

// 2 colonnes sur mobile, plus sur grand écran : taille de carte constante.
const _productGridDelegate = SliverGridDelegateWithMaxCrossAxisExtent(
  maxCrossAxisExtent: 220,
  crossAxisSpacing: 12,
  mainAxisSpacing: 12,
  mainAxisExtent: 280,
);

class _ProductGrid extends StatelessWidget {
  const _ProductGrid({required this.products, this.scrollable = true});
  final List<Product> products;
  final bool scrollable;

  @override
  Widget build(BuildContext context) => GridView.builder(
        shrinkWrap: !scrollable,
        physics: scrollable ? null : const NeverScrollableScrollPhysics(),
        gridDelegate: _productGridDelegate,
        itemCount: products.length,
        itemBuilder: (_, i) => _ProductCard(product: products[i]),
      );
}

class _FilterChip extends StatelessWidget {
  const _FilterChip(
      {required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Semantics(
        button: true,
        selected: selected,
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: AppTheme.fast,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? AppTheme.text : AppTheme.card,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                  color: selected ? AppTheme.text : AppTheme.lineStrong),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: selected ? AppTheme.card : AppTheme.text2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Carte produit (tappable → fiche produit)
// ---------------------------------------------------------------------------

class _ProductCard extends ConsumerWidget {
  const _ProductCard({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.read(cartProvider.notifier);
    final qty = ref.watch(cartProvider.select((lines) => lines
        .where((l) => l.product.id == product.id)
        .fold(0, (s, l) => s + l.qty)));
    final byWeight = isSoldByWeight(product.category);
    final unit = byWeight ? ' /kg' : '';

    return Material(
      color: AppTheme.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
        side: BorderSide(color: AppTheme.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        // Route go_router : le bouton retour du téléphone revient au catalogue.
        onTap: () => context.push('/shop/${product.shopId}/product',
            extra: product),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: ProductPhoto(url: product.imageUrl)),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: SizedBox(
                  height: 40,
                  child: Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 14,
                        height: 20 / 14,
                        fontWeight: FontWeight.w500),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (product.salePrice != null)
                            Text(
                              eur(product.price),
                              style: AppTheme.mono(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w400,
                                      color: AppTheme.muted)
                                  .copyWith(
                                      decoration: TextDecoration.lineThrough),
                            )
                          else if (byWeight && product.bulkPrice != null)
                            Text(
                              '${eur(product.bulkPrice!)} dès 2 kg',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.mono(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w400,
                                  color: AppTheme.muted),
                            ),
                          Text.rich(
                            TextSpan(children: [
                              TextSpan(
                                text: eur(
                                    product.salePrice ?? product.price),
                                style: AppTheme.mono(),
                              ),
                              TextSpan(
                                text: unit,
                                style: AppTheme.mono(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w400,
                                    color: AppTheme.muted),
                              ),
                            ]),
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.fade,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (qty == 0)
                      _SquareButton(
                        tooltip: 'Ajouter au panier',
                        icon: LucideIcons300.plus,
                        onTap: () => addToCart(context, ref, product),
                      ),
                  ],
                ),
              ),
              // Après ajout : sélecteur sous le prix, sur toute la largeur
              // (la photo cède la place, le prix reste lisible).
              if (qty > 0) ...[
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: QtyStepper(
                    label: byWeight
                        ? formatWeight(qty * kWeightStepGrams)
                        : '$qty',
                    isLast: qty == 1,
                    onAdd: () => cart.add(product),
                    onRemove: () => cart.remove(product.id),
                    expand: true,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Photo produit en entier sur fond blanc, avec image de remplacement
/// tant qu'elle charge ou si elle ne charge pas.
class ProductPhoto extends StatelessWidget {
  const ProductPhoto({super.key, required this.url, this.padding = 8});
  final String? url;
  final double padding;

  @override
  Widget build(BuildContext context) {
    const placeholder = Center(
      child: Icon(LucideIcons300.image, color: AppTheme.muted),
    );
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.all(Radius.circular(8)),
      ),
      child: url == null
          ? placeholder
          : Padding(
              padding: EdgeInsets.all(padding),
              child: Image.network(
                url!,
                fit: BoxFit.contain,
                loadingBuilder: (_, child, progress) =>
                    progress == null ? child : placeholder,
                errorBuilder: (_, _, _) => placeholder,
              ),
            ),
    );
  }
}

class _SquareButton extends StatelessWidget {
  const _SquareButton(
      {required this.tooltip, required this.icon, required this.onTap});
  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
        message: tooltip,
        child: Material(
          color: AppTheme.card,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(8)),
            side: BorderSide(color: AppTheme.lineStrong),
          ),
          child: InkWell(
            onTap: onTap,
            customBorder: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(8))),
            child: SizedBox(
              width: 32,
              height: 32,
              child: Icon(icon, size: 16, color: AppTheme.text),
            ),
          ),
        ),
      );
}

/// Sélecteur de quantité compact « − 1 + » ; le moins devient une corbeille
/// quand il ne reste qu'un article.
class QtyStepper extends StatelessWidget {
  const QtyStepper({
    super.key,
    required this.label,
    required this.isLast,
    required this.onAdd,
    required this.onRemove,
    this.expand = false,
  });
  final String label;
  final bool isLast;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    Widget btn(IconData icon, String tip, VoidCallback onTap) => IconButton(
          tooltip: tip,
          onPressed: onTap,
          icon: Icon(icon, size: 16),
          constraints: const BoxConstraints.tightFor(width: 28, height: 32),
          padding: EdgeInsets.zero,
          style: IconButton.styleFrom(
            shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(8))),
          ),
        );

    return Container(
      height: 32,
      decoration: BoxDecoration(
        color: AppTheme.raised,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        children: [
          btn(isLast ? LucideIcons300.trash2 : LucideIcons300.minus,
              isLast ? 'Retirer du panier' : 'Retirer un', onRemove),
          if (expand)
            Expanded(child: _label())
          else
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 20),
              child: _label(),
            ),
          btn(LucideIcons300.plus, 'Ajouter un', onAdd),
        ],
      ),
    );
  }

  Widget _label() => Text(label,
      textAlign: TextAlign.center,
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.fade,
      style: AppTheme.mono(fontSize: 14));
}

/// Barre verte fixe en bas : nombre d'articles, accès au panier, total.
class _CartBar extends StatelessWidget {
  const _CartBar(
      {required this.count, required this.total, required this.onTap});
  final int count;
  final double total;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Pressable(
        child: FilledButton(
          onPressed: onTap,
          style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 16)),
          child: Row(
            children: [
              const Icon(LucideIcons300.shoppingBag, size: 16),
              const SizedBox(width: 8),
              Text('$count article${count > 1 ? 's' : ''}'),
              const Spacer(),
              const Text('Voir le panier · '),
              Text(eur(total), style: AppTheme.mono(color: Colors.white)),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Promotions — affichées après le premier choix de créneau
// ---------------------------------------------------------------------------

class _PromotionSheet extends StatelessWidget {
  const _PromotionSheet({required this.products});
  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.of(context).padding.bottom;
    return ConstrainedBox(
      constraints:
          BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.88),
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 8, 20, bottomPad + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppTheme.lineStrong,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const Text('Promotions en cours',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500)),
            const SizedBox(height: 4),
            Text(
              '${products.length} article${products.length > 1 ? 's' : ''} en promotion aujourd\'hui',
              style: const TextStyle(fontSize: 14, color: AppTheme.text2),
            ),
            const SizedBox(height: 16),
            Flexible(child: _ProductGrid(products: products)),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48)),
              child: const Text('Voir tous les rayons'),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Vues utilitaires
// ---------------------------------------------------------------------------

class _MessageView extends StatelessWidget {
  const _MessageView(
      {required this.icon, required this.title, this.detail, this.isError = false});
  final IconData icon;
  final String title;
  final String? detail;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppTheme.muted),
            const SizedBox(height: 12),
            Text(title,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
            if (detail != null) ...[
              const SizedBox(height: 6),
              Text(
                detail!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: isError ? 12 : 14,
                  color: isError
                      ? Theme.of(context).colorScheme.error
                      : AppTheme.text2,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ClosedView extends StatelessWidget {
  const _ClosedView({required this.shopName});
  final String shopName;

  @override
  Widget build(BuildContext context) => _MessageView(
        icon: LucideIcons300.clock,
        title: '$shopName : commandes temporairement indisponibles',
        detail: 'Pas de créneau de retrait disponible pour le moment, '
            'revenez plus tard',
      );
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) => const _MessageView(
        icon: LucideIcons300.store,
        title: 'Aucun produit disponible pour le moment',
      );
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) => _MessageView(
        icon: LucideIcons300.wifiOff,
        title: 'Impossible de charger les produits',
        detail: message,
        isError: true,
      );
}
