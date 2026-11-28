import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/fullscreen_image_viewer.dart';
import '../../../core/widgets/shrinkable_title.dart';
import '../../../features/auth/providers/auth_provider.dart';
import 'campaign_providers.dart';

/// Fil des promotions : toutes les campagnes envoyées, consultables à tout
/// moment (même si la notification a été balayée). L'admin peut supprimer
/// une campagne depuis cette page.
class CampaignsListScreen extends ConsumerStatefulWidget {
  const CampaignsListScreen({super.key});

  @override
  ConsumerState<CampaignsListScreen> createState() =>
      _CampaignsListScreenState();
}

class _CampaignsListScreenState extends ConsumerState<CampaignsListScreen> {
  @override
  void initState() {
    super.initState();
    // Remet le badge de la cloche à zéro dès que le fil est consulté
    // (y compris quand on arrive par une notification).
    WidgetsBinding.instance
        .addPostFrameCallback((_) => markCampaignsSeen(ref));
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final authState = ref.watch(authStateProvider).valueOrNull;
    final isAdmin = authState is Authenticated && authState.user.isAdmin;
    final campaignsAsync = ref.watch(sentCampaignsProvider);

    return Scaffold(
      appBar: AppBar(title: const ShrinkableTitle('Promotions')),
      body: campaignsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Impossible de charger les promotions.\n$e'),
          ),
        ),
        data: (docs) {
          if (docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(LucideIcons300.tag,
                      size: 64, color: cs.onSurface.withValues(alpha: 0.3)),
                  const SizedBox(height: 16),
                  const Text('Aucune promotion en ce moment.\nRevenez bientôt !',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 15)),
                ],
              ),
            );
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: docs.length,
                itemBuilder: (context, i) => _CampaignCard(
                  doc: docs[i],
                  isAdmin: isAdmin,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Carte d'une campagne
// ---------------------------------------------------------------------------

class _CampaignCard extends StatelessWidget {
  const _CampaignCard({required this.doc, required this.isAdmin});
  final QueryDocumentSnapshot<Map<String, dynamic>> doc;
  final bool isAdmin;

  Future<void> _delete(BuildContext context) async {
    final data = doc.data();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer cette promotion ?'),
        content: Text('« ${data['title']} » ne sera plus visible '
            'par les clients.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
                backgroundColor: Theme.of(ctx).colorScheme.error),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    // Supprime l'image dans Storage puis le document.
    final imageUrl = data['imageUrl'] as String?;
    if (imageUrl != null) {
      try {
        await FirebaseStorage.instance.refFromURL(imageUrl).delete();
      } catch (_) {
        // Image déjà supprimée ou inaccessible : on continue.
      }
    }
    await doc.reference.delete();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final data = doc.data();
    final title = data['title'] as String? ?? '';
    final body = data['body'] as String? ?? '';
    final imageUrl = data['imageUrl'] as String?;
    final createdAt = (data['createdAt'] as Timestamp?)?.toDate();

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: InkWell(
        // Toute la carte ouvre l'image en plein écran zoomable.
        onTap: imageUrl != null
            ? () => showFullscreenImage(context, imageUrl)
            : null,
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Image (tap → plein écran zoomable) ──
          if (imageUrl != null)
            Stack(
              children: [
                Image.network(
                  imageUrl,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
                // Badge 🔍 : indique que l'image est zoomable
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

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.w500),
                      ),
                    ),
                    if (isAdmin)
                      IconButton(
                        tooltip: 'Supprimer la promotion',
                        icon: Icon(LucideIcons300.trash2,
                            color: cs.error.withValues(alpha: 0.8)),
                        onPressed: () => _delete(context),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  body,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    color: cs.onSurface.withValues(alpha: 0.75),
                  ),
                ),
                if (createdAt != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _formatDate(createdAt),
                    style: TextStyle(
                      fontSize: 12,
                      color: cs.onSurface.withValues(alpha: 0.45),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
        ),
      ),
    );
  }

  String _formatDate(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    return 'Publiée le $dd/$mm/${d.year}';
  }
}
