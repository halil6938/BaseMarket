import 'dart:js' as js;

/// Passerelle vers les fonctions d'installation PWA définies dans
/// `web/index.html` (événement `beforeinstallprompt` capté côté navigateur).
class PwaInstall {
  PwaInstall._();

  static bool _call(String fn) {
    try {
      return js.context.callMethod(fn) == true;
    } catch (_) {
      return false;
    }
  }

  /// L'app tourne déjà depuis l'écran d'accueil → rien à proposer.
  static bool get isStandalone => _call('ccIsStandalone');

  /// Le navigateur propose une vraie invite d'installation (Android, Chrome).
  static bool get canInstall => _call('ccCanInstall');

  /// iOS : pas d'invite automatique possible, il faut guider l'utilisateur.
  static bool get isIos => _call('ccIsIos');

  /// Déclenche l'invite native d'installation.
  static void promptInstall() {
    try {
      js.context.callMethod('ccPromptInstall');
    } catch (_) {
      // Navigateur non compatible : on ignore silencieusement.
    }
  }
}
