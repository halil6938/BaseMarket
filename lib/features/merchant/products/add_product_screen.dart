import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';

import '../../../core/constants/product_categories.dart';
import '../../../core/widgets/category_icon.dart';
import '../../../core/widgets/shrinkable_title.dart';
import '../../../core/widgets/web_barcode_scanner.dart';
import '../../../data/models/models.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../data/services/open_food_facts_service.dart';
import '../../client/catalog/shop_catalog_screen.dart' show RayonTile;

/// Écran d'ajout OU de modification d'un produit.
///
/// Flux création :
///   1. [_Step.category]  → choix de catégorie
///   2. [_Step.scan]      → scan QR/EAN via caméra (html5-qrcode) ou saisie manuelle
///   3. [_Step.form]      → formulaire + photo + prix
///
/// Flux édition : directement sur [_Step.form] pré-rempli.
class AddProductScreen extends ConsumerStatefulWidget {
  const AddProductScreen({
    super.key,
    required this.shopId,
    this.product,
  });

  final String shopId;
  final Product? product;

  @override
  ConsumerState<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends ConsumerState<AddProductScreen> {
  late _Step _step;

  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _quantityCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _bulkPriceCtrl = TextEditingController();

  Uint8List? _imageBytes;
  String? _offImageUrl;
  String? _existingImageUrl;
  String? _ean;
  String? _category;
  bool _saving = false;
  bool _scanning = false;
  String? _errorMsg;

  final _offService = OpenFoodFactsService();

  bool get _isEditing => widget.product != null;
  ProductCategory? get _selectedCategory => categoryFromKey(_category);

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final p = widget.product!;
      _nameCtrl.text = p.name;
      _quantityCtrl.text = p.description ?? '';
      _priceCtrl.text = p.price.toStringAsFixed(2);
      if (p.bulkPrice != null) {
        _bulkPriceCtrl.text = p.bulkPrice!.toStringAsFixed(2);
      }
      _ean = p.ean;
      _category = p.category;
      _existingImageUrl = p.imageUrl;
      _step = _Step.form;
    } else {
      _step = _Step.category;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _quantityCtrl.dispose();
    _priceCtrl.dispose();
    _bulkPriceCtrl.dispose();
    super.dispose();
  }

  // ── Sélection catégorie ───────────────────────────────────────────────────

  void _onCategorySelected(ProductCategory cat) {
    setState(() {
      _category = cat.key;
      _step = cat.noScanRequired ? _Step.form : _Step.scan;
    });
  }

  // ── Détection code-barres (scan ou manuel) ────────────────────────────────

  Future<void> _onCodeDetected(String code) async {
    if (_scanning) return;
    setState(() => _scanning = true);
    _ean = code;

    final result = await _offService.lookup(code);
    if (result != null) {
      _nameCtrl.text = result.name;
      _quantityCtrl.text = result.quantity ?? '';
      _offImageUrl = result.imageUrl;
    }

    if (mounted) {
      setState(() {
        _step = _Step.form;
        _scanning = false;
      });
    }
  }

