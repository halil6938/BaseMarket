import 'dart:html' as html;

/// Service de notifications locales (Web Notification API) pour les alertes
/// commerçant en foreground.
///
/// Pour les notifs PUSH (app fermée), c'est Firebase Cloud Messaging via
/// `web/firebase-messaging-sw.js` qui s'en occupe.
///
/// Usage :
///   await NotificationService.requestPermission(); // dans MerchantHomeScreen
///   NotificationService.showNewOrderAlert(2);      // depuis l'écran commerçant
///   NotificationService.cancelOrderAlert();        // quand plus rien en attente
class NotificationService {
  NotificationService._();

  static html.Notification? _currentAlert;

  /// Demande la permission au navigateur. À appeler au premier démarrage commerçant.
  static Future<void> requestPermission() async {
    if (html.Notification.permission == 'default') {
      await html.Notification.requestPermission();
    }
  }

  /// Affiche (ou remplace) la notification de nouvelles commandes.
  static Future<void> showNewOrderAlert(int pendingCount) async {
    if (html.Notification.permission != 'granted') return;

    final title = pendingCount > 1
        ? '$pendingCount nouvelles commandes !'
        : 'Nouvelle commande !';

    _currentAlert?.close();
    _currentAlert = html.Notification(
      title,
      body: 'Ouvrez l\'app pour préparer la commande.',
      icon: '/icons/notification-192.png',
      tag: 'cc_new_orders',
    );
  }

  /// Ferme la notification d'alerte commande en cours.
  static Future<void> cancelOrderAlert() async {
    _currentAlert?.close();
    _currentAlert = null;
  }
}
