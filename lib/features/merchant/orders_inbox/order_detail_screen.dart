import 'package:barcode_widget/barcode_widget.dart' as bw;
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../core/widgets/shrinkable_title.dart';
import '../../../core/constants/product_categories.dart';
import '../../../core/widgets/web_barcode_scanner.dart';
import '../../../data/models/models.dart';
import '../../../data/repositories/order_repository.dart';
import '../../../data/repositories/product_repository.dart';
import '../../client/cart/cart_provider.dart';
import '../../../core/utils/money.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_info.dart';

/// Détail d'une commande + actions de changement de statut.
/// En mode "preparing" : scanner EAN, validation manuelle, ajout/suppression.
class OrderDetailScreen extends ConsumerStatefulWidget {
  const OrderDetailScreen({super.key, required this.order});
  final Order order;

  @override
  ConsumerState<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends ConsumerState<OrderDetailScreen> {
  bool _loading = false;

  // ── Scanner ───────────────────────────────────────────────────────────────
  bool _scannerOpen = false;
  bool _isProcessing = false;
  String? _lastScanResult;
  Color _lastScanColor = AppTheme.accent;

  // ── Total calculé depuis les articles locaux (mis à jour en temps réel) ──
  double get _localTotal =>
      _items.fold(0.0, (s, i) => s + i.price * i.qty);

  // ── Statut local (permet de rester sur l'écran lors de pending→preparing) ──
  OrderStatus? _localStatus;

  // Statut effectif : priorité au statut local, sinon celui de l'order
  OrderStatus get _effectiveStatus => _localStatus ?? widget.order.status;

  // ── Items locaux (copie mutable) ──────────────────────────────────────────
  late List<OrderItem> _items;
  final Map<String, int> _scannedQty = {}; // productId → nb scanné
  List<Product>? _loadedProducts; // disponibles (ajout d'article)
  List<Product>? _allProducts; // tout le catalogue (reconnaissance du scan)

  // ── Init / dispose ────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    _items = [...widget.order.items];
    for (final item in _items) {
      if (item.scanned) _scannedQty[item.productId] = item.qty;
    }
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  Color _statusColor(OrderStatus s, ColorScheme cs) => switch (s) {
        OrderStatus.pending => AppTheme.text,
        OrderStatus.preparing => AppTheme.text2,
        OrderStatus.ready => AppTheme.accent,
        OrderStatus.completed => cs.primary,
        OrderStatus.cancelled => cs.error,
      };

  String _statusLabel(OrderStatus s) => switch (s) {
        OrderStatus.pending => 'Nouvelle',
        OrderStatus.preparing => 'En préparation',
        OrderStatus.ready => 'Prête',
        OrderStatus.completed => 'Retirée',
        OrderStatus.cancelled => 'Annulée',
      };

  // ── Actions statut ────────────────────────────────────────────────────────

  Future<void> _changeStatus(OrderStatus next, {String? code}) async {
    setState(() => _loading = true);
    try {
      await ref
          .read(orderRepositoryProvider)
          .updateStatus(widget.order.id, next, pickupCode: code);
      if (!mounted) return;
      // pending→preparing et preparing→ready : on reste sur l'écran
      if (next == OrderStatus.preparing || next == OrderStatus.ready) {
        setState(() {
          _localStatus = next;
          _loading = false;
        });
      } else {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Erreur : $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted && _loading) setState(() => _loading = false);
    }
  }

  Future<void> _confirm(String message, VoidCallback onConfirm) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmation'),
        content: Text(message),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Confirmer')),
        ],
      ),
    );
    if (ok == true) onConfirm();
  }

  // ── Gestion des articles ──────────────────────────────────────────────────

  List<Map<String, dynamic>> _itemsToMaps() => _items
      .map((i) => {
            'productId': i.productId,
            'name': i.name,
            'price': i.price,
            'qty': i.qty,
            'scanned': i.scanned,
            if (i.finalQty != null) 'finalQty': i.finalQty,
            if (i.finalPrice != null) 'finalPrice': i.finalPrice,
          })
      .toList();

  Future<void> _saveItems() async {
    await ref
        .read(orderRepositoryProvider)
        .updateOrderItems(widget.order.id, _itemsToMaps());
  }

  Future<void> _deleteItem(OrderItem item) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer l\'article ?'),
        content: Text('Retirer "${item.name}" de la commande ?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() {
      _items.removeWhere((i) => i.productId == item.productId);
      _scannedQty.remove(item.productId);
    });
    await _saveItems();
  }

  /// Demande le poids d'un produit vendu au kilo (paliers de 250 g).
  Future<int?> _askWeight(Product product) {
    var grams = kWeightStepGrams;
    return showDialog<int>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(product.name),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Poids à ajouter à la commande'),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton.filledTonal(
                    onPressed: grams > kWeightStepGrams
                        ? () => setDialogState(() => grams -= kWeightStepGrams)
                        : null,
                    icon: const Icon(LucideIcons300.minus),
                  ),
                  SizedBox(
                    width: 110,
                    child: Text(
                      formatWeight(grams),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.w500),
                    ),
                  ),
                  IconButton.filledTonal(
                    onPressed: () =>
                        setDialogState(() => grams += kWeightStepGrams),
                    icon: const Icon(LucideIcons300.plus),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, grams),
              style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
              child: const Text('Ajouter'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addProduct(Product product) async {
    final existing =
        _items.where((i) => i.productId == product.id).firstOrNull;

    // Produit au poids : une ligne "Nom (750 g)" au prix total, calculé
    // comme dans le panier client (promo, prix dégressif dès 2 kg).
    if (isSoldByWeight(product.category)) {
      if (existing != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('« ${product.name} » est déjà dans la commande. '
              'Supprimez la ligne puis ajoutez-la de nouveau avec le bon poids.'),
        ));
        return;
      }
      final grams = await _askWeight(product);
      if (grams == null || !mounted) return;
      final line = CartLine(product: product, qty: grams ~/ kWeightStepGrams);
      setState(() {
        _items.add(OrderItem(
          productId: product.id,
          name: '${product.name} (${formatWeight(grams)})',
          price: double.parse(line.subtotal.toStringAsFixed(2)),
          qty: 1,
        ));
      });
      await _saveItems();
      return;
    }

    if (existing != null) {
      final newQty = existing.qty + 1;
      setState(() {
        _items = _items
            .map((i) => i.productId == product.id
                ? i.copyWith(
                    qty: newQty,
                    scanned: (_scannedQty[i.productId] ?? 0) >= newQty,
                    finalQty: null,
                    finalPrice: null,
                  )
                : i)
            .toList();
      });
    } else {
      setState(() {
        _items.add(OrderItem(
          productId: product.id,
          name: product.salePrice != null
              ? '${product.name} (promo)'
              : product.name,
          price: product.salePrice ?? product.price,
          qty: 1,
        ));
      });
    }
    await _saveItems();
  }

  /// Marque un article scanné / non scanné dans la copie locale, puis
  /// enregistre toute la liste. La copie locale fait foi : un ajout ou une
  /// suppression d'article ne peut plus effacer un scan déjà fait, et deux
  /// coches rapprochées ne s'écrasent plus.
  Future<void> _setScanned(String productId, bool scanned) {
    setState(() {
      _items = _items
          .map((i) =>
              i.productId == productId ? i.copyWith(scanned: scanned) : i)
          .toList();
    });
    return _saveItems();
  }

  void _toggleItemManual(OrderItem item) {
    final current = _scannedQty[item.productId] ?? 0;
    final next = current >= item.qty ? 0 : item.qty;
    _scannedQty[item.productId] = next;
    _setScanned(item.productId, next >= item.qty);
  }

  // ── Scanner ───────────────────────────────────────────────────────────────

  /// Chiffres du code sans zéros de tête (UPC-A 12 ≡ EAN-13 « 0… »).
  static String _eanKey(String code) =>
      code.replaceAll(RegExp(r'\D'), '').replaceFirst(RegExp(r'^0+'), '');

  /// Propose d'associer un code inconnu à un article restant à scanner ;
  /// le code est alors enregistré sur le produit pour les prochains scans.
  Future<OrderItem?> _associateCode(String code) async {
    final remaining = _items
        .where((i) => (_scannedQty[i.productId] ?? 0) < i.qty)
        .toList();
    if (remaining.isEmpty) return null;

    final chosen = await showDialog<OrderItem>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Code-barres inconnu'),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Le code $code n\'est associé à aucun produit. '
                  'À quel article de la commande correspond-il ?'),
              const SizedBox(height: 8),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: remaining
                      .map((i) => ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(i.name),
                            trailing: const Icon(LucideIcons300.link),
                            onTap: () => Navigator.pop(ctx, i),
                          ))
                      .toList(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Aucun'),
          ),
        ],
      ),
    );
    if (chosen == null || !mounted) return null;

    try {
      await ref.read(productRepositoryProvider).setEan(chosen.productId, code);
    } catch (_) {
      // Code non mémorisé : l'article est tout de même compté cette fois-ci.
    }
    return chosen;
  }

  Future<void> _onBarcodeDetected(String code) async {
    if (_isProcessing || !_scannerOpen || code.isEmpty) return;

    setState(() => _isProcessing = true);
    HapticFeedback.mediumImpact();

    // Chercher le produit par code-barres dans TOUT le catalogue (même
    // indisponible), en comparant les chiffres sans les zéros de tête :
    // un même article peut être lu en UPC-A (12) ou EAN-13 (13 chiffres).
    final key = _eanKey(code);
    Product? matched;
    for (final p in _allProducts ?? const <Product>[]) {
      if (p.ean != null && _eanKey(p.ean!) == key) {
        matched = p;
        break;
      }
    }

    OrderItem? found;
    if (matched == null) {
      // Code inconnu (produit créé sans code-barres, par ex.) : on propose
      // de l'associer à un article de la commande.
      found = await _associateCode(code);
      if (found == null) {
        _showScanFeedback('Code $code inconnu', Colors.red);
        return;
      }
    } else {
      found = _items.where((i) => i.productId == matched!.id).firstOrNull;
      if (found == null) {
        _showScanFeedback(
           '"${matched.name}" n\'est pas dans cette commande',
            Colors.red);
        return;
      }
    }
    final item = found;

    final currentScanned = _scannedQty[item.productId] ?? 0;
    if (currentScanned >= item.qty) {
      _showScanFeedback('${item.name} — déjà complet', AppTheme.accent);
      return;
    }

    final newScanned = currentScanned + 1;
    setState(() => _scannedQty[item.productId] = newScanned);

    final isComplete = newScanned >= item.qty;
    if (isComplete) {
      try {
        await _setScanned(item.productId, true);
      } catch (_) {
        _showScanFeedback('Scan non enregistré, vérifiez la connexion',
            Colors.red);
        return;
      }
    }

    _showScanFeedback(
      isComplete
          ? '${item.name} — complet !'
          : '${item.name} — $newScanned/${item.qty}',
      isComplete ? AppTheme.accent : AppTheme.text,
    );
  }

  void _showScanFeedback(String message, Color color) {
    setState(() {
      _lastScanResult = message;
      _lastScanColor = color;
    });
    Future.delayed(const Duration(milliseconds: 2000), () {
      if (mounted) {
        setState(() {
          _lastScanResult = null;
          _isProcessing = false;
        });
      }
    });
  }

  Future<void> _openAddItemSheet() async {
    final products = _loadedProducts ?? [];
    if (products.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Chargement des produits en cours…')),
      );
      return;
    }
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => _AddItemSheet(
        products: products,
        onAdd: (product) {
          Navigator.pop(ctx);
          _addProduct(product);
        },
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    if (_effectiveStatus == OrderStatus.preparing) {
      _loadedProducts =
          ref.watch(shopProductsProvider(widget.order.shopId)).valueOrNull;
      _allProducts =
          ref.watch(allShopProductsProvider(widget.order.shopId)).valueOrNull;
    }
    if (_scannerOpen) return _buildScannerScreen();
    return _buildMainScaffold();
  }

  // ── Écran scanner ─────────────────────────────────────────────────────────

  Widget _buildScannerScreen() {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const ShrinkableTitle('Scanner les articles',
            style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(LucideIcons300.x, color: Colors.white),
          onPressed: () => setState(() {
            _scannerOpen = false;
            _isProcessing = false;
            _lastScanResult = null;
          }),
        ),
      ),
      body: Stack(
        children: [
          // Même moteur que l'ajout de produit (html5-qrcode), en continu.
          Positioned.fill(
            child: WebBarcodeScanner(
              continuous: true,
              onDetect: _onBarcodeDetected,
            ),
          ),

          // Cadre de scan
          Center(
            child: Container(
              width: 280,
              height: 180,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 2.5),
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),

          // Bandeau résultat
          if (_lastScanResult != null)
            Positioned(
              top: 80,
              left: 20,
              right: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    vertical: 14, horizontal: 16),
                decoration: BoxDecoration(
                  color: _lastScanColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _lastScanResult!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                      fontSize: 16),
                ),
              ),
            ),

          // Instruction
          Positioned(
            bottom: 60,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(
                  vertical: 12, horizontal: 16),
              decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(12)),
              child: const Text(
                'Scannez les codes-barres des articles à préparer',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Écran principal ───────────────────────────────────────────────────────

  Widget _buildMainScaffold() {
    final order = widget.order;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final isPreparing = _effectiveStatus == OrderStatus.preparing;

    return Scaffold(
      appBar: AppBar(
        title: ShrinkableTitle(
            'Commande #${order.id.substring(0, 8).toUpperCase()}'),
        actions: [
          if (isPreparing)
            IconButton(
              icon: const Icon(LucideIcons300.circlePlus),
              tooltip: 'Ajouter un article',
              onPressed: _openAddItemSheet,
            ),
          if (_effectiveStatus == OrderStatus.ready)
            IconButton(
              icon: const Icon(LucideIcons300.printer),
              tooltip: 'Imprimer le ticket',
              onPressed: _printReceipt,
            ),
          if (_effectiveStatus != OrderStatus.completed &&
              _effectiveStatus != OrderStatus.cancelled)
            TextButton(
              onPressed: _loading
                  ? null
                  : () => _confirm(
                        'Annuler cette commande ?',
                        () => _changeStatus(OrderStatus.cancelled),
                      ),
              child: Text('Annuler',
                  style: TextStyle(color: cs.error)),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _StatusChip(
              label: _statusLabel(_effectiveStatus),
              color: _statusColor(_effectiveStatus, cs)),
          const SizedBox(height: 16),

          // Infos client
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Client', style: tt.labelLarge),
                  const SizedBox(height: 8),
                  if (order.customerName != null)
                    _InfoRow(
                        icon: LucideIcons300.user,
                        text: order.customerName!),
                  _InfoRow(
                      icon: LucideIcons300.phone,
                      text: order.customerPhone),
                  _InfoRow(
                      icon: LucideIcons300.clock,
                      text: _formatDate(order.createdAt)),
                  if (order.pickupSlot != null)
                    _InfoRow(
                        icon: LucideIcons300.clock,
                        text: 'Retrait : ${order.pickupSlot!}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Articles
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Articles (${_items.fold(0, (s, i) => s + i.qty)})',
                          style: tt.labelLarge,
                        ),
                      ),
                      if (isPreparing)
                        FilledButton.tonalIcon(
                          onPressed: () => setState(() {
                            _scannerOpen = true;
                            _lastScanResult = null;
                            _isProcessing = false;
                          }),
                          icon: const Icon(LucideIcons300.scanLine,
                              size: 18),
                          label: const Text('Scanner'),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            minimumSize: Size.zero,
                            tapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ..._items.map((item) => isPreparing
                      ? _PrepItemRow(
                          item: item,
                          scannedQty: _scannedQty[item.productId] ?? 0,
                          onToggle: () => _toggleItemManual(item),
                          onDelete: () => _deleteItem(item),
                        )
                      : _ItemRow(
                          orderId: order.id,
                          item: item,
                        )),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isPreparing ? 'Total en cours' : 'Total estimé',
                        style: tt.bodyMedium,
                      ),
                      Text(
                        '${eur(_localTotal)}',
                        style: tt.titleMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                          color: cs.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Carte "prête" — code-barres + bouton impression
          if (_effectiveStatus == OrderStatus.ready) ...[
            Card(
              color: AppTheme.raised,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // En-tête
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(LucideIcons300.circleCheck,
                            color: AppTheme.accent, size: 26),
                        const SizedBox(width: 8),
                        const Text('Commande prête',
                            style: TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 18,
                                color: AppTheme.accent)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 12),

                    // Total
                    const Text('Total à encaisser',
                        style: TextStyle(
                            fontWeight: FontWeight.w500, fontSize: 14)),
                    const SizedBox(height: 6),
                    Text(
                      '${eur(_localTotal)}',
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.accent,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Code-barres Code128
                    bw.BarcodeWidget(
                      barcode: bw.Barcode.code128(),
                      data: _localTotal.toStringAsFixed(2),
                      width: double.infinity,
                      height: 80,
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Scannez ce code-barres à la caisse.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: AppTheme.accent),
                    ),
                    const SizedBox(height: 16),

                    // Bouton impression
                    FilledButton.icon(
                      onPressed: _printReceipt,
                      icon: const Icon(LucideIcons300.printer),
                      label: const Text('Imprimer le ticket de caisse'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        backgroundColor: AppTheme.accent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],

          const SizedBox(height: 80),
        ],
      ),
      bottomNavigationBar: (_effectiveStatus == OrderStatus.completed ||
                  _effectiveStatus == OrderStatus.cancelled)
          ? null
          : Padding(
              padding: EdgeInsets.fromLTRB(
                  16, 8, 16, MediaQuery.of(context).padding.bottom + 16),
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _buildActionButton(order),
            ),
    );
  }

  Widget _buildActionButton(Order order) {
    return switch (_effectiveStatus) {
      OrderStatus.pending => FilledButton.icon(
          onPressed: () => _changeStatus(OrderStatus.preparing),
          icon: const Icon(LucideIcons300.play),
          label: const Text('Commencer la préparation'),
          style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              backgroundColor: AppTheme.text2),
        ),
      OrderStatus.preparing => FilledButton.icon(
          onPressed: () => _confirm(
            'Marquer la commande comme prête ?\nTotal final : ${eur(_localTotal)}',
            () => _changeStatus(OrderStatus.ready),
          ),
          icon: const Icon(LucideIcons300.circleCheck),
          label: const Text('Commande prête au retrait'),
          style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              backgroundColor: AppTheme.accent),
        ),
      OrderStatus.ready => FilledButton.icon(
          onPressed: () => _confirm(
            'Confirmer que le client a retiré sa commande ?',
            () => _changeStatus(OrderStatus.completed),
          ),
          icon: const Icon(LucideIcons300.shoppingBag),
          label: const Text('Confirmer le retrait'),
          style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52)),
        ),
      _ => const SizedBox.shrink(),
    };
  }

  // ── Impression ticket de caisse ───────────────────────────────────────────

  Future<void> _printReceipt() async {
    final order = widget.order;
    final doc = pw.Document();

    doc.addPage(
      pw.Page(
        pageFormat: const PdfPageFormat(
          80 * PdfPageFormat.mm,
          double.infinity,
          marginAll: 6 * PdfPageFormat.mm,
        ),
        build: (ctx) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            // En-tête
            pw.Center(
              child: pw.Text(AppInfo.appName,
                  style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold, fontSize: 16)),
            ),
            pw.SizedBox(height: 4),
            pw.Center(child: pw.Text('Ticket de caisse')),
            pw.SizedBox(height: 8),
            pw.Divider(),
            pw.SizedBox(height: 4),

            // Infos client
            if (order.customerName != null)
              pw.Text('Client : ${order.customerName}'),
            pw.Text('Tél    : ${order.customerPhone}'),
            pw.Text('Date   : ${_formatReceiptDate(order.createdAt)}'),
            if (order.pickupSlot != null)
              pw.Text('Retrait: ${order.pickupSlot}'),
            pw.SizedBox(height: 8),
            pw.Divider(),
            pw.SizedBox(height: 4),

            // Articles
            pw.Text('Articles : ',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 4),
            ..._items.map((item) => pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 4),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Expanded(
                          child: pw.Text(
                              '${item.name}  ×${item.qty}')),
                      pw.Text(
                          '${eur(item.effectiveAmount)}'),
                    ],
                  ),
                )),
            pw.SizedBox(height: 4),
            pw.Divider(),
            pw.SizedBox(height: 6),

            // Total
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('TOTAL',
                    style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold, fontSize: 14)),
                pw.Text('${eur(_localTotal)}',
                    style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold, fontSize: 14)),
              ],
            ),
            pw.SizedBox(height: 20),

            // Code-barres Code128
            pw.Center(
              child: pw.BarcodeWidget(
                barcode: pw.Barcode.code128(),
                data: _localTotal.toStringAsFixed(2),
                width: 220,
                height: 70,
                drawText: true,
                textPadding: 4,
              ),
            ),
            pw.SizedBox(height: 16),
            pw.Center(
                child: pw.Text('Règlement à la remise de la commande.',
                    style: const pw.TextStyle(fontSize: 10))),
            pw.Center(
                child: pw.Text('Merci de votre confiance !',
                    style: const pw.TextStyle(fontSize: 10))),
          ],
        ),
      ),
    );

    await Printing.layoutPdf(
        onLayout: (_) async => doc.save());
  }

  String _formatReceiptDate(DateTime dt) {
    const months = [
      'jan', 'fév', 'mar', 'avr', 'mai', 'juin',
      'juil', 'août', 'sep', 'oct', 'nov', 'déc'
    ];
    return '${dt.day.toString().padLeft(2, '0')} '
        '${months[dt.month - 1]} ${dt.year}  '
        '${dt.hour.toString().padLeft(2, '0')}h'
        '${dt.minute.toString().padLeft(2, '0')}';
  }

  String _formatDate(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return "À l'instant";
    if (diff.inMinutes < 60) return 'Il y a ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'Il y a ${diff.inHours} h';
    return 'Il y a ${diff.inDays} j';
  }
}

