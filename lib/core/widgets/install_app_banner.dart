import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/mode_switch/mode_controller.dart';
import '../services/pwa_install.dart';
import '../theme/app_theme.dart';
import '../constants/app_info.dart';

const _kDismissedKey = 'install_banner_dismissed_at';

/// Nombre de jours avant de reproposer l'installation après un refus.
const _kSnoozeDays = 7;

/// Bandeau proposant d'installer l'application sur l'écran d'accueil.
///
/// Ne s'affiche pas si l'app est déjà installée, si le navigateur ne le
/// permet pas, ou si l'utilisateur a fermé le bandeau il y a moins de
/// [_kSnoozeDays] jours. Sur iOS, aucune invite native n'existe : on affiche
/// alors les instructions « Partager → Sur l'écran d'accueil ».
class InstallAppBanner extends ConsumerStatefulWidget {
  const InstallAppBanner({super.key});

  @override
  ConsumerState<InstallAppBanner> createState() => _InstallAppBannerState();
}

class _InstallAppBannerState extends ConsumerState<InstallAppBanner> {
  bool _visible = false;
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

    // Refus récent → on laisse tranquille.
    final prefs = ref.read(sharedPreferencesProvider);
    final dismissedAt = prefs.getInt(_kDismissedKey) ?? 0;
    if (dismissedAt > 0) {
      final elapsed = DateTime.now().millisecondsSinceEpoch - dismissedAt;
      if (elapsed < _kSnoozeDays * 24 * 60 * 60 * 1000) return;
    }

    // iOS : pas d'invite native, on propose les instructions manuelles.
    if (PwaInstall.isIos) {
      setState(() {
        _iosMode = true;
        _visible = true;
      });
      return;
    }

    // Ailleurs : `beforeinstallprompt` peut arriver après le premier frame,
    // on sonde quelques secondes avant d'abandonner.
    _poll = Timer.periodic(const Duration(seconds: 1), (t) {
      _attempts++;
      if (PwaInstall.canInstall) {
        t.cancel();
        if (mounted) setState(() => _visible = true);
      } else if (_attempts >= 10) {
        t.cancel();
      }
    });
  }

  Future<void> _dismiss() async {
    await ref
        .read(sharedPreferencesProvider)
        .setInt(_kDismissedKey, DateTime.now().millisecondsSinceEpoch);
    if (mounted) setState(() => _visible = false);
  }

  void _install() {
    if (_iosMode) {
      _showIosInstructions();
      return;
    }
    PwaInstall.promptInstall();
    // L'invite native prend le relais : on retire le bandeau.
    setState(() => _visible = false);
  }

  void _showIosInstructions() {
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
                color: Theme.of(
                  ctx,
                ).colorScheme.onSurface.withValues(alpha: 0.6),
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

  @override
  Widget build(BuildContext context) {
    if (!_visible) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(12, 10, 12, 0),
      decoration: BoxDecoration(
        color: cs.primaryContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          // Un tap n'importe où sur le bandeau lance l'installation.
          onTap: _install,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
            child: Row(
              children: [
                Icon(
                  LucideIcons300.smartphone,
                  color: cs.onPrimaryContainer,
                  size: 26,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Installer l\'application',
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                          color: cs.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Accès direct depuis votre écran d\'accueil et '
                        'notifications de vos commandes.',
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.3,
                          color: cs.onPrimaryContainer.withValues(alpha: 0.8),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          FilledButton(
                            onPressed: _install,
                            style: FilledButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                            ),
                            child: const Text('Installer'),
                          ),
                          const SizedBox(width: 4),
                          TextButton(
                            onPressed: _dismiss,
                            style: TextButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              foregroundColor: cs.onPrimaryContainer.withValues(
                                alpha: 0.7,
                              ),
                            ),
                            child: const Text('Plus tard'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Fermer',
                  icon: Icon(
                    LucideIcons300.x,
                    size: 18,
                    color: cs.onPrimaryContainer.withValues(alpha: 0.7),
                  ),
                  onPressed: _dismiss,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
