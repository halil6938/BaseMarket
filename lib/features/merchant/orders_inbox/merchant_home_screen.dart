import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/fcm.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/widgets/shrinkable_title.dart';
import '../../../data/models/models.dart';
import '../../../data/repositories/order_repository.dart';
import '../../../data/repositories/shop_repository.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../features/auth/widgets/sign_out_dialog.dart';
import '../products/add_product_screen.dart';
import '../products/merchant_products_screen.dart';
import '../summary/merchant_summary_screen.dart';
import '../shop_settings/shop_settings_screen.dart';
import 'merchant_orders_screen.dart';
import '../../../core/theme/app_theme.dart';

/// Écran principal commerçant avec deux onglets : Commandes et Produits.
class MerchantHomeScreen extends ConsumerStatefulWidget {
  const MerchantHomeScreen({super.key});

  @override
  ConsumerState<MerchantHomeScreen> createState() =>
      _MerchantHomeScreenState();
}

class _MerchantHomeScreenState extends ConsumerState<MerchantHomeScreen> {
  int _selectedIndex = 0;

  /// IDs des commandes `pending` déjà vues (évite de ré-alerter à chaque rebuild).
  final Set<String> _seenPendingIds = {};

  /// Timer qui répète le son toutes les 60 secondes.
  Timer? _alertTimer;

  StreamSubscription<String>? _tokenRefreshSub;

  @override
  void initState() {
    super.initState();
    // Permissions + enregistrement token FCM après le premier frame
    WidgetsBinding.instance.addPostFrameCallback((_) => _initNotifications());
  }

