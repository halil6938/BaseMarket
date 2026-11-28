# Click & Collect — base client

Template de PWA Click & Collect (Flutter Web + Firebase + Web Push), sans aucune marque.
À dupliquer pour chaque nouveau client, puis personnaliser avec la checklist ci-dessous.

Fonctionnalités : catalogue multi-magasins, panier, créneaux de retrait, ticket et code-barres de retrait,
espace commerçant (commandes, préparation par scan, produits, réglages), campagnes de notifications (admin),
maintenance et blocage de magasins (super admin). Pas de paiement in-app.

## Checklist nouveau client

### 1. Marque
- [ ] `lib/core/constants/app_info.dart` : `appName`, `contactEmail` (utilisé par l'API Open Food Facts)
- [ ] `web/index.html` : `<title>`, `description`, `apple-mobile-web-app-title`
- [ ] `web/manifest.json` : `name`, `short_name`, `description`, `background_color`, `theme_color`
- [ ] `web/firebase-messaging-sw.js` et `functions/index.js` : constante `APP_NAME`
- [ ] `lib/core/theme/app_theme.dart` : couleurs (accent vert `#3F6B2B` par défaut), polices
- [ ] `pubspec.yaml` : `description` ; section `flutter_launcher_icons` (couleurs)

### 2. Visuels
- [ ] `assets/images/logo.png` : logo du client (fond transparent, format paysage)
- [ ] `assets/images/icon.png` : icône carrée 512×512, puis `dart run flutter_launcher_icons`
  (régénère `web/icons/Icon-*.png` et `web/favicon.png`)
- [ ] Icônes de notification : déposer un PNG transparent dans `assets/images/notif_source.png`
  puis `dart run tool/gen_notif_icons.dart` (régénère `web/icons/notification-*.png`)
- [ ] Optionnel : vidéo d'ouverture `assets/videos/intro.mp4` (sans vidéo, l'intro passe directement à l'accueil)
- [ ] Optionnel : images de catégories dans `assets/images/categories/` (voir le README.txt du dossier)

### 3. Firebase (un projet par client)
1. https://console.firebase.google.com/ → « Ajouter un projet » (plan Blaze, requis pour les Functions)
2. Activer : **Authentication** (Google + Email), **Firestore**, **Storage**, **Functions**, **Cloud Messaging**
3. Ajouter une **Web app** dans Project Settings
4. Cloud Messaging → Web configuration → générer une **clé VAPID**
5. Remplacer les `TODO_*` dans :
   - `lib/firebase_options.dart` (ou `flutterfire configure --platforms=web`)
   - `web/firebase-messaging-sw.js` (mêmes valeurs)
   - `lib/core/constants/fcm.dart` (clé VAPID)
   - `.firebaserc` (projectId)
6. Déployer règles, index et functions :
   ```powershell
   cd functions; npm install; cd ..
   firebase deploy --only firestore,storage,functions
   ```
7. Créer le compte super admin : dans Firestore, `users/{uid}` → `role: "superadmin"` (à la main, jamais depuis l'app)

## Développement

```powershell
flutter config --enable-web
flutter pub get
dart run build_runner build --delete-conflicting-outputs  # freezed / riverpod / json
flutter run -d chrome
```

⚠️ **HTTPS requis** pour la caméra et le Web Push. `localhost` est considéré comme sécurisé en dev ;
en prod, Firebase Hosting sert en HTTPS par défaut.

## Build de prod

```powershell
flutter build web --release
firebase deploy --only hosting
```
