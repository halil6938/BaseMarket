import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/pwa_install.dart';
import '../theme/app_theme.dart';
import '../constants/app_info.dart';

/// Fermé pendant ce lancement de l'app : en mémoire seulement, donc le cadre
/// revient à chaque ouverture tant que l'app n'est pas installée.
bool _dismissedThisLaunch = false;

const _kSlide = Duration(milliseconds: 350);

/// Bandeau proposant d'installer l'application sur l'écran d'accueil.
///
/// Ne s'affiche pas si l'app est déjà installée, si le navigateur ne le
/// permet pas, ou s'il a déjà été fermé depuis l'ouverture de l'app. Sur iOS, aucune invite native n'existe : on affiche
/// alors les instructions « Partager → Sur l'écran d'accueil ».
class InstallAppBanner extends ConsumerStatefulWidget {
  const InstallAppBanner({super.key});

  @override
  ConsumerState<InstallAppBanner> createState() => _InstallAppBannerState();
}

class _InstallAppBannerState extends ConsumerState<InstallAppBanner> {
  bool _visible = false;

  /// Position du cadre : false = caché au-dessus de l'écran, true = descendu.
  bool _down = false;
  bool _iosMode = false;
  Timer? _poll;
  int _attempts = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _evaluate());
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  void _evaluate() {
    // Déjà installée → rien à proposer.
    if (PwaInstall.isStandalone) return;

    // Déjà fermé pendant ce lancement → on attend la prochaine ouverture.
    if (_dismissedThisLaunch) return;

    // iOS : pas d'invite native, on propose les instructions manuelles.
    if (PwaInstall.isIos) {
      _iosMode = true;
      _show();
      return;
    }

    // Ailleurs : `beforeinstallprompt` peut arriver après le premier frame,
    // on sonde quelques secondes avant d'abandonner.
    _poll = Timer.periodic(const Duration(seconds: 1), (t) {
      _attempts++;
      if (PwaInstall.canInstall) {
        t.cancel();
        if (mounted) _show();
      } else if (_attempts >= 10) {
        t.cancel();
      }
    });
  }

  void _show() {
    setState(() => _visible = true);
    // Une image plus tard : le cadre glisse depuis le haut de l'écran.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _down = true);
    });
  }

  void _hide() {
    setState(() => _down = false);
    Future.delayed(_kSlide, () {
      if (mounted) setState(() => _visible = false);
    });
  }

  void _dismiss() {
    _dismissedThisLaunch = true;
    _hide();
  }

  void _install() {
    // L'invite native (ou les instructions) prend le relais : on remonte le cadre.
    startAppInstall(context);
    if (!_iosMode) _hide();
  }

  @override
  Widget build(BuildContext context) {
    if (!_visible) return const SizedBox.shrink();

    return SafeArea(
      bottom: false,
      child: AnimatedSlide(
        offset: _down ? Offset.zero : const Offset(0, -1.4),
        duration: _kSlide,
        curve: Curves.easeOutCubic,
        child: Container(
          margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          decoration: BoxDecoration(
            color: AppTheme.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.line),
            boxShadow: const [
              BoxShadow(
                color: Color(0x261F1B16),
                blurRadius: 24,
                offset: Offset(0, 8),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              // Un tap n'importe où sur le cadre lance l'installation.
              onTap: _install,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppTheme.raised,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        LucideIcons300.smartphone,
                        size: 20,
                        color: AppTheme.text2,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Installer l\'application',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Accès direct et notifications de vos commandes',
                            style: TextStyle(
                              fontSize: 12,
                              height: 1.3,
                              color: AppTheme.text2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: _install,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 36),
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                      ),
                      child: const Text('Installer'),
                    ),
                    IconButton(
                      tooltip: 'Plus tard',
                      icon: const Icon(
                        LucideIcons300.x,
                        size: 18,
                        color: AppTheme.muted,
                      ),
                      onPressed: _dismiss,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Lance l'installation : invite native si le navigateur la propose,
/// sinon instructions (iPhone ou menu du navigateur).
void startAppInstall(BuildContext context) {
  if (PwaInstall.canInstall) {
    PwaInstall.promptInstall();
  } else if (PwaInstall.isIos) {
    _showIosInstructions(context);
  } else {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Installer ${AppInfo.appName}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _step(
              ctx,
              LucideIcons300.ellipsisVertical,
              '1.',
              'Ouvrez le menu du navigateur, en haut à droite.',
            ),
            const SizedBox(height: 10),
            _step(
              ctx,
              LucideIcons300.squarePlus,
              '2.',
              "Choisissez « Installer l'application » ou « Ajouter à "
                  "l'écran d'accueil ».",
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("J'ai compris"),
          ),
        ],
      ),
    );
  }
}

/// Petit bouton flottant « Installer l'app », toujours visible tant que
/// l'app n'est pas installée : rattrape un cadre fermé par erreur.
class InstallAppButton extends StatelessWidget {
  const InstallAppButton({super.key});

  @override
  Widget build(BuildContext context) {
    if (PwaInstall.isStandalone) return const SizedBox.shrink();
    return FloatingActionButton.extended(
      onPressed: () => startAppInstall(context),
      backgroundColor: AppTheme.text,
      foregroundColor: AppTheme.card,
      elevation: 2,
      icon: const Icon(LucideIcons300.download, size: 18),
      label: const Text("Installer l'app"),
    );
  }
}

void _showIosInstructions(BuildContext context) {
  showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Installer ${AppInfo.appName}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Sur iPhone, l\'installation se fait en deux gestes :',
            style: TextStyle(height: 1.4),
          ),
          const SizedBox(height: 16),
          _step(
            ctx,
            LucideIcons300.share,
            '1.',
            'Appuyez sur le bouton Partager, en bas de Safari.',
          ),
          const SizedBox(height: 10),
          _step(
            ctx,
            LucideIcons300.squarePlus,
            '2.',
            'Choisissez « Sur l\'écran d\'accueil », puis Ajouter.',
          ),
          const SizedBox(height: 16),
          Text(
            'L\'app s\'ouvrira alors en plein écran, et vous pourrez '
            'recevoir les notifications.',
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(ctx).colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('J\'ai compris'),
        ),
      ],
    ),
  );
}

Widget _step(BuildContext ctx, IconData icon, String num, String text) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, size: 20, color: AppTheme.text2),
      const SizedBox(width: 10),
      Expanded(
        child: RichText(
          text: TextSpan(
            style: DefaultTextStyle.of(ctx).style.copyWith(fontSize: 14),
            children: [
              TextSpan(
                text: '$num ',
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              TextSpan(text: text),
            ],
          ),
        ),
      ),
    ],
  );
}