  Future<void> _initNotifications() async {
    try {
      // Permission Notification API (navigateur)
      await NotificationService.requestPermission();

      // Permission FCM Web Push
      await FirebaseMessaging.instance.requestPermission(
        alert: true,
        sound: true,
        badge: true,
      );

      // Sur web, `getToken()` exige la clé VAPID (Firebase Console → Project
      // Settings → Cloud Messaging → Web Push certificates).
      final authState = ref.read(authStateProvider).valueOrNull;
      if (authState is! Authenticated) return;
      final uid = authState.user.uid;

      final token =
          await FirebaseMessaging.instance.getToken(vapidKey: kFcmVapidKey);
      if (token == null || !mounted) return;

      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .update({'fcmTokens': FieldValue.arrayUnion([token])});

      // Token renouvelé par Firebase : rattaché au compte connecté à ce
      // moment-là (et plus au compte capturé à l'ouverture de l'écran).
      _tokenRefreshSub ??=
          FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
        final current = ref.read(currentUidProvider);
        if (current == null) return;
        FirebaseFirestore.instance
            .collection('users')
            .doc(current)
            .update({'fcmTokens': FieldValue.arrayUnion([newToken])})
            .ignore();
      });
    } catch (_) {
      // Notifications indisponibles (permission refusée, navigateur non
      // compatible…) : l'espace commerçant reste utilisable.
    }
  }

  @override
  void dispose() {
    _alertTimer?.cancel();
    _tokenRefreshSub?.cancel();
    super.dispose();
  }

  // ── Gestion des alertes ──────────────────────────────────────────────────

  void _triggerAlert(int pendingCount) {
    // Son immédiat
    NotificationService.showNewOrderAlert(pendingCount);

    // Si le timer tourne déjà, on ne le redémarre pas (il continue à sonner)
    _alertTimer ??= Timer.periodic(const Duration(minutes: 1), (_) {
      final shopId = _currentShopId;
      if (shopId == null) {
        _stopAlert();
        return;
      }
      final orders = ref.read(activeOrdersProvider(shopId)).valueOrNull ?? [];
      final count =
          orders.where((o) => o.status == OrderStatus.pending).length;
      if (count > 0) {
        NotificationService.showNewOrderAlert(count);
      } else {
        _stopAlert();
      }
    });
  }

  void _stopAlert() {
    _alertTimer?.cancel();
    _alertTimer = null;
    _seenPendingIds.clear();
    NotificationService.cancelOrderAlert();
  }

  String? get _currentShopId {
    final auth = ref.read(authStateProvider).valueOrNull;
    return auth is Authenticated ? auth.user.ownedShopId : null;
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider).valueOrNull;
    final shopId =
        authState is Authenticated ? authState.user.ownedShopId : null;

    // ── Surveillance des nouvelles commandes ──
    // ref.listen doit être appelé de façon inconditionnelle dans build().
    // On passe '' quand shopId est null pour garder la cohérence du graphe
    // de providers (le stream vide ne déclenchera jamais d'alerte).
    ref.listen<AsyncValue<List<Order>>>(
      activeOrdersProvider(shopId ?? ''),
      (_, next) {
        if (shopId == null) return;

        next.whenData((orders) {
          final pendingIds = orders
              .where((o) => o.status == OrderStatus.pending)
              .map((o) => o.id)
              .toSet();

          final newIds = pendingIds.difference(_seenPendingIds);

          if (newIds.isNotEmpty) {
            // Nouvelles commandes détectées
            _seenPendingIds.addAll(pendingIds);
            _triggerAlert(pendingIds.length);
          } else if (pendingIds.isEmpty && _alertTimer != null) {
            // Plus aucune commande pending → arrêt de l'alerte
            _stopAlert();
          }
        });
      },
    );

    // ── Écran "sans magasin" ──
    if (shopId == null) {
      return Scaffold(
        appBar: AppBar(
          title: const ShrinkableTitle('Espace commerçant'),
          actions: [
            IconButton(
              tooltip: 'Se déconnecter',
              icon: const Icon(LucideIcons300.logOut),
              onPressed: () => confirmAndSignOut(context, ref),
            ),
          ],
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(LucideIcons300.store,
                    size: 64,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.3)),
                const SizedBox(height: 16),
                const Text(
                  'Aucun magasin associé',
                  style:
                      TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Votre compte n\'est pas encore lié à un magasin.\n'
                  'Contactez votre administrateur.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }

    final isAdmin = authState is Authenticated && authState.user.isAdmin;
    final isSuperAdmin =
        authState is Authenticated && authState.user.isSuperAdmin;

    // Badge : nb de commandes pending
    final ordersAsync = ref.watch(activeOrdersProvider(shopId));
    final pendingCount = ordersAsync.valueOrNull
            ?.where((o) => o.status == OrderStatus.pending)
            .length ??
        0;

    // Statut ouverture boutique (temps réel)
    final shopAsync = ref.watch(shopStreamProvider(shopId));
    final isOpen = shopAsync.valueOrNull?.isOpen ?? true;
    final isBlocked = shopAsync.valueOrNull?.blockedByAdmin ?? false;

    return Scaffold(
      appBar: AppBar(
        title: ShrinkableTitle(switch (_selectedIndex) {
          0 => 'Commandes',
          1 => 'Mes produits',
          _ => 'Historique',
        }),
        centerTitle: false,
        actions: [
          // ── Bouton ouverture / fermeture ──
          Tooltip(
            message: isOpen ? 'Fermer la boutique' : 'Ouvrir la boutique',
            child: GestureDetector(
              onTap: () => _toggleOpen(shopId, isOpen),
              child: Container(
                margin:
                    const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isOpen
                      ? AppTheme.accent.withValues(alpha: 0.15)
                      : Colors.red.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isOpen
                        ? AppTheme.accent.withValues(alpha: 0.5)
                        : Colors.red.withValues(alpha: 0.5),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isOpen
                          ? LucideIcons300.store
                          : LucideIcons300.store,
                      size: 16,
                      color: isOpen ? AppTheme.accent : Colors.red,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      isOpen ? 'Ouvert' : 'Fermé',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: isOpen ? AppTheme.accent : Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // ── Super admin (maintenance + blocage magasins) ──
          if (isSuperAdmin)
            IconButton(
              tooltip: 'Super admin',
              icon: Icon(LucideIcons300.shield, color: Colors.red.shade700),
              onPressed: () => context.push('/admin/super'),
            ),
          // ── Campagne de notification (compte maître) ──
          if (isAdmin)
            IconButton(
              tooltip: 'Campagne de notification',
              icon: Icon(LucideIcons300.megaphone, color: AppTheme.text),
              onPressed: () => context.push('/admin/campaign'),
            ),
          // ── Paramètres boutique ──
          IconButton(
            tooltip: 'Paramètres boutique',
            icon: const Icon(LucideIcons300.settings),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ShopSettingsScreen(shopId: shopId),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Se déconnecter',
            icon: const Icon(LucideIcons300.logOut),
            onPressed: () => confirmAndSignOut(context, ref),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Bandeau blocage administratif ──
          if (isBlocked)
            Container(
              width: double.infinity,
              color: Colors.red.shade50,
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Icon(LucideIcons300.ban, color: Colors.red.shade700, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Magasin bloqué par l\'administration',
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 13,
                            color: Colors.red.shade800,
                          ),
                        ),
                        Text(
                          'Votre boutique est invisible pour les clients et '
                          'ne reçoit plus de commandes. Contactez votre administrateur.',
                          style: TextStyle(
                              fontSize: 12, color: Colors.red.shade900),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: IndexedStack(
              index: _selectedIndex,
              children: [
                MerchantOrdersScreen(shopId: shopId),
                MerchantProductsScreen(shopId: shopId),
                MerchantSummaryScreen(shopId: shopId),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: _selectedIndex == 1
          ? FloatingActionButton.extended(
              onPressed: () => _openAddProduct(shopId),
              icon: const Icon(LucideIcons300.plus),
              label: const Text('Ajouter un produit'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) => setState(() => _selectedIndex = i),
        destinations: [
          NavigationDestination(
            icon: Badge(
              isLabelVisible: pendingCount > 0,
              label: Text('$pendingCount'),
              child: const Icon(LucideIcons300.inbox),
            ),
            selectedIcon: Badge(
              isLabelVisible: pendingCount > 0,
              label: Text('$pendingCount'),
              child: const Icon(LucideIcons300.inbox),
            ),
            label: 'Commandes',
          ),
          const NavigationDestination(
            icon: Icon(LucideIcons300.package),
            selectedIcon: Icon(LucideIcons300.package),
            label: 'Produits',
          ),
          const NavigationDestination(
            icon: Icon(LucideIcons300.history),
            selectedIcon: Icon(LucideIcons300.history),
            label: 'Historique',
          ),
        ],
      ),
    );
  }

  Future<void> _toggleOpen(String shopId, bool currentlyOpen) async {
    final action = currentlyOpen ? 'Fermer' : 'Ouvrir';
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('$action la boutique ?'),
        content: Text(currentlyOpen
            ? 'Les clients ne pourront plus passer de commande.'
            : 'La boutique sera visible et accessible aux clients.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(action)),
        ],
      ),
    );
    if (confirm == true) {
      await ref
          .read(shopRepositoryProvider)
          .setIsOpen(shopId, isOpen: !currentlyOpen);
    }
  }

  Future<void> _openAddProduct(String shopId) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddProductScreen(shopId: shopId),
      ),
    );
  }
}
