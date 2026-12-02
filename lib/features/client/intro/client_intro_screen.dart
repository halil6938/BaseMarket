import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';

import '../campaign/campaign_providers.dart';
import '../../../core/constants/app_info.dart';

/// Vrai une fois la vidéo d'ouverture jouée pour ce lancement de l'app.
/// En mémoire → se remet à false à chaque démarrage à froid (rechargement /
/// réouverture de la PWA), donc la vidéo rejoue à chaque ouverture.
final clientIntroShownProvider = StateProvider<bool>((ref) => false);

/// Écran d'ouverture client : joue [_introAsset] en muet, plein écran, puis
/// enchaîne automatiquement sur l'accueil — ou sur la dernière promotion de
/// l'admin si elle n'a pas encore été vue sur cet appareil. Non passable.
class ClientIntroScreen extends ConsumerStatefulWidget {
  const ClientIntroScreen({super.key});

  static const _introAsset = 'assets/videos/intro.mp4';

  @override
  ConsumerState<ClientIntroScreen> createState() => _ClientIntroScreenState();
}

class _ClientIntroScreenState extends ConsumerState<ClientIntroScreen> {
  VideoPlayerController? _controller;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    // Démarre la lecture du flux des campagnes dès maintenant (en parallèle
    // du chargement de la vidéo) pour que la dernière promo soit déjà
    // disponible côté client au moment où la vidéo se termine.
    ref.read(sentCampaignsProvider);
    _init();
  }

  Future<void> _init() async {
    final c = VideoPlayerController.asset(ClientIntroScreen._introAsset);
    _controller = c;
    try {
      // Certains mobiles ne préchargent jamais la vidéo : sans limite,
      // l'app resterait bloquée sur le logo.
      await c.initialize().timeout(const Duration(seconds: 5));
      await c.setVolume(0); // muet : autoplay autorisé par les navigateurs
      c.addListener(_onTick);
      await c.play();
      if (mounted) setState(() {});
    } catch (_) {
      // Vidéo absente / illisible → on passe directement à l'accueil.
      _finish();
    }
  }

  void _onTick() {
    final c = _controller;
    if (c == null) return;
    if (c.value.hasError) {
      _finish();
      return;
    }
    final v = c.value;
    if (v.isInitialized &&
        v.duration > Duration.zero &&
        v.position >= v.duration) {
      _finish();
    }
  }

  Future<void> _finish() async {
    if (_finished) return;
    _finished = true;
    ref.read(clientIntroShownProvider.notifier).state = true;

    // Laisse la dernière image de la vidéo affichée un instant avant
    // d'enchaîner, plutôt que de couper sec dès la dernière frame.
    await Future.delayed(const Duration(seconds: 1));

    // S'il existe une promotion plus récente que la dernière consultation
    // sur cet appareil, on l'affiche juste après la vidéo, avant l'accueil.
    var destination = '/';
    try {
      final campaigns = await ref
          .read(sentCampaignsProvider.future)
          .timeout(const Duration(seconds: 2), onTimeout: () => const []);
      if (campaigns.isNotEmpty) {
        final latest = campaigns.first;
        final createdAt = latest.data()['createdAt'];
        final lastSeen = ref.read(campaignsLastSeenProvider);
        if (createdAt is Timestamp &&
            createdAt.millisecondsSinceEpoch > lastSeen) {
          markCampaignsSeen(ref);
          destination = '/campaign/${latest.id}';
        }
      }
    } catch (_) {
      // Pas de réseau / campagnes indisponibles → on continue vers l'accueil.
    }

    if (mounted) context.go(destination);
  }

  @override
  void dispose() {
    _controller?.removeListener(_onTick);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _controller;
    final ready = c != null && c.value.isInitialized;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: ready
            // Vidéo entière, sans rognage : sur grand écran, un cadrage
            // « cover » l'agrandissait démesurément et coupait les bords.
            ? AspectRatio(
                aspectRatio: c.value.aspectRatio,
                child: VideoPlayer(c),
              )
            // Pendant le chargement de la vidéo : logo sur fond blanc.
            : Image.asset(
                AppInfo.logoAsset,
                width: 220,
                fit: BoxFit.contain,
              ),
      ),
    );
  }
}
