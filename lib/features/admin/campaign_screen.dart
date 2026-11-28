import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../../features/auth/providers/auth_provider.dart';
import '../../core/theme/app_theme.dart';

/// Écran « Campagne » du compte maître : envoie une notification push
/// (titre + texte + image optionnelle) à TOUS les clients inscrits.
/// L'envoi effectif est fait par la Cloud Function `sendCampaign`,
/// déclenchée à la création d'un document dans `campaigns/`.
class CampaignScreen extends ConsumerStatefulWidget {
  const CampaignScreen({super.key});

  @override
  ConsumerState<CampaignScreen> createState() => _CampaignScreenState();
}

class _CampaignScreenState extends ConsumerState<CampaignScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _bodyCtrl = TextEditingController();

  Uint8List? _imageBytes;
  bool _sending = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final xfile = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 85,
    );
    if (xfile != null) {
      final bytes = await xfile.readAsBytes();
      setState(() => _imageBytes = bytes);
    }
  }

  Future<void> _send(String uid) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Envoyer la campagne ?'),
        content: const Text(
            'La notification sera envoyée immédiatement à tous les clients '
            'ayant accepté les notifications. Cette action est irréversible.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Envoyer maintenant')),
        ],
      ),
    );
    if (confirm != true) return;

    setState(() => _sending = true);
    try {
      final id = const Uuid().v4();

      String? imageUrl;
      if (_imageBytes != null) {
        final ref = FirebaseStorage.instance.ref('campaigns/$id.jpg');
        await ref.putData(
          _imageBytes!,
          SettableMetadata(contentType: 'image/jpeg'),
        );
        imageUrl = await ref.getDownloadURL();
      }

      await FirebaseFirestore.instance.collection('campaigns').doc(id).set({
        'title': _titleCtrl.text.trim(),
        'body': _bodyCtrl.text.trim(),
        if (imageUrl != null) 'imageUrl': imageUrl,
        'createdBy': uid,
        'createdAt': FieldValue.serverTimestamp(),
        'status': 'pending',
      });

      if (mounted) {
        _titleCtrl.clear();
        _bodyCtrl.clear();
        setState(() {
          _imageBytes = null;
          _sending = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Campagne lancée ! Envoi en cours…')),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _sending = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur : $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final authState = ref.watch(authStateProvider).valueOrNull;

    // Garde-fou : réservé au compte maître.
    if (authState is! Authenticated || !authState.user.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Campagne')),
        body: const Center(
            child: Text('Accès réservé au compte administrateur.')),
      );
    }
    final uid = authState.user.uid;

    return Scaffold(
      appBar: AppBar(title: const Text('Campagne de notification')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'La notification sera envoyée sur le téléphone de tous les '
                'clients ayant accepté les notifications.',
                style: TextStyle(
                    fontSize: 13,
                    color: cs.onSurface.withValues(alpha: 0.6)),
              ),
              const SizedBox(height: 16),

              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _titleCtrl,
                      maxLength: 60,
                      decoration: const InputDecoration(
                        labelText: 'Titre *',
                        hintText: '-30 % sur la boucherie ce week-end !',
                        prefixIcon: Icon(LucideIcons300.type),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Champ obligatoire'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _bodyCtrl,
                      maxLength: 160,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Message *',
                        hintText:
                            'Profitez de nos offres en magasin dès demain…',
                        prefixIcon: Icon(LucideIcons300.fileText),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Champ obligatoire'
                          : null,
                    ),
                    const SizedBox(height: 12),

                    // ── Image optionnelle ──
                    GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        height: 160,
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: cs.outline.withValues(alpha: 0.4)),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: _imageBytes != null
                            ? Stack(fit: StackFit.expand, children: [
                                Image.memory(_imageBytes!,
                                    fit: BoxFit.cover),
                                Positioned(
                                  top: 8,
                                  right: 8,
                                  child: IconButton.filled(
                                    icon: const Icon(LucideIcons300.x, size: 18),
                                    tooltip: 'Retirer l\'image',
                                    onPressed: () => setState(
                                        () => _imageBytes = null),
                                  ),
                                ),
                              ])
                            : Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                children: [
                                  Icon(LucideIcons300.imagePlus,
                                      size: 40,
                                      color: cs.onSurface
                                          .withValues(alpha: 0.4)),
                                  const SizedBox(height: 6),
                                  Text('Image (optionnelle)',
                                      style: TextStyle(
                                          color: cs.onSurface
                                              .withValues(alpha: 0.6))),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    FilledButton.icon(
                      onPressed: _sending ? null : () => _send(uid),
                      icon: _sending
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2),
                            )
                          : const Icon(LucideIcons300.send),
                      label: Text(_sending
                          ? 'Envoi…'
                          : 'Envoyer à tous les clients'),
                      style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(52)),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),
              Text('Campagnes précédentes',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.4,
                    color: cs.onSurface.withValues(alpha: 0.55),
                  )),
              const SizedBox(height: 8),
              const _CampaignHistory(),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Historique des campagnes (statut + nombre d'envois)
// ---------------------------------------------------------------------------

class _CampaignHistory extends StatelessWidget {
  const _CampaignHistory();

  /// Supprime la campagne (document + image Storage) après confirmation.
  /// Elle disparaît aussitôt du fil des promotions des clients.
  Future<void> _delete(
    BuildContext context,
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) async {
    final data = doc.data();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer cette campagne ?'),
        content: Text('« ${data['title']} » sera retirée du fil des '
            'promotions de tous les clients.'),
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

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('campaigns')
          .orderBy('createdAt', descending: true)
          .limit(20)
          .snapshots(),
      builder: (context, snap) {
        if (snap.hasError) {
          return Text('Erreur : ${snap.error}',
              style: TextStyle(color: cs.error, fontSize: 12));
        }
        if (!snap.hasData) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final docs = snap.data!.docs;
        if (docs.isEmpty) {
          return Text('Aucune campagne envoyée pour le moment.',
              style: TextStyle(
                  fontSize: 13,
                  color: cs.onSurface.withValues(alpha: 0.55)));
        }
        return Column(
          children: docs.map((d) {
            final data = d.data();
            final status = data['status'] as String? ?? '?';
            final sent = data['sentCount'];
            final (label, color) = switch (status) {
              'sent' => ('Envoyée${sent != null ? ' à $sent' : ''}',
                  AppTheme.accent),
              'pending' => ('En cours…', AppTheme.text),
              'rejected' => ('Refusée', Colors.red.shade700),
              _ => (status, Colors.grey.shade600),
            };
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: data['imageUrl'] != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(data['imageUrl'] as String,
                          width: 44, height: 44, fit: BoxFit.cover),
                    )
                  : Icon(LucideIcons300.megaphone,
                      color: cs.onSurface.withValues(alpha: 0.4)),
              title: Text(data['title'] as String? ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontWeight: FontWeight.w500, fontSize: 14)),
              subtitle: Text(label,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: color)),
              trailing: IconButton(
                tooltip: 'Supprimer la campagne',
                icon: Icon(LucideIcons300.trash2,
                    color: cs.error.withValues(alpha: 0.8)),
                onPressed: () => _delete(context, d),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
