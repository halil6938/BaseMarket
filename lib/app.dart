import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/constants/app_info.dart';
import 'core/theme/app_theme.dart';
import 'data/models/models.dart';
import 'data/repositories/config_repository.dart';
import 'features/client/cart/cart_screen.dart';
import 'features/client/catalog/product_detail_screen.dart';
import 'features/admin/campaign_screen.dart';
import 'features/admin/maintenance_screen.dart';
import 'features/admin/super_admin_screen.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/auth/screens/client_auth_screen.dart';
import 'features/auth/screens/landing_screen.dart';
import 'features/auth/screens/merchant_login_screen.dart';
import 'features/client/account/client_account_screen.dart';
import 'features/client/campaign/campaign_view_screen.dart';
import 'features/client/campaign/campaigns_list_screen.dart';
import 'features/client/catalog/client_home_screen.dart';
import 'features/client/intro/client_intro_screen.dart';
import 'features/client/orders/client_order_detail_screen.dart';
import 'features/client/catalog/shop_catalog_screen.dart';
import 'features/merchant/orders_inbox/merchant_home_screen.dart';
import 'features/mode_switch/mode_controller.dart';

// ---------------------------------------------------------------------------
// RouterNotifier — créé UNE seule fois, écoute auth + mode
// ---------------------------------------------------------------------------

class _RouterNotifier extends ChangeNotifier {
  _RouterNotifier(this._ref) {
    // Écouter les changements d'auth et de mode pour déclencher une réévaluation
    _ref.listen<AsyncValue<AuthState>>(authStateProvider, (_, __) {
      notifyListeners();
    });
    _ref.listen<AppMode>(modeControllerProvider, (_, __) {
      notifyListeners();
    });
  }

  final Ref _ref;

  /// Politique de navigation :
  ///  - Côté client (accueil, catalogue, panier, promos…) : accessible SANS
  ///    connexion. Le compte n'est demandé qu'au moment de passer commande
  ///    ou d'ouvrir "Mon compte" — géré par les écrans eux-mêmes, pas ici.
  ///  - Côté commerçant (/merchant) : connexion obligatoire, comme avant.
  ///  - Admin / lien de campagne : toujours accessibles, l'écran vérifie
  ///    lui-même le rôle ou affiche un message adapté si non connecté.
  String? redirect(BuildContext context, GoRouterState state) {
    final authAsync = _ref.read(authStateProvider);

    // Pendant le chargement initial on ne redirige pas
    if (authAsync.isLoading) return null;

    final authState = authAsync.valueOrNull;
    if (authState == null) return null;

    final loc = state.matchedLocation;
    final onAuth = loc.startsWith('/auth');
    final onMerchantArea = loc.startsWith('/merchant');
    // Couvre à la fois /campaigns (fil) et /campaign/:id (lien de notif) :
    // contenu public par nature, jamais bloqué par la connexion.
    final onAdminOrCampaign =
        loc.startsWith('/admin') || loc.startsWith('/campaign');
    if (onAdminOrCampaign) return null;

    switch (authState) {
      case Unauthenticated():
        // Espace commerçant : connexion obligatoire.
        if (onMerchantArea) return '/auth/merchant';
        if (onAuth) return null; // laisse voir landing / login / signup
        // Reste de l'app : navigable librement en tant qu'invité.
        if (loc == '/' && !_ref.read(clientIntroShownProvider)) {
          return '/intro';
        }
        return null;

      case Authenticated(:final user):
        // Écran /auth atteint par un push depuis une action nécessitant une
        // connexion (commander, mon compte…) : l'écran lui-même referme la
        // pile (pop) une fois connecté — on ne force rien ici, sous peine
        // d'écraser la navigation en cours (perte du panier par ex).
        if (onAuth && loc != '/auth') return null;

        final savedMode = _ref.read(modeControllerProvider);
        final goMerchant = user.isMerchant || savedMode == AppMode.merchant;
        if (goMerchant && !onMerchantArea) return '/merchant';
        if (!goMerchant && onMerchantArea) return '/';
        // Page d'accueil de connexion inutile une fois connecté.
        if (loc == '/auth') return '/';
        // Vidéo d'ouverture client : une fois par lancement, uniquement quand
        // on arrive sur la racine (les liens profonds, ex. notif /order/:id,
        // ne sont pas interceptés).
        if (!goMerchant && loc == '/' && !_ref.read(clientIntroShownProvider)) {
          return '/intro';
        }
        return null;
    }
  }
}

// ---------------------------------------------------------------------------
// GoRouter provider — instancié une seule fois par le conteneur Riverpod
// ---------------------------------------------------------------------------

