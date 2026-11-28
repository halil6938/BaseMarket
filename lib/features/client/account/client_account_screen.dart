import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/shrinkable_title.dart';
import '../../../data/models/models.dart';
import '../../../data/repositories/order_repository.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../features/auth/widgets/sign_out_dialog.dart';
import '../../mode_switch/mode_controller.dart';
import '../../../core/utils/money.dart';
import '../../../core/theme/app_theme.dart';

/// Écran "Mon compte" côté client : profil éditable (prénom, nom, téléphone),
/// email (lecture seule) et historique des commandes.
class ClientAccountScreen extends ConsumerStatefulWidget {
  const ClientAccountScreen({super.key});

  @override
  ConsumerState<ClientAccountScreen> createState() =>
      _ClientAccountScreenState();
}

class _ClientAccountScreenState extends ConsumerState<ClientAccountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  bool _saving = false;

  /// Compte pour lequel les champs ont été remplis : un changement de compte
  /// (déconnexion puis connexion à un autre) doit recharger ses infos.
  String? _filledForUid;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _prefill());
  }

  /// Pré-remplit les champs depuis le profil. Si prénom/nom absents mais
  /// displayName présent (ex : compte Google), on découpe le displayName.
  void _prefill() {
    final authState = ref.read(authStateProvider).valueOrNull;
    if (authState is! Authenticated) {
      _filledForUid = null;
      _firstNameCtrl.clear();
      _lastNameCtrl.clear();
      _phoneCtrl.clear();
      return;
    }
    final user = authState.user;
    if (_filledForUid == user.uid) return;

    var first = user.firstName ?? '';
    var last = user.lastName ?? '';
    if (first.isEmpty && last.isEmpty && (user.displayName ?? '').isNotEmpty) {
      final tokens = user.displayName!.trim().split(RegExp(r'\s+'));
      first = tokens.first;
      if (tokens.length > 1) last = tokens.sublist(1).join(' ');
    }
    _firstNameCtrl.text = first;
    _lastNameCtrl.text = last;
    _phoneCtrl.text = user.phone ?? '';
    _filledForUid = user.uid;
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _save(String uid) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      await ref.read(authActionsProvider).updateClientProfile(
            uid: uid,
            firstName: _firstNameCtrl.text,
            lastName: _lastNameCtrl.text,
            phone: _phoneCtrl.text,
          );
      // Rafraîchit l'AppUser en mémoire pour tout le reste de l'app.
      ref.invalidate(authStateProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profil mis à jour')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur : $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final authState = ref.watch(authStateProvider).valueOrNull;
    ref.listen<AsyncValue<AuthState>>(authStateProvider, (_, __) => _prefill());

    // Navigation invité : "Mon compte" est accessible sans être connecté ;
    // on propose ici de se connecter (le compte n'est requis que pour
    // commander ou consulter son historique).
    if (authState is! Authenticated) {
      return const _GuestAccountPrompt();
    }
    final user = authState.user;

    return Scaffold(
      appBar: AppBar(
        title: const ShrinkableTitle('Mon compte'),
        actions: [
          TextButton.icon(
            onPressed: () => confirmAndSignOut(context, ref),
            icon: const Icon(LucideIcons300.logOut),
            label: const Text('Déconnexion'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // ── En-tête avatar ──
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: cs.primaryContainer,
                  child: Text(
                    _initials(user),
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w500,
                      color: cs.onPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  user.fullName ?? 'Mon profil',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ── Formulaire profil ──
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _sectionLabel(context, 'Mes informations'),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _firstNameCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Prénom *',
                    prefixIcon: Icon(LucideIcons300.user),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Champ obligatoire'
                      : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _lastNameCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nom *',
                    prefixIcon: Icon(LucideIcons300.idCard),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Champ obligatoire'
                      : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Téléphone *',
                    hintText: '06 00 00 00 00',
                    prefixIcon: Icon(LucideIcons300.phone),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Champ obligatoire'
                      : null,
                ),
                const SizedBox(height: 14),
                // Email en lecture seule (géré par l'authentification)
                TextFormField(
                  initialValue: user.email ?? '—',
                  readOnly: true,
                  enabled: false,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(LucideIcons300.mail),
                    helperText: 'Lié à votre compte, non modifiable',
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: _saving ? null : () => _save(user.uid),
                  icon: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(LucideIcons300.check),
                  label: Text(_saving ? 'Enregistrement…' : 'Enregistrer'),
                  style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(50)),
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // ── Historique des commandes ──
          _sectionLabel(context, 'Historique de mes commandes'),
          const SizedBox(height: 8),
          _OrderHistory(clientId: user.uid),
        ],
      ),
    );
  }

  String _initials(AppUser user) {
    final f = (_firstNameCtrl.text.isNotEmpty
            ? _firstNameCtrl.text
            : (user.firstName ?? user.displayName ?? '?'))
        .trim();
    final l = (_lastNameCtrl.text.isNotEmpty
            ? _lastNameCtrl.text
            : (user.lastName ?? ''))
        .trim();
    final a = f.isNotEmpty ? f[0] : '';
    final b = l.isNotEmpty ? l[0] : '';
    final res = (a + b).toUpperCase();
    return res.isNotEmpty ? res : '?';
  }

  Widget _sectionLabel(BuildContext context, String text) => Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55),
        ),
      );
}

