import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/fcm.dart';
import '../../../core/constants/firestore_paths.dart';
import '../../../data/models/models.dart';

// ---------------------------------------------------------------------------
// État d'authentification
// ---------------------------------------------------------------------------

sealed class AuthState {
  const AuthState();
}

class Unauthenticated extends AuthState {
  const Unauthenticated();
}

class Authenticated extends AuthState {
  const Authenticated(this.user);
  final AppUser user;
}

// ---------------------------------------------------------------------------
// Stream Firebase Auth → AuthState
//
// À chaque changement de session (login / logout), on recharge le profil
// AppUser depuis Firestore. Si le document n'existe pas encore (1er login),
// on le crée automatiquement.
// ---------------------------------------------------------------------------

final authStateProvider = StreamProvider<AuthState>((ref) {
  return fb.FirebaseAuth.instance.authStateChanges().asyncMap((fbUser) async {
    if (fbUser == null) return const Unauthenticated();

    // Profil de base (utilisé en fallback si Firestore inaccessible)
    AppUser user = AppUser(
      uid: fbUser.uid,
      displayName: fbUser.displayName,
      email: fbUser.email,
      phone: fbUser.phoneNumber,
      createdAt: DateTime.now(),
      lastSeenAt: DateTime.now(),
    );

    try {
      final doc = await FirebaseFirestore.instance
          .collection(FirestorePaths.users)
          .doc(fbUser.uid)
          .get();

      if (doc.exists) {
        user = AppUser.fromFirestore(doc);
        // Mise à jour non-bloquante (on ne throw pas si ça échoue)
        doc.reference
            .update({'lastSeenAt': FieldValue.serverTimestamp()})
            .ignore();
      } else {
        // Premier login : création du profil utilisateur
        await doc.reference.set(user.toFirestore());
      }

      // Auto-découverte du magasin : si l'utilisateur n'a pas encore de
      // ownedShopId, on cherche un shop dont ownerId == uid.
      if (user.ownedShopId == null) {
        final shopSnap = await FirebaseFirestore.instance
            .collection(FirestorePaths.shops)
            .where('ownerId', isEqualTo: fbUser.uid)
            .limit(1)
            .get();

        if (shopSnap.docs.isNotEmpty) {
          final shopId = shopSnap.docs.first.id;
          doc.reference
              .update({'ownedShopId': shopId})
              .ignore();
          user = user.copyWith(ownedShopId: shopId);
        }
      }
    } catch (_) {
      // Firestore inaccessible ou règles de sécurité : on retourne quand même
      // Authenticated avec les données Firebase Auth (pas de ownedShopId).
    }

    return Authenticated(user);
  });
});

/// uid du compte connecté (null si déconnecté). Les flux Firestore protégés
/// en dépendent : ils repartent de zéro à chaque changement de compte au lieu
/// de resservir une erreur « permission-denied » reçue pendant la déconnexion.
final currentUidProvider = Provider<String?>((ref) {
  final auth = ref.watch(authStateProvider).valueOrNull;
  return auth is Authenticated ? auth.user.uid : null;
});

// ---------------------------------------------------------------------------
// Actions d'authentification
// ---------------------------------------------------------------------------

final authActionsProvider = Provider<AuthActions>((ref) => AuthActions());

class AuthActions {
  final fb.FirebaseAuth _auth = fb.FirebaseAuth.instance;

  /// Connexion commerçant : email + mot de passe uniquement.
  /// Les comptes commerçants sont créés par l'admin (pas de self-signup).
  Future<void> signInMerchant({
    required String email,
    required String password,
  }) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Connexion / inscription client via Google (popup web).
  Future<void> signInWithGoogle() async {
    final provider = fb.GoogleAuthProvider()
      ..setCustomParameters({'prompt': 'select_account'});
    final result = await _auth.signInWithPopup(provider);
    if (result.user == null) throw Exception('Connexion Google annulée');
  }

  /// Envoie un email de réinitialisation de mot de passe (client ou
  /// commerçant — Firebase gère la page de saisie du nouveau mot de passe).
  Future<void> sendPasswordResetEmail(String email) async {
    // Sans cela, Firebase envoie l'email en anglais.
    await _auth.setLanguageCode('fr');
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  /// Création de compte client : email + mot de passe.
  Future<void> createClientAccount({
    required String email,
    required String password,
  }) async {
    await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Déconnexion (client et commerçant).
  ///
  /// IMPORTANT : le token FCM est lié au NAVIGATEUR, pas au compte. Sans
  /// nettoyage, le prochain utilisateur connecté sur ce navigateur recevrait
  /// les notifications destinées à l'ancien compte (ex : un client recevant
  /// les alertes « nouvelle commande » du commerçant). On retire donc le
  /// token du profil ET on l'invalide avant de se déconnecter.
  Future<void> signOut() async {
    try {
      final uid = _auth.currentUser?.uid;
      final messaging = FirebaseMessaging.instance;
      final token = await messaging.getToken(vapidKey: kFcmVapidKey);
      if (uid != null && token != null) {
        await FirebaseFirestore.instance
            .collection(FirestorePaths.users)
            .doc(uid)
            .update({
          'fcmTokens': FieldValue.arrayRemove([token]),
        });
      }
      // Invalide le token côté navigateur : un nouveau token sera généré à
      // la prochaine connexion, et les anciens envois vers celui-ci
      // échoueront (puis seront nettoyés par les Cloud Functions).
      await messaging.deleteToken();
    } catch (_) {
      // Le nettoyage des notifications ne doit jamais bloquer la déconnexion.
    }
    await _auth.signOut();
  }

  /// Met à jour le profil client (prénom, nom, téléphone) dans Firestore.
  /// L'email n'est pas modifiable ici (géré par Firebase Auth).
  Future<void> updateClientProfile({
    required String uid,
    required String firstName,
    required String lastName,
    required String phone,
  }) async {
    final displayName = [firstName, lastName]
        .where((s) => s.trim().isNotEmpty)
        .join(' ')
        .trim();
    await FirebaseFirestore.instance
        .collection(FirestorePaths.users)
        .doc(uid)
        .set({
      'firstName': firstName.trim(),
      'lastName': lastName.trim(),
      'phone': phone.trim(),
      if (displayName.isNotEmpty) 'displayName': displayName,
      'lastSeenAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