final _routerProvider = Provider<GoRouter>((ref) {
  final notifier = _RouterNotifier(ref);

  final router = GoRouter(
    // Navigation invité : l'app s'ouvre directement sur la liste des
    // magasins, sans passer par l'écran de connexion.
    initialLocation: '/',
    refreshListenable: notifier,
    redirect: notifier.redirect,
    routes: [
      // ── Auth ──────────────────────────────────────────────────────────────
      GoRoute(
        path: '/auth',
        builder: (context, state) => const LandingScreen(),
        routes: [
          GoRoute(
            path: 'client',
            builder: (context, state) => const ClientAuthScreen(),
          ),
          GoRoute(
            path: 'merchant',
            builder: (context, state) => const MerchantLoginScreen(),
          ),
        ],
      ),

      // ── Vidéo d'ouverture client ────────────────────────────────────────────
      GoRoute(
        path: '/intro',
        builder: (context, state) => const ClientIntroScreen(),
      ),

      // ── Client ────────────────────────────────────────────────────────────
      GoRoute(
        path: '/',
        builder: (context, state) => const ClientHomeScreen(),
        routes: [
          GoRoute(
            path: 'account',
            builder: (context, state) => const ClientAccountScreen(),
          ),
          GoRoute(
            path: 'order/:orderId',
            builder: (context, state) => ClientOrderDetailScreen(
              orderId: state.pathParameters['orderId']!,
            ),
          ),
          GoRoute(
            path: 'shop/:shopId',
            builder: (context, state) => ShopCatalogScreen(
              shopId: state.pathParameters['shopId']!,
              shopName: state.extra as String? ?? '',
            ),
            routes: [
              // Panier et fiche produit sont de vraies routes (et non des
              // Navigator.push) : sans cela le bouton retour du téléphone
              // les ignore et renvoie directement à la liste des magasins.
              GoRoute(
                path: 'cart',
                builder: (context, state) => CartScreen(
                  shopId: state.pathParameters['shopId']!,
                  shopName: state.extra as String? ?? '',
                ),
              ),
              GoRoute(
                path: 'product',
                builder: (context, state) {
                  final product = state.extra as Product?;
                  // URL ouverte directement / rechargée : plus de produit en
                  // mémoire, on retourne au catalogue du magasin.
                  if (product == null) {
                    return _RedirectTo(
                      '/shop/${state.pathParameters['shopId']}',
                    );
                  }
                  return ProductDetailScreen(product: product);
                },
              ),
            ],
          ),
        ],
      ),

      // ── Commerçant ────────────────────────────────────────────────────────
      GoRoute(
        path: '/merchant',
        builder: (context, state) => const MerchantHomeScreen(),
      ),

      // ── Admin (compte maître) ─────────────────────────────────────────────
      GoRoute(
        path: '/admin/campaign',
        builder: (context, state) => const CampaignScreen(),
      ),

      // ── Super admin (maintenance + blocage magasins) ──────────────────────
      GoRoute(
        path: '/admin/super',
        builder: (context, state) => const SuperAdminScreen(),
      ),

      // ── Fil des promotions (toutes les campagnes) ─────────────────────────
      GoRoute(
        path: '/campaigns',
        builder: (context, state) => const CampaignsListScreen(),
      ),

      // ── Page campagne (ouverte depuis une notification) ───────────────────
      GoRoute(
        path: '/campaign/:campaignId',
        builder: (context, state) => CampaignViewScreen(
          campaignId: state.pathParameters['campaignId']!,
        ),
      ),
    ],
  );

  // Nettoyer le router quand le provider est détruit
  ref.onDispose(router.dispose);

  return router;
});

// ---------------------------------------------------------------------------
// Redirection douce : utilisée quand une route a besoin de données passées en
// mémoire (state.extra) qui n'existent plus après un rechargement de page.
// ---------------------------------------------------------------------------

class _RedirectTo extends StatefulWidget {
  const _RedirectTo(this.location);
  final String location;

  @override
  State<_RedirectTo> createState() => _RedirectToState();
}

class _RedirectToState extends State<_RedirectTo> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.go(widget.location);
    });
  }

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}

// ---------------------------------------------------------------------------
// App widget
// ---------------------------------------------------------------------------

class ClickCollectApp extends ConsumerWidget {
  const ClickCollectApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(_routerProvider);
    final authAsync = ref.watch(authStateProvider);

    // ── Rideau de maintenance ──
    // Piloté en temps réel par le super admin (config/app). Tout le monde
    // voit la page de maintenance, sauf le super admin lui-même.
    final config = ref.watch(appConfigProvider).valueOrNull;
    final authState = authAsync.valueOrNull;
    final isSuperAdmin =
        authState is Authenticated && authState.user.isSuperAdmin;
    if ((config?.maintenance ?? false) && !isSuperAdmin) {
      return MaterialApp(
        title: AppInfo.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        // Fond toujours blanc, même si l'appareil est en mode sombre.
        themeMode: ThemeMode.light,
        home: MaintenanceScreen(message: config!.displayMessage),
      );
    }

    // Splash pendant la résolution initiale de l'auth
    if (authAsync.isLoading && !authAsync.hasValue) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return MaterialApp.router(
      title: AppInfo.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      // Fond toujours blanc, même si l'appareil est en mode sombre.
      themeMode: ThemeMode.light,
      routerConfig: router,
      locale: const Locale('fr', 'FR'),
      supportedLocales: const [Locale('fr', 'FR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