// ---------------------------------------------------------------------------
// Invite de connexion (visiteur non connecté)
// ---------------------------------------------------------------------------

class _GuestAccountPrompt extends ConsumerWidget {
  const _GuestAccountPrompt();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const ShrinkableTitle('Mon compte')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(LucideIcons300.circleUser,
                    size: 72, color: cs.onSurface.withValues(alpha: 0.3)),
                const SizedBox(height: 16),
                Text(
                  'Connectez-vous',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 8),
                Text(
                  'Créez un compte ou connectez-vous pour suivre vos '
                  'commandes et gérer votre profil.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 14,
                      color: cs.onSurface.withValues(alpha: 0.65)),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () => context.push('/auth/client'),
                  icon: const Icon(LucideIcons300.logIn),
                  label: const Text('Se connecter / Créer un compte'),
                  style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(50)),
                ),
                const SizedBox(height: 28),
                const Divider(),
                const SizedBox(height: 16),
                Text(
                  'Vous êtes commerçant ?',
                  style: TextStyle(
                      fontSize: 12,
                      color: cs.onSurface.withValues(alpha: 0.5)),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () async {
                    await ref
                        .read(modeControllerProvider.notifier)
                        .setMode(AppMode.merchant);
                    if (context.mounted) context.push('/auth/merchant');
                  },
                  icon: const Icon(LucideIcons300.store),
                  label: const Text('Aller vers l\'espace commerçant'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Historique des commandes
// ---------------------------------------------------------------------------

class _OrderHistory extends ConsumerWidget {
  const _OrderHistory({required this.clientId});
  final String clientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(clientOrdersProvider(clientId));
    final cs = Theme.of(context).colorScheme;

    return ordersAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Impossible de charger l\'historique\n$e',
                style: TextStyle(color: cs.error, fontSize: 13)),
            TextButton.icon(
              onPressed: () => ref.invalidate(clientOrdersProvider(clientId)),
              icon: const Icon(LucideIcons300.refreshCw),
              label: const Text('Réessayer'),
            ),
          ],
        ),
      ),
      data: (orders) {
        if (orders.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              children: [
                Icon(LucideIcons300.receipt,
                    size: 48, color: cs.onSurface.withValues(alpha: 0.3)),
                const SizedBox(height: 8),
                Text('Aucune commande pour le moment',
                    style:
                        TextStyle(color: cs.onSurface.withValues(alpha: 0.6))),
              ],
            ),
          );
        }
        return Column(
          children: orders.map((o) => _OrderCard(order: o)).toList(),
        );
      },
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});
  final Order order;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final (label, color) = _statusInfo(order.status);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Theme(
        // Retire les lignes de séparation par défaut de l'ExpansionTile
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          title: Row(
            children: [
              Expanded(
                child: Text(order.shopName,
                    style: const TextStyle(fontWeight: FontWeight.w500)),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(label,
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: color)),
              ),
            ],
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              '${_formatDate(order.createdAt)}'
              '${order.pickupSlot != null ? '  ·  retrait ${order.pickupSlot}' : ''}',
              style: TextStyle(
                  fontSize: 12,
                  color: cs.onSurface.withValues(alpha: 0.6)),
            ),
          ),
          trailing: Text(eur(order.displayTotal), style: AppTheme.mono()),
          children: [
            const Divider(height: 1),
            const SizedBox(height: 10),
            ...order.items.map((it) {
              final q = it.finalQty ?? it.qty;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    Expanded(
                      child: Text('$q × ${it.name}',
                          style: const TextStyle(fontSize: 13)),
                    ),
                    Text(eur(it.effectiveAmount),
                        style: AppTheme.mono(fontSize: 13)),
                  ],
                ),
              );
            }),
            if (order.pickupCode != null) ...[
              const SizedBox(height: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: cs.tertiaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(LucideIcons300.ticket,
                        size: 16, color: cs.onTertiaryContainer),
                    const SizedBox(width: 8),
                    Text('Code de retrait ',
                        style: TextStyle(color: cs.onTertiaryContainer)),
                    Text(order.pickupCode!, style: AppTheme.mono()),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  (String, Color) _statusInfo(OrderStatus status) => switch (status) {
        OrderStatus.pending => ('En attente', AppTheme.text),
        OrderStatus.preparing => ('En préparation', AppTheme.text2),
        OrderStatus.ready => ('Prête', AppTheme.accent),
        OrderStatus.completed => ('Récupérée', Colors.grey.shade600),
        OrderStatus.cancelled => ('Annulée', Colors.red.shade700),
      };

  String _formatDate(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    final hh = d.hour.toString().padLeft(2, '0');
    final min = d.minute.toString().padLeft(2, '0');
    return '$dd/$mm/${d.year} à ${hh}h$min';
  }
}
