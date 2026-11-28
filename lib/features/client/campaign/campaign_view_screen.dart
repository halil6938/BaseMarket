import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/fullscreen_image_viewer.dart';
import '../../../core/widgets/shrinkable_title.dart';

/// Page affichée quand un client clique sur une notification de campagne :
/// image en grand, titre et message de la promotion.
class CampaignViewScreen extends StatelessWidget {
  const CampaignViewScreen({super.key, required this.campaignId});
  final String campaignId;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const ShrinkableTitle('Promotion'),
        leading: IconButton(
          icon: const Icon(LucideIcons300.arrowLeft),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/'),
        ),
      ),
      body: FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        future: FirebaseFirestore.instance
            .collection('campaigns')
            .doc(campaignId)
            .get(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError || !(snap.data?.exists ?? false)) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(LucideIcons300.megaphone,
                        size: 56,
                        color: cs.onSurface.withValues(alpha: 0.3)),
                    const SizedBox(height: 12),
                    const Text('Cette promotion n\'est plus disponible'),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => context.go('/'),
                      child: const Text('Voir nos magasins'),
                    ),
                  ],
                ),
              ),
            );
          }

          final data = snap.data!.data()!;
          final title = data['title'] as String? ?? '';
          final body = data['body'] as String? ?? '';
          final imageUrl = data['imageUrl'] as String?;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  // ── Image en grand (tap → plein écran zoomable) ──
                  if (imageUrl != null)
                    GestureDetector(
                      onTap: () => showFullscreenImage(context, imageUrl),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Stack(
                          children: [
                            Image.network(
                              imageUrl,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  const SizedBox.shrink(),
                            ),
                            Positioned(
                              bottom: 10,
                              right: 10,
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: const BoxDecoration(
                                  color: Colors.black45,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(LucideIcons300.maximize2,
                                    size: 18, color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (imageUrl != null) const SizedBox(height: 20),

                  // ── Titre ──
                  Text(
                    title,
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 12),

                  // ── Message ──
                  Text(
                    body,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: cs.onSurface.withValues(alpha: 0.75),
                          height: 1.4,
                        ),
                  ),
                  const SizedBox(height: 28),

                  // ── Vers les magasins ──
                  FilledButton.icon(
                    onPressed: () => context.go('/'),
                    icon: const Icon(LucideIcons300.store),
                    label: const Text('Commander maintenant'),
                    style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52)),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
