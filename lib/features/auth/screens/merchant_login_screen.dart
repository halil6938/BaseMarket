import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/shrinkable_title.dart';
import '../../../features/mode_switch/mode_controller.dart';
import '../providers/auth_provider.dart';
import '../widgets/password_reset_dialog.dart';
import '../../../core/theme/app_theme.dart';

/// Écran de connexion réservé aux commerçants.
///
/// - Identifiants (email + mot de passe) fournis par l'administrateur
/// - Aucun bouton "Créer un compte" — accès sur invitation uniquement
/// - Si l'utilisateur a cliqué par erreur → bouton "Retour" clair
class MerchantLoginScreen extends ConsumerStatefulWidget {
  const MerchantLoginScreen({super.key});

  @override
  ConsumerState<MerchantLoginScreen> createState() =>
      _MerchantLoginScreenState();
}

class _MerchantLoginScreenState extends ConsumerState<MerchantLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Setter le mode AVANT le sign-in
      await ref.read(modeControllerProvider.notifier).setMode(AppMode.merchant);
      await ref.read(authActionsProvider).signInMerchant(
            email: _emailCtrl.text.trim(),
            password: _passwordCtrl.text,
          );
      await _afterAuthSuccess();
    } catch (e) {
      if (mounted) setState(() => _errorMessage = _friendlyError(e.toString()));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// Navigation après connexion réussie — voir le commentaire équivalent
  /// dans ClientAuthScreen : on referme la pile plutôt que de forcer une
  /// destination, sauf si l'écran a été ouvert directement.
  Future<void> _afterAuthSuccess() async {
    for (var i = 0; i < 20; i++) {
      if (ref.read(authStateProvider).valueOrNull is Authenticated) break;
      await Future.delayed(const Duration(milliseconds: 150));
    }
    if (!mounted) return;
    // Toujours vers l'espace commerçant : un pop ramènerait sur la page
    // d'accueil /auth (route parente), d'où l'impression de "boucler".
    context.go('/merchant');
  }

  /// Traduit les codes d'erreur Firebase en messages lisibles.
  String _friendlyError(String raw) {
    if (raw.contains('user-not-found') || raw.contains('wrong-password') ||
        raw.contains('invalid-credential')) {
      return 'Identifiants incorrects. Vérifiez l\'email et le mot de passe.';
    }
    if (raw.contains('too-many-requests')) {
      return 'Trop de tentatives. Réessayez dans quelques minutes.';
    }
    if (raw.contains('UnimplementedError')) {
      return 'Firebase non configuré — lance flutterfire configure.';
    }
    return 'Une erreur est survenue. Réessayez.';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        // Bouton retour bien visible pour les clients qui ont cliqué par erreur
        leading: IconButton(
          icon: const Icon(LucideIcons300.arrowLeft),
          tooltip: 'Retour',
          onPressed: () => context.pop(),
        ),
        title: const ShrinkableTitle('Espace commerçant'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 16),

                // --- En-tête ---
                Icon(
                  LucideIcons300.lock,
                  size: 32,
                  color: AppTheme.text2,
                ),
                const SizedBox(height: 16),
                Text(
                  'Connexion commerçant',
                  textAlign: TextAlign.center,
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Utilisez les identifiants fournis\npar votre administrateur',
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),

                const SizedBox(height: 40),

                // --- Champ Email ---
                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autocorrect: false,
                  decoration: const InputDecoration(
                    labelText: 'Adresse email',
                    prefixIcon: Icon(LucideIcons300.mail),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Entrez votre adresse email';
                    }
                    if (!v.contains('@')) return 'Email invalide';
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // --- Champ Mot de passe ---
                TextFormField(
                  controller: _passwordCtrl,
                  obscureText: _obscurePassword,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _login(),
                  decoration: InputDecoration(
                    labelText: 'Mot de passe',
                    prefixIcon: const Icon(LucideIcons300.keyRound),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? LucideIcons300.eye
                            : LucideIcons300.eyeOff,
                      ),
                      onPressed: () => setState(
                        () => _obscurePassword = !_obscurePassword,
                      ),
                    ),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Entrez votre mot de passe';
                    if (v.length < 6) return 'Mot de passe trop court';
                    return null;
                  },
                ),

                // --- Mot de passe oublié ---
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => showPasswordResetDialog(
                      context,
                      initialEmail: _emailCtrl.text.trim(),
                    ),
                    child: const Text('Mot de passe oublié ?'),
                  ),
                ),

                const SizedBox(height: 8),

                // --- Message d'erreur ---
                if (_errorMessage != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          LucideIcons300.circleAlert,
                          color: colorScheme.onErrorContainer,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onErrorContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // --- Bouton connexion ---
                FilledButton.icon(
                  onPressed: _isLoading ? null : _login,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(LucideIcons300.logIn),
                  label: Text(_isLoading ? 'Connexion...' : 'Se connecter'),
                ),

                const SizedBox(height: 32),

                // --- Séparateur + lien "ce n'est pas moi" ---
                const Divider(),
                const SizedBox(height: 16),
                Text(
                  'Vous êtes un client ?',
                  textAlign: TextAlign.center,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () async {
                    await ref
                        .read(modeControllerProvider.notifier)
                        .setMode(AppMode.client);
                    if (context.mounted) context.go('/auth/client');
                  },
                  icon: const Icon(LucideIcons300.user),
                  label: const Text('Aller vers l\'espace client'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
