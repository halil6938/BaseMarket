import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';
import '../../../core/theme/app_theme.dart';

/// Ouvre le dialogue « Mot de passe oublié » : saisie de l'email et envoi
/// du lien de réinitialisation Firebase. Partagé par les écrans de
/// connexion client et commerçant.
Future<void> showPasswordResetDialog(
  BuildContext context, {
  String initialEmail = '',
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => _PasswordResetDialog(initialEmail: initialEmail),
  );
}

class _PasswordResetDialog extends ConsumerStatefulWidget {
  const _PasswordResetDialog({required this.initialEmail});
  final String initialEmail;

  @override
  ConsumerState<_PasswordResetDialog> createState() =>
      _PasswordResetDialogState();
}

class _PasswordResetDialogState extends ConsumerState<_PasswordResetDialog> {
  late final TextEditingController _emailCtrl =
      TextEditingController(text: widget.initialEmail);

  bool _sending = false;
  bool _sent = false;
  String? _error;

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final email = _emailCtrl.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _error = 'Entrez une adresse email valide.');
      return;
    }

    setState(() {
      _sending = true;
      _error = null;
    });

    try {
      await ref.read(authActionsProvider).sendPasswordResetEmail(email);
      if (mounted) setState(() => _sent = true);
    } catch (e) {
      final raw = e.toString();
      if (mounted) {
        setState(() {
          if (raw.contains('invalid-email')) {
            _error = 'Adresse email invalide.';
          } else if (raw.contains('too-many-requests')) {
            _error = 'Trop de tentatives. Réessayez dans quelques minutes.';
          } else if (raw.contains('user-not-found')) {
            // Ne pas révéler l'existence d'un compte : on affiche le même
            // message de succès que dans le cas normal.
            _sent = true;
          } else {
            _error = 'Envoi impossible. Vérifiez votre connexion.';
          }
        });
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    // ── Confirmation d'envoi ──
    if (_sent) {
      return AlertDialog(
        title: const Text('Email envoyé'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(LucideIcons300.mailCheck,
                size: 44, color: AppTheme.accent),
            const SizedBox(height: 12),
            Text(
              'Si un compte existe avec ${_emailCtrl.text.trim()}, '
              'un lien de réinitialisation vient d\'être envoyé.',
              style: const TextStyle(height: 1.4),
            ),
            const SizedBox(height: 10),
            Text(
              'Pensez à vérifier vos spams. Le lien ouvre une page '
              'sécurisée pour choisir un nouveau mot de passe.',
              style: TextStyle(
                  fontSize: 12,
                  color: cs.onSurface.withValues(alpha: 0.6)),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(LucideIcons300.info,
                      size: 16,
                      color: cs.onSurface.withValues(alpha: 0.6)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Vous ne recevez rien ? Vous vous êtes peut-être '
                      'inscrit avec Google : dans ce cas vous n\'avez pas '
                      'de mot de passe ici, utilisez « Continuer avec '
                      'Google » pour vous connecter.',
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.35,
                        color: cs.onSurface.withValues(alpha: 0.75),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('J\'ai compris'),
          ),
        ],
      );
    }

    // ── Saisie de l'email ──
    return AlertDialog(
      title: const Text('Mot de passe oublié'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Indiquez votre adresse email : vous recevrez un lien pour '
            'choisir un nouveau mot de passe.',
            style: TextStyle(
                fontSize: 13,
                color: cs.onSurface.withValues(alpha: 0.7)),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _emailCtrl,
            autofocus: true,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            onSubmitted: (_) => _send(),
            decoration: const InputDecoration(
              labelText: 'Adresse email',
              prefixIcon: Icon(LucideIcons300.mail),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!,
                style: TextStyle(color: cs.error, fontSize: 12)),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: _sending ? null : () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        FilledButton.icon(
          onPressed: _sending ? null : _send,
          icon: _sending
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(LucideIcons300.send, size: 18),
          label: Text(_sending ? 'Envoi…' : 'Envoyer le lien'),
        ),
      ],
    );
  }
}
