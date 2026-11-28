// Service worker pour Firebase Cloud Messaging (Web Push).
//
// IMPORTANT : ce fichier doit être servi à la racine du site (/firebase-messaging-sw.js)
// pour que FCM puisse l'enregistrer. Flutter web le fait automatiquement
// quand il est placé dans `web/`.
//
// Config Firebase du client : mêmes valeurs que lib/firebase_options.dart.

importScripts('https://www.gstatic.com/firebasejs/10.13.0/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/10.13.0/firebase-messaging-compat.js');

firebase.initializeApp({
  apiKey: 'TODO_API_KEY',
  authDomain: 'TODO_PROJECT_ID.firebaseapp.com',
  projectId: 'TODO_PROJECT_ID',
  storageBucket: 'TODO_PROJECT_ID.firebasestorage.app',
  messagingSenderId: 'TODO_MESSAGING_SENDER_ID',
  appId: 'TODO_APP_ID',
});

// Nom affiché si une notification arrive sans titre.
const APP_NAME = 'Click & Collect';

const messaging = firebase.messaging();

/// Construit l'URL à ouvrir au clic selon le type de notification.
function linkForData(data) {
  if (!data) return '/';
  if (data.type === 'order_ready' && data.orderId) {
    return '/order/' + data.orderId;
  }
  if (data.type === 'campaign' && data.campaignId) {
    return '/campaign/' + data.campaignId;
  }
  return '/';
}

// Les messages envoyés par les Cloud Functions sont DATA-ONLY : titre et
// corps arrivent dans `data`. C'est volontaire — un bloc `notification`
// ferait afficher une notification par le navigateur EN PLUS de celle-ci
// (doublon). Le `?? payload.notification` reste par sécurité.
messaging.onBackgroundMessage((payload) => {
  const data = payload.data || {};
  const title = data.title || payload.notification?.title || APP_NAME;
  const image = data.imageUrl || payload.notification?.image;
  const options = {
    body: data.body || payload.notification?.body || '',
    icon: '/icons/notification-192.png',   // fond transparent
    badge: '/icons/notification-badge.png', // silhouette blanche (barre d'état)
    // Image de campagne affichée en grand dans la notification (Android).
    ...(image ? { image: image } : {}),
    // Mémorise la cible pour le gestionnaire de clic ci-dessous.
    data: { link: linkForData(data) },
  };
  self.registration.showNotification(title, options);
});

/// Ouvre (ou recentre) la page de la commande au clic sur la notification.
self.addEventListener('notificationclick', (event) => {
  event.notification.close();
  const link = (event.notification.data && event.notification.data.link) || '/';
  const url = new URL(link, self.location.origin).href;

  event.waitUntil(
    clients
      .matchAll({ type: 'window', includeUncontrolled: true })
      .then((wins) => {
        // Une fenêtre de l'app est déjà ouverte → on la recentre et on navigue.
        for (const client of wins) {
          if ('focus' in client) {
            return client.focus().then(() => {
              if ('navigate' in client) {
                return client
                  .navigate(url)
                  .catch(() => clients.openWindow && clients.openWindow(url));
              }
            });
          }
        }
        // Sinon, nouvelle fenêtre.
        if (clients.openWindow) return clients.openWindow(url);
      })
  );
});
