import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/shrinkable_title.dart';
import '../../../features/mode_switch/mode_controller.dart';
import '../providers/auth_provider.dart';
import '../widgets/password_reset_dialog.dart';
import '../../../core/theme/app_theme.dart';

/// Écran d'authentification client.
///
/// - Connexion Google (1 tap, prioritaire)
/// - Email + mot de passe (création de compte ou connexion existante)
/// - Lien retour vers le landing si cliqué par erreur
class ClientAuthScreen extends ConsumerStatefulWidget {
  const ClientAuthScreen({super.key});

  @override
  ConsumerState<ClientAuthScreen> createState() => _ClientAuthScreenState();
}

class _ClientAuthScreenState extends ConsumerState<ClientAuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _isSignUp = true; // true = créer compte, false = se connecter
  String? _errorMessage;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _continueWithGoogle() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      await ref.read(modeControllerProvider.notifier).setMode(AppMode.client);
      await ref.read(authActionsProvider).signInWithGoogle();
      await _afterAuthSuccess();
    } catch (e) {
      setState(() => _errorMessage = _friendlyError(e.toString()));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _submitEmailForm() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      await ref.read(modeControllerProvider.notifier).setMode(AppMode.client);
      if (_isSignUp) {
        await ref.read(authActionsProvider).createClientAccount(
              email: _emailCtrl.text.trim(),
              password: _passwordCtrl.text,
            );
      } else {
        await ref.read(authActionsProvider).signInMerchant(
              email: _emailCtrl.text.trim(),
              password: _passwordCtrl.text,
            );
      }
      await _afterAuthSuccess();
    } catch (e) {
      setState(() => _errorMessage = _friendlyError(e.toString()));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// Navigation après connexion réussie.
  ///
  /// Cet écran est désormais atteint par un `push` depuis une action qui
  /// nécessite un compte (commander, ouvrir "Mon compte"…) plutôt que forcé
  /// dès le lancement de l'app. On revient donc simplement en arrière
  /// (`pop`) vers l'écran d'origine (panier, compte…), qui se rafraîchit
  /// automatiquement en voyant l'utilisateur connecté. Si l'écran a été
  /// ouvert directement (rien à dépoper — ex. lien favori), on va à l'accueil.
  Future<void> _afterAuthSuccess() async {
    // Attend que le profil Firestore soit chargé (authStateProvider passe à
    // Authenticated) avant de revenir, pour que l'écran d'origine voie tout
    // de suite le bon état — sinon il faudrait un second tap.
    for (var i = 0; i < 20; i++) {
      if (ref.read(authStateProvider).valueOrNull is Authenticated) break;
      await Future.delayed(const Duration(milliseconds: 150));
    }
    if (!mounted) return;
    // Retour à l'écran d'origine (panier, mon compte…) — sauf si l'écran
    // précédent est la page d'accueil /auth, qui n'a plus de sens une fois
    // connecté.
    final matches =
        GoRouter.of(context).routerDelegate.currentConfiguration.matches;
    final previousIsAuth = matches.length >= 2 &&
        matches[matches.length - 2].matchedLocation.startsWith('/auth');
    if (context.canPop() && !previousIsAuth) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  String _friendlyError(String raw) {
    if (raw.contains('email-already-in-use')) {
      return 'Cet email est déjà utilisé. Connectez-vous plutôt.';
    }
    if (raw.contains('user-not-found') || raw.contains('wrong-password') ||
        raw.contains('invalid-credential')) {
      return 'Email ou mot de passe incorrect.';
    }
    if (raw.contains('weak-password')) {
      return 'Mot de passe trop faible (6 caractères minimum).';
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
        leading: IconButton(
          icon: const Icon(LucideIcons300.arrowLeft),
          tooltip: 'Retour',
          onPressed: () => context.pop(),
        ),
        title: const ShrinkableTitle('Espace client'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),

              // --- En-tête ---
              Text(
                _isSignUp ? 'Créer mon compte' : 'Me connecter',
                textAlign: TextAlign.center,
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Pour commander dans vos boutiques préférées',
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),

              const SizedBox(height: 32),

              // --- Bouton Google (prioritaire) ---
              OutlinedButton.icon(
                onPressed: _isLoading ? null : _continueWithGoogle,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                icon: const Icon(LucideIcons300.logIn),
                label: const Text('Continuer avec Google'),
              ),

              const SizedBox(height: 24),

              // --- Séparateur ---
              Row(
                children: [
                  const Expanded(child: Divider()),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      'ou',
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.4),
                      ),
                    ),
                  ),
                  const Expanded(child: Divider()),
                ],
              ),

              const SizedBox(height: 24),

              // --- Formulaire email ---
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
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
                    TextFormField(
                      controller: _passwordCtrl,
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _submitEmailForm(),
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
                        if (v == null || v.isEmpty) {
                          return 'Entrez votre mot de passe';
                        }
                        if (_isSignUp && v.length < 6) {
                          return '6 caractères minimum';
                        }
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

                    const SizedBox(height: 12),

                    // --- Erreur ---
                    if (_errorMessage != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: colorScheme.errorContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Icon(LucideIcons300.circleAlert,
                                color: colorScheme.onErrorContainer, size: 20),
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

                    // --- Bouton principal ---
                    FilledButton.icon(
                      onPressed: _isLoading ? null : _submitEmailForm,
                      icon: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Icon(_isSignUp
                              ? LucideIcons300.userPlus
                              : LucideIcons300.logIn),
                      label: Text(
                        _isLoading
                            ? 'Chargement...'
                            : (_isSignUp
                                ? 'Créer mon compte'
                                : 'Se connecter'),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // --- Toggle créer compte / connexion ---
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _isSignUp
                        ? 'Déjà un compte ? '
                        : 'Pas encore de compte ? ',
                    style: textTheme.bodySmall,
                  ),
                  GestureDetector(
                    onTap: () => setState(() {
                      _isSignUp = !_isSignUp;
                      _errorMessage = null;
                    }),
                    child: Text(
                      _isSignUp ? 'Se connecter' : 'Créer un compte',
                      style: textTheme.bodySmall?.copyWith(
                        color: AppTheme.accent,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 32),
              const Divider(),
              const SizedBox(height: 16),

              // --- Retour landing si cliqué par erreur ---
              Text(
                'Vous êtes commerçant ?',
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
                      .setMode(AppMode.merchant);
                  if (context.mounted) context.go('/auth/merchant');
                },
                icon: const Icon(LucideIcons300.store),
                label: const Text('Aller vers l\'espace commerçant'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
