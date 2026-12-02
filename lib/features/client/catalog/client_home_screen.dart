import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/fcm.dart';
import '../../../core/widgets/install_app_banner.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/pickup_ticket.dart';
import '../../../data/models/models.dart';
import '../../../data/repositories/order_repository.dart';
import '../../../data/repositories/shop_repository.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../campaign/campaign_providers.dart';
import 'weekly_slot_picker.dart';
import '../../../core/constants/app_info.dart';

/// Écran d'accueil client : liste de tous les magasins.
///
/// Affiche nom, adresse et téléphone. Pas de géoloc ni de QR code —
/// le client choisit simplement son magasin dans la liste.
class ClientHomeScreen extends ConsumerStatefulWidget {
  const ClientHomeScreen({super.key});

  @override
  ConsumerState<ClientHomeScreen> createState() => _ClientHomeScreenState();
}

class _ClientHomeScreenState extends ConsumerState<ClientHomeScreen> {
  // Compte pour lequel les notifications sont enregistrées. Un changement de
  // compte (déconnexion puis connexion à un autre compte, écran resté ouvert)
  // relance l'enregistrement : la déconnexion supprime le token du navigateur,
  // il faut donc en créer un nouveau pour le compte suivant.
  String? _notifUid;
  StreamSubscription<String>? _tokenRefreshSub;
  StreamSubscription<RemoteMessage>? _onMessageSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _initClientNotifications(),
    );
  }

  @override
  void dispose() {
    _tokenRefreshSub?.cancel();
    _onMessageSub?.cancel();
    super.dispose();
  }

  /// Demande la permission de notification et enregistre le token FCM du
  /// client pour recevoir l'alerte « commande prête ». Sans effet tant que
  /// l'utilisateur navigue en invité (rappelé automatiquement à chaque
  /// changement de compte via le ref.listen dans build()).
  Future<void> _initClientNotifications() async {
    final authState = ref.read(authStateProvider).valueOrNull;
    if (authState is! Authenticated) {
      _notifUid = null;
      return;
    }
    final uid = authState.user.uid;
    if (_notifUid == uid) return;
    _notifUid = uid;
    try {
      await FirebaseMessaging.instance.requestPermission(
        alert: true,
        sound: true,
        badge: true,
      );

      final token = await FirebaseMessaging.instance.getToken(
        vapidKey: kFcmVapidKey,
      );
      if (token == null) return;

      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'fcmTokens': FieldValue.arrayUnion([token]),
      });

      // Rattaché au compte connecté AU MOMENT du renouvellement.
      _tokenRefreshSub ??= FirebaseMessaging.instance.onTokenRefresh.listen((
        newToken,
      ) {
        final current = ref.read(currentUidProvider);
        if (current == null) return;
        FirebaseFirestore.instance.collection('users').doc(current).update({
          'fcmTokens': FieldValue.arrayUnion([newToken]),
        }).ignore();
      });

      // App au premier plan : la notif système ne s'affiche pas, on montre
      // un bandeau « commande prête » avec un bouton pour ouvrir le récap.
      _onMessageSub ??= FirebaseMessaging.onMessage.listen((message) {
        if (!mounted) return;
        final data = message.data;
        final orderId = data['orderId'];
        final campaignId = data['campaignId'];
        // Messages data-only (voir Cloud Functions) : le titre est dans data.
        final text =
            data['title'] ?? message.notification?.title ?? AppInfo.appName;

        // Cible du bouton « Voir » selon le type de notification.
        String? target;
        if (data['type'] == 'order_ready' && orderId != null) {
          target = '/order/$orderId';
        } else if (data['type'] == 'campaign' && campaignId != null) {
          target = '/campaign/$campaignId';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(text),
            duration: const Duration(seconds: 8),
            action: target != null
                ? SnackBarAction(
                    label: 'Voir',
                    onPressed: () => context.push(target!),
                  )
                : null,
          ),
        );
      });
    } catch (_) {
      // Notifications indisponibles (permission refusée, navigateur non
      // compatible…) → on n'empêche surtout pas l'usage de l'app.
    }
  }

  @override
  Widget build(BuildContext context) {
    // Connexion en cours de session (sautée en navigation invité),
    // déconnexion ou changement de compte : on (ré)enregistre les
    // notifications pour le compte désormais connecté.
    ref.listen<String?>(currentUidProvider, (_, _) {
      _initClientNotifications();
    });

    final shopsAsync = ref.watch(allShopsProvider);
    final authState = ref.watch(authStateProvider).valueOrNull;
    final isAdmin = authState is Authenticated && authState.user.isAdmin;
    final isSuperAdmin =
        authState is Authenticated && authState.user.isSuperAdmin;
    final unreadCampaigns = ref.watch(unreadCampaignsCountProvider);

    return Scaffold(
      floatingActionButton: const InstallAppButton(),
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: 20),
          child: Image.asset(
            AppInfo.logoAsset,
            height: 32,
            fit: BoxFit.contain,
            alignment: Alignment.centerLeft,
          ),
        ),
        leadingWidth: 120,
        actions: [
          if (isSuperAdmin)
            IconButton(
              tooltip: 'Super admin',
              icon: const Icon(LucideIcons300.shield),
              onPressed: () => context.push('/admin/super'),
            ),
          if (isAdmin)
            IconButton(
              tooltip: 'Campagne de notification',
              icon: const Icon(LucideIcons300.megaphone),
              onPressed: () => context.push('/admin/campaign'),
            ),
          // Cloche promotions avec compteur de non-consultées
          IconButton(
            tooltip: 'Promotions',
            icon: Badge.count(
              count: unreadCampaigns,
              isLabelVisible: unreadCampaigns > 0,
              backgroundColor: AppTheme.text,
              textColor: AppTheme.card,
              child: const Icon(LucideIcons300.bell),
            ),
            onPressed: () {
              markCampaignsSeen(ref);
              context.push('/campaigns');
            },
          ),
          IconButton(
            tooltip: 'Mon compte',
            icon: const Icon(LucideIcons300.user),
            onPressed: () => context.push('/account'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
            children: [
              const Text(
                'Nos magasins',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 6),
              const Text(
                'Choisissez où retirer vos courses',
                style: TextStyle(fontSize: 15, color: AppTheme.text2),
              ),
              const SizedBox(height: 24),
              ..._buildShopList(shopsAsync, isSuperAdmin),
              const SizedBox(height: 40),
              const _HowItWorks(),
            ],
          ),
          // Cadre d'installation qui descend par-dessus l'accueil (masqué si
          // l'app est déjà installée ou si le navigateur ne le permet pas).
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: InstallAppBanner(),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildShopList(
    AsyncValue<List<Shop>> shopsAsync,
    bool isSuperAdmin,
  ) {
    return shopsAsync.when(
      loading: () => const [
        Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: CircularProgressIndicator()),
        ),
      ],
      error: (e, stack) => [_ErrorView(message: e.toString())],
      data: (allShops) {
        // Les magasins bloqués par l'administration sont invisibles pour
        // les clients ; le super admin continue de les voir (marqués).
        final shops = isSuperAdmin
            ? allShops
            : allShops.where((s) => !s.blockedByAdmin).toList();
        if (shops.isEmpty) return const [_EmptyView()];
        return [
          for (final shop in shops)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _ShopCard(shop: shop),
            ),
        ];
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Carte d'un magasin
// ---------------------------------------------------------------------------

class _ShopCard extends ConsumerWidget {
  const _ShopCard({required this.shop});
  final Shop shop;

  /// Ouvre le composeur téléphonique avec le numéro du magasin.
  Future<void> _callShop(BuildContext context) async {
    if (shop.phone == null) return;
    final uri = Uri(scheme: 'tel', path: shop.phone);
    if (!await launchUrl(uri)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible d\'ouvrir le téléphone')),
        );
      }
    }
  }

  /// « Lun 23/11 09h00 » → « lun 23/11, 9h00 ».
  static String _nextLabel(String slot) {
    final parts = slot.split(' ');
    final time = parts[2].startsWith('0') ? parts[2].substring(1) : parts[2];
    return '${parts[0].toLowerCase()} ${parts[1]}, $time';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unavailable = shop.blockedByAdmin || !shop.isOpen;
    final schedule = ref.watch(shopWeeklyScheduleProvider(shop.id)).valueOrNull;
    final bookings = ref.watch(slotBookingsProvider(shop.id)).valueOrNull;
    final next = schedule == null || bookings == null || unavailable
        ? null
        : firstAvailableSlot(schedule, bookings);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/shop/${shop.id}', extra: shop.name),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppTheme.raised,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(LucideIcons300.mapPin),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shop.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      '${shop.address.street}, ${shop.address.postalCode} ${shop.address.city}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppTheme.text2,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const DashedLine(),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(LucideIcons300.clock, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            unavailable
                                ? (shop.blockedByAdmin
                                      ? 'Bloqué par l\'administration'
                                      : 'Commandes indisponibles pour le moment')
                                : next == null
                                ? 'Aucun créneau libre cette semaine'
                                : 'Retrait dès ${_nextLabel(next)}',
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppTheme.text2,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (shop.phone != null)
                IconButton(
                  icon: const Icon(LucideIcons300.phone),
                  tooltip: 'Appeler ${shop.phone}',
                  onPressed: () => _callShop(context),
                )
              else
                const Padding(
                  padding: EdgeInsets.only(top: 10),
                  child: Icon(
                    LucideIcons300.chevronRight,
                    color: AppTheme.muted,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Comment ça marche
// ---------------------------------------------------------------------------

class _HowItWorks extends StatelessWidget {
  const _HowItWorks();

  static const _steps = [
    ('Remplissez votre panier', 'Parmi les rayons du magasin'),
    ('Réservez un créneau', 'Le jour et l\'heure de votre retrait'),
    ('Passez récupérer vos courses', 'Elles vous attendent, prêtes'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Comment ça marche',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppTheme.muted,
          ),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < _steps.length; i++)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              border: i < _steps.length - 1
                  ? const Border(bottom: BorderSide(color: AppTheme.line))
                  : null,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 28,
                  child: Text(
                    '${i + 1}',
                    style: AppTheme.mono(fontSize: 13, color: AppTheme.muted),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _steps[i].$1,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                      Text(
                        _steps[i].$2,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppTheme.text2,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Widgets utilitaires
// ---------------------------------------------------------------------------

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 24),
    child: Text(
      'Aucun magasin disponible pour le moment',
      style: TextStyle(color: AppTheme.text2),
    ),
  );
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          const Icon(LucideIcons300.wifiOff, color: AppTheme.muted),
          const SizedBox(height: 12),
          const Text(
            'Impossible de charger les magasins',
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          // Affiche l'erreur exacte pour le diagnostic
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.error,
            ),
          ),
        ],
      ),
    );
  }
}