// ---------------------------------------------------------------------------
// Article en mode préparation — indicateur scan coloré + suppression
// ---------------------------------------------------------------------------

class _PrepItemRow extends StatelessWidget {
  const _PrepItemRow({
    required this.item,
    required this.scannedQty,
    required this.onToggle,
    required this.onDelete,
  });

  final OrderItem item;
  final int scannedQty;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isComplete = scannedQty >= item.qty;
    final isPartial = scannedQty > 0 && scannedQty < item.qty;

    final Color iconColor;
    final IconData icon;
    if (isComplete) {
      iconColor = AppTheme.accent;
      icon = LucideIcons300.circleCheck;
    } else if (isPartial) {
      iconColor = AppTheme.text;
      icon = LucideIcons300.clock;
    } else {
      iconColor = cs.onSurface.withValues(alpha: 0.3);
      icon = LucideIcons300.circle;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          // Icône statut (tap = validation manuelle)
          GestureDetector(
            onTap: onToggle,
            child: SizedBox(
              width: 40,
              height: 40,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(icon, color: iconColor, size: 26),
                  if (isPartial)
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 4, vertical: 1),
                        decoration: BoxDecoration(
                            color: AppTheme.text,
                            borderRadius: BorderRadius.circular(8)),
                        child: Text(
                          '$scannedQty/${item.qty}',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w500),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                    color: isComplete ? AppTheme.accent : null,
                    decoration: isComplete
                        ? TextDecoration.lineThrough
                        : null,
                    decorationColor: AppTheme.accent,
                  ),
                ),
                Text(
                  isPartial
                      ? '$scannedQty/${item.qty} scannés — ${eur(item.price)}/u'
                      : '${item.qty} × ${eur(item.price)}',
                  style: TextStyle(
                    fontSize: 11,
                    color: isPartial
                        ? AppTheme.text
                        : cs.onSurface.withValues(alpha: 0.55),
                  ),
                ),
              ],
            ),
          ),

          Text(
            '${eur(item.effectiveAmount)}',
            style: TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 13,
              color: isComplete ? AppTheme.accent : null,
            ),
          ),
          const SizedBox(width: 4),

          IconButton(
            icon: Icon(LucideIcons300.trash2,
                size: 18, color: cs.error.withValues(alpha: 0.7)),
            onPressed: onDelete,
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Article en lecture seule (statuts hors "preparing")
// ---------------------------------------------------------------------------

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.orderId, required this.item});
  final String orderId;
  final OrderItem item;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Icon(
              item.scanned
                  ? LucideIcons300.circleCheck
                  : LucideIcons300.circle,
              size: 20,
              color: item.scanned
                  ? AppTheme.accent
                  : cs.onSurface.withValues(alpha: 0.4),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name,
                    style: const TextStyle(fontWeight: FontWeight.w500)),
                Text(
                  '${item.qty} × ${eur(item.price)}',
                  style: TextStyle(
                      fontSize: 12,
                      color: cs.onSurface.withValues(alpha: 0.6)),
                ),
              ],
            ),
          ),
          Text(
            '${eur(item.effectiveAmount)}',
            style: const TextStyle(
                fontWeight: FontWeight.w500, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Bottom sheet — ajouter un article à la commande
// ---------------------------------------------------------------------------

class _AddItemSheet extends StatefulWidget {
  const _AddItemSheet({required this.products, required this.onAdd});
  final List<Product> products;
  final ValueChanged<Product> onAdd;

  @override
  State<_AddItemSheet> createState() => _AddItemSheetState();
}

class _AddItemSheetState extends State<_AddItemSheet> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final filtered = widget.products
        .where(
            (p) => p.name.toLowerCase().contains(_search.toLowerCase()))
        .toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      expand: false,
      builder: (ctx, ctrl) => Padding(
        padding: EdgeInsets.fromLTRB(
            16, 12, 16, MediaQuery.of(context).padding.bottom + 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: cs.onSurface.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 12),
            Text('Ajouter un article',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w500),
                textAlign: TextAlign.center),
            const SizedBox(height: 12),
            TextField(
              decoration: const InputDecoration(
                hintText: 'Rechercher un produit…',
                prefixIcon: Icon(LucideIcons300.search),
                isDense: true,
              ),
              onChanged: (v) => setState(() => _search = v),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.separated(
                controller: ctrl,
                itemCount: filtered.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (ctx2, i) {
                  final p = filtered[i];
                  return ListTile(
                    leading: p.imageUrl != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(p.imageUrl!,
                                width: 48,
                                height: 48,
                                fit: BoxFit.cover))
                        : Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                                color: cs.surfaceContainerHighest,
                                borderRadius:
                                    BorderRadius.circular(8)),
                            child: Icon(LucideIcons300.image,
                                color: cs.onSurface
                                    .withValues(alpha: 0.3))),
                    title: Text(p.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.w500)),
                    subtitle: Text('${eur(p.price)}'),
                    trailing: IconButton(
                      icon: Icon(LucideIcons300.circlePlus,
                          color: cs.primary),
                      onPressed: () => widget.onAdd(p),
                    ),
                    onTap: () => widget.onAdd(p),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Widgets communs
// ---------------------------------------------------------------------------

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Text(label,
            style: TextStyle(
                color: color,
                fontWeight: FontWeight.w500,
                fontSize: 14)),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Icon(icon,
              size: 16,
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.6)),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
