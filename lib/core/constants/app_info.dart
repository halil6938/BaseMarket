/// Constantes applicatives globales.
///
/// Personnalisation client : modifier ce fichier (nom, contact, logo), puis
/// suivre la checklist du README (web/, functions/, Firebase, visuels).
class AppInfo {
  AppInfo._();

  static const String appName = 'Click & Collect';

  /// Envoyé à Open Food Facts dans le User-Agent (exigé par leur API).
  static const String contactEmail = 'contact@example.com';

  /// Logo affiché sur l'accueil, l'intro et l'écran de maintenance.
  static const String logoAsset = 'assets/images/logo.png';

  static const String defaultCurrency = 'EUR';
  static const String defaultLocale = 'fr_FR';
  static const String defaultCountry = 'FR';
}
