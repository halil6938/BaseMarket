import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../features/mode_switch/mode_controller.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_info.dart';

/// Écran d'accueil : le premier que voit tout utilisateur non connecté.
///
/// Deux choix :
///   - Client  → grande carte bien visible
///   - Commerçant → lien discret en bas pour éviter les taps accidentels
class LandingScreen extends ConsumerWidget {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    Future<void> goClient() async {
      await ref.read(modeControllerProvider.notifier).setMode(AppMode.client);
      if (context.mounted) context.push('/auth/client');
    }

    Future<void> goMerchant() async {
      await ref.read(modeControllerProvider.notifier).setMode(AppMode.merchant);
      if (context.mounted) context.push('/auth/merchant');
    }

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),

              // --- Logo ---
              Center(
                child: Image.asset(
                  AppInfo.logoAsset,
                  width: 240,
                  fit: BoxFit.contain,
                ),
              ),

              const SizedBox(height: 24),

              Center(
                child: Text(
                  'Commandez en avance,\nrécupérez sans attendre',
                  textAlign: TextAlign.center,
                  style: textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ),

              const Spacer(),

              // --- Carte Client (grande et bien visible) ---
              Transform.translate(
                offset: const Offset(0, -15),
                child: _ClientCard(onTap: goClient),
              ),

              const SizedBox(height: 32),

              // --- Lien Commerçant (discret, une ligne) ---
              Center(
                child: GestureDetector(
                  onTap: goMerchant,
                  child: Text(
                    'Vous êtes commerçant ? Cliquez ici',
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.45),
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Carte client
// ---------------------------------------------------------------------------

class _ClientCard extends StatelessWidget {
  const _ClientCard({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: AppTheme.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
        side: BorderSide(color: AppTheme.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppTheme.raised,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  LucideIcons300.shoppingBag,
                  color: colorScheme.onPrimaryContainer,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Inscrivez-vous',
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Parcourez les boutiques\net passez votre commande',
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onPrimaryContainer
                            .withValues(alpha: 0.75),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                LucideIcons300.chevronRight,
                color: colorScheme.onPrimaryContainer.withValues(alpha: 0.5),
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