  void _showManualEanDialog() {
    final ctrl = TextEditingController();
    showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Saisir le code-barres'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Code EAN (ex: 3017620422003)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Valider'),
          ),
        ],
      ),
    ).then((code) {
      if (code != null && code.isNotEmpty) _onCodeDetected(code);
    });
  }

  // ── Photo ─────────────────────────────────────────────────────────────────

  /// Propose le choix entre appareil photo et galerie, puis charge l'image.
  Future<void> _takePhoto() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(ctx)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(LucideIcons300.camera),
              title: const Text('Prendre une photo'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(LucideIcons300.images),
              title: const Text('Choisir dans la galerie'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (source == null) return;

    final xfile = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 85,
    );
    if (xfile != null) {
      final bytes = await xfile.readAsBytes();
      setState(() {
        _imageBytes = bytes;
        _existingImageUrl = null;
      });
    }
  }

  // ── Sauvegarde ────────────────────────────────────────────────────────────

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _errorMsg = null;
    });

    try {
      final price = double.parse(_priceCtrl.text.replaceAll(',', '.'));
      final bulkText = _bulkPriceCtrl.text.trim();
      final bulkPrice = (_selectedCategory?.supportsBulkPrice ?? false) &&
              bulkText.isNotEmpty
          ? double.parse(bulkText.replaceAll(',', '.'))
          : null;
      final repo = ref.read(productRepositoryProvider);

      if (_isEditing) {
        await repo.updateProduct(
          product: widget.product!,
          name: _nameCtrl.text.trim(),
          price: price,
          bulkPrice: bulkPrice,
          description: _quantityCtrl.text.trim().isNotEmpty
              ? _quantityCtrl.text.trim()
              : null,
          category: _category,
          imageBytes: _imageBytes,
          existingImageUrl: _existingImageUrl,
        );
      } else {
        await repo.createProduct(
          shopId: widget.shopId,
          name: _nameCtrl.text.trim(),
          price: price,
          bulkPrice: bulkPrice,
          description: _quantityCtrl.text.trim().isNotEmpty
              ? _quantityCtrl.text.trim()
              : null,
          category: _category,
          ean: _ean,
          imageBytes: _imageBytes,
          offImageUrl: _imageBytes == null ? _offImageUrl : null,
        );
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      setState(() {
        _saving = false;
        _errorMsg = e.toString();
      });
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: ShrinkableTitle(
            _isEditing ? 'Modifier le produit' : 'Ajouter un produit'),
        actions: [
          if (_step == _Step.scan && !_isEditing)
            TextButton(
              onPressed: () => setState(() => _step = _Step.category),
              child: const Text('Catégorie'),
            ),
        ],
      ),
      body: switch (_step) {
        _Step.category => _buildCategoryPicker(),
        _Step.scan => _buildScanner(),
        _Step.form => _buildForm(),
      },
    );
  }

  // ── Étape 1 : Choix catégorie ─────────────────────────────────────────────

  Widget _buildCategoryPicker() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Choisissez une catégorie',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 800),
                child: GridView.extent(
                  maxCrossAxisExtent: 160,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.66,
                  children: kProductCategories
                      .where((c) => c.key != 'promotions')
                      .map((cat) => RayonTile(
                            category: cat,
                            onTap: () => _onCategorySelected(cat),
                          ))
                      .toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Étape 2 : Scanner ─────────────────────────────────────────────────────

  Widget _buildScanner() {
    return Stack(
      children: [
        // Scanner html5-qrcode (ZXing JS) — fonctionne sur tous les navigateurs
        WebBarcodeScanner(onDetect: _onCodeDetected),

        // Instruction
        Positioned(
          bottom: 130,
          left: 0,
          right: 0,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 32),
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'Scannez le code QR ou code-barres du produit',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 15),
            ),
          ),
        ),

        // Bouton saisie manuelle
        Positioned(
          bottom: 60,
          left: 0,
          right: 0,
          child: Center(
            child: TextButton.icon(
              onPressed: _showManualEanDialog,
              icon: const Icon(LucideIcons300.keyboard, color: Colors.white),
              label: const Text(
                'Saisir le code manuellement',
                style: TextStyle(color: Colors.white),
              ),
              style: TextButton.styleFrom(
                backgroundColor: Colors.black45,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
            ),
          ),
        ),

        // Passer le scan
        Positioned(
          bottom: 12,
          left: 0,
          right: 0,
          child: Center(
            child: TextButton(
              onPressed: () => setState(() => _step = _Step.form),
              child: const Text(
                'Passer le scan',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ),
          ),
        ),

        if (_scanning)
          const Center(child: CircularProgressIndicator(color: Colors.white)),
      ],
    );
  }

  // ── Étape 3 : Formulaire ──────────────────────────────────────────────────

  Widget _buildForm() {
    final cs = Theme.of(context).colorScheme;
    final cat = _selectedCategory;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (cat != null)
              GestureDetector(
                onTap: _isEditing
                    ? () => setState(() => _step = _Step.category)
                    : null,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: cs.secondaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CategoryIcon(category: cat, size: 22),
                      const SizedBox(width: 8),
                      Text(
                        cat.label,
                        style: TextStyle(
                          color: cs.onSecondaryContainer,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (_isEditing) ...[
                        const Spacer(),
                        Icon(LucideIcons300.pencil,
                            size: 16, color: cs.onSecondaryContainer),
                      ],
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 16),

            _PhotoPicker(
              imageBytes: _imageBytes,
              existingImageUrl: _existingImageUrl,
              fallbackUrl: _offImageUrl,
              onTap: _takePhoto,
            ),

            const SizedBox(height: 20),

            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Nom du produit *',
                prefixIcon: Icon(LucideIcons300.tag),
              ),
              textCapitalization: TextCapitalization.sentences,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Champ obligatoire' : null,
            ),
            const SizedBox(height: 14),

            TextFormField(
              controller: _quantityCtrl,
              decoration: const InputDecoration(
                labelText: 'Quantité / poids (ex : 250 g)',
                prefixIcon: Icon(LucideIcons300.scale),
              ),
            ),
            const SizedBox(height: 14),

            TextFormField(
              controller: _priceCtrl,
              decoration: InputDecoration(
                labelText:
                    (cat?.soldByWeight ?? false) ? 'Prix au kilo *' : 'Prix *',
                helperText: (cat?.soldByWeight ?? false)
                    ? 'Le client choisira son poids par palier de 250 g.'
                    : null,
                prefixIcon: const Icon(LucideIcons300.euro),
                suffixText: (cat?.soldByWeight ?? false) ? '€/kg' : '€',
              ),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Champ obligatoire';
                final p = double.tryParse(v.replaceAll(',', '.'));
                if (p == null || p <= 0) return 'Prix invalide';
                return null;
              },
            ),

            if (cat?.supportsBulkPrice ?? false) ...[
              const SizedBox(height: 14),
              TextFormField(
                controller: _bulkPriceCtrl,
                decoration: const InputDecoration(
                  labelText: 'Prix au kilo dès 2 kg (optionnel)',
                  helperText:
                      'Prix promotionnel appliqué automatiquement quand le '
                      'client sélectionne 2 kg ou plus.',
                  helperMaxLines: 2,
                  prefixIcon: Icon(LucideIcons300.tag),
                  suffixText: '€/kg',
                ),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return null; // optionnel
                  final p = double.tryParse(v.replaceAll(',', '.'));
                  if (p == null || p <= 0) return 'Prix invalide';
                  final base =
                      double.tryParse(_priceCtrl.text.replaceAll(',', '.'));
                  if (base != null && p >= base) {
                    return 'Doit être inférieur au prix normal';
                  }
                  return null;
                },
              ),
            ],

            if (_errorMsg != null) ...[
              const SizedBox(height: 12),
              Text(
                _errorMsg!,
                style: TextStyle(color: cs.error, fontSize: 13),
                textAlign: TextAlign.center,
              ),
            ],

            const SizedBox(height: 28),

            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(LucideIcons300.check),
              label: Text(_saving
                  ? 'Enregistrement…'
                  : _isEditing
                      ? 'Enregistrer les modifications'
                      : 'Enregistrer le produit'),
              style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16)),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Étapes ────────────────────────────────────────────────────────────────────

