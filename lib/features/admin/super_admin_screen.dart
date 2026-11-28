import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/models.dart';
import '../../data/repositories/config_repository.dart';
import '../../data/repositories/shop_repository.dart';
import '../auth/providers/auth_provider.dart';
import '../../core/theme/app_theme.dart';

/// Écran de contrôle du super admin :
///  - rideau de maintenance sur tout le site (avec message personnalisé)
///  - blocage / déblocage individuel des magasins
class SuperAdminScreen extends ConsumerStatefulWidget {
  const SuperAdminScreen({super.key});

  @override
  ConsumerState<SuperAdminScreen> createState() => _SuperAdminScreenState();
}

class _SuperAdminScreenState extends ConsumerState<SuperAdminScreen> {
  final _messageCtrl = TextEditingController();
  bool _messageInitialized = false;
  bool _busy = false;

  @override
  void dispose() {
    _messageCtrl.dispose();
    super.dispose();
  }

  Future<void> _toggleMaintenance(bool enabled) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(enabled
            ? 'Baisser le rideau ?'
            : 'Rouvrir le site ?'),
        content: Text(enabled
            ? 'Tous les clients et commerçants verront la page de '
                'maintenance, et aucune commande ne pourra être passée. '
                'Vous seul garderez l\'accès normal.'
            : 'Le site redeviendra accessible à tout le monde immédiatement.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: enabled
                ? FilledButton.styleFrom(
                    backgroundColor: Theme.of(ctx).colorScheme.error)
                : null,
            child: Text(enabled ? 'Baisser le rideau' : 'Rouvrir'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    setState(() => _busy = true);
    try {
      await ref.read(configRepositoryProvider).setMaintenance(
            enabled: enabled,
            message: _messageCtrl.text.trim(),
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(enabled
                ? 'Site en maintenance'
                : 'Site rouvert au public'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Erreur : $e')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _saveMessage() async {
    final config = ref.read(appConfigProvider).valueOrNull;
    setState(() => _busy = true);
    try {
      await ref.read(configRepositoryProvider).setMaintenance(
            enabled: config?.maintenance ?? false,
            message: _messageCtrl.text.trim(),
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Message enregistré')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _toggleShop(Shop shop) async {
    final blocking = !shop.blockedByAdmin;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(blocking ? 'Bloquer ce magasin ?' : 'Débloquer ?'),
        content: Text(blocking
            ? '« ${shop.name} » disparaîtra de la liste des clients et ne '
                'pourra plus recevoir de commandes. Le commerçant ne pourra '
                'pas lever ce blocage lui-même.'
            : '« ${shop.name} » redeviendra visible et pourra à nouveau '
                'recevoir des commandes.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: blocking
                ? FilledButton.styleFrom(
                    backgroundColor: Theme.of(ctx).colorScheme.error)
                : null,
            child: Text(blocking ? 'Bloquer' : 'Débloquer'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    try {
      await ref
          .read(shopRepositoryProvider)
          .setBlockedByAdmin(shop.id, blocked: blocking);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Erreur : $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final authState = ref.watch(authStateProvider).valueOrNull;

    // Garde-fou : réservé au super admin.
    if (authState is! Authenticated || !authState.user.isSuperAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Super admin')),
        body: const Center(
            child: Text('Accès réservé au super administrateur.')),
      );
    }

    final config = ref.watch(appConfigProvider).valueOrNull;
    final maintenance = config?.maintenance ?? false;

    // Pré-remplit le message une seule fois, depuis la config existante.
    if (!_messageInitialized && config != null) {
      _messageCtrl.text = config.maintenanceMessage;
      _messageInitialized = true;
    }

    final shopsAsync = ref.watch(allShopsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Super admin')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // ── État du site ──
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: maintenance
                      ? Colors.red.shade50
                      : AppTheme.raised,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: maintenance
                        ? Colors.red.shade300
                        : AppTheme.lineStrong,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      maintenance ? LucideIcons300.lock : LucideIcons300.globe,
                      color: maintenance
                          ? Colors.red.shade700
                          : AppTheme.accent,
                      size: 32,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            maintenance
                                ? 'Site en maintenance'
                                : 'Site ouvert au public',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w500,
                              color: maintenance
                                  ? Colors.red.shade800
                                  : AppTheme.accent,
                            ),
                          ),
                          Text(
                            maintenance
                                ? 'Seul votre compte y a accès.'
                                : 'Tout le monde peut commander.',
                            style: TextStyle(
                                fontSize: 13,
                                color: cs.onSurface.withValues(alpha: 0.65)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ── Message de maintenance ──
              TextField(
                controller: _messageCtrl,
                maxLines: 3,
                maxLength: 200,
                decoration: const InputDecoration(
                  labelText: 'Message affiché aux visiteurs',
                  hintText: 'Site en maintenance, retour à 14h !',
                  prefixIcon: Icon(LucideIcons300.messageSquare),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _busy ? null : _saveMessage,
                  icon: const Icon(LucideIcons300.save, size: 18),
                  label: const Text('Enregistrer le message'),
                ),
              ),
              const SizedBox(height: 8),

              // ── Bouton rideau ──
              FilledButton.icon(
                onPressed: _busy ? null : () => _toggleMaintenance(!maintenance),
                icon: _busy
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : Icon(maintenance ? LucideIcons300.lockOpen : LucideIcons300.lock),
                label: Text(maintenance
                    ? 'Rouvrir le site'
                    : 'Baisser le rideau (maintenance)'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  backgroundColor:
                      maintenance ? AppTheme.accent : cs.error,
                ),
              ),

              const SizedBox(height: 32),
              Text('Magasins',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.4,
                    color: cs.onSurface.withValues(alpha: 0.55),
                  )),
              const SizedBox(height: 4),
              Text(
                'Un magasin bloqué disparaît de la liste des clients et ne '
                'peut plus recevoir de commandes.',
                style: TextStyle(
                    fontSize: 12,
                    color: cs.onSurface.withValues(alpha: 0.55)),
              ),
              const SizedBox(height: 8),

              shopsAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (e, _) => Text('Erreur : $e',
                    style: TextStyle(color: cs.error, fontSize: 12)),
                data: (shops) => Column(
                  children: shops.map((shop) {
                    final blocked = shop.blockedByAdmin;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: Icon(
                          blocked ? LucideIcons300.ban : LucideIcons300.store,
                          color: blocked ? cs.error : cs.primary,
                        ),
                        title: Text(shop.name,
                            style: const TextStyle(
                                fontWeight: FontWeight.w500)),
                        subtitle: Text(
                          blocked
                              ? 'Bloqué par l\'administration'
                              : (shop.isOpen
                                  ? 'Actif — ouvert'
                                  : 'Actif — fermé par le commerçant'),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight:
                                blocked ? FontWeight.w500 : FontWeight.normal,
                            color: blocked
                                ? cs.error
                                : cs.onSurface.withValues(alpha: 0.6),
                          ),
                        ),
                        trailing: Switch(
                          value: !blocked,
                          activeThumbColor: AppTheme.accent,
                          onChanged: (_) => _toggleShop(shop),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