enum _Step { category, scan, form }

// ── Tuile catégorie ───────────────────────────────────────────────────────────

// ── Widget photo ──────────────────────────────────────────────────────────────

class _PhotoPicker extends StatelessWidget {
  const _PhotoPicker({
    required this.imageBytes,
    required this.existingImageUrl,
    required this.fallbackUrl,
    required this.onTap,
  });

  final Uint8List? imageBytes;
  final String? existingImageUrl;
  final String? fallbackUrl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    Widget content;
    if (imageBytes != null) {
      content = Image.memory(imageBytes!, fit: BoxFit.cover);
    } else if (existingImageUrl != null) {
      content = Stack(fit: StackFit.expand, children: [
        Image.network(existingImageUrl!, fit: BoxFit.cover),
        Positioned(
          bottom: 8,
          right: 8,
          child: _overlay('Appuyez pour changer'),
        ),
      ]);
    } else if (fallbackUrl != null) {
      content = Stack(fit: StackFit.expand, children: [
        Image.network(fallbackUrl!, fit: BoxFit.cover),
        Positioned(
          bottom: 8,
          right: 8,
          child: _overlay('Photo Open Food Facts\nAppuyez pour remplacer'),
        ),
      ]);
    } else {
      content = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(LucideIcons300.imagePlus,
              size: 48, color: cs.onSurface.withValues(alpha: 0.4)),
          const SizedBox(height: 8),
          Text('Ajouter une photo',
              style: TextStyle(color: cs.onSurface.withValues(alpha: 0.6))),
        ],
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 180,
        decoration: BoxDecoration(
          color: cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: cs.outline.withValues(alpha: 0.4)),
        ),
        clipBehavior: Clip.antiAlias,
        child: content,
      ),
    );
  }

  Widget _overlay(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
            color: Colors.black54, borderRadius: BorderRadius.circular(8)),
        child: Text(text,
            style: const TextStyle(color: Colors.white, fontSize: 11),
            textAlign: TextAlign.center),
      );
}
