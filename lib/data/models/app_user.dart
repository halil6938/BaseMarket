import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'converters.dart';

part 'app_user.freezed.dart';
part 'app_user.g.dart';

/// Rôle applicatif. Un même compte peut basculer, mais `ownedShopId` fait foi
/// pour l'accès aux fonctions commerçant.
///  - `admin`      : compte maître — campagnes de notifications.
///  - `superadmin` : tout pouvoir d'admin, plus la maintenance du site et le
///                   blocage des magasins.
/// Ces deux rôles sont attribués uniquement à la main via la console Firebase.
enum AppUserRole { client, merchant, admin, superadmin }

/// Profil utilisateur, stock� dans `users/{uid}` (uid = Firebase Auth).
@freezed
sealed class AppUser with _$AppUser {
  const AppUser._();

  const factory AppUser({
    required String uid,
    @Default(AppUserRole.client) AppUserRole role,
    String? displayName,
    String? firstName,
    String? lastName,
    String? phone,
    String? email,

    /// Tokens FCM multi-device. Utile si on bascule sur la strat�gie B (CF).
    @Default(<String>[]) List<String> fcmTokens,

    /// Magasins favoris du client (acc�s rapide au catalogue).
    @Default(<String>[]) List<String> favoriteShops,

    /// shopId poss�d� si ce user est aussi commer�ant. Null sinon.
    String? ownedShopId,
    @NullableTimestampConverter() DateTime? createdAt,
    @NullableTimestampConverter() DateTime? lastSeenAt,
  }) = _AppUser;

  factory AppUser.fromJson(Map<String, dynamic> json) =>
      _$AppUserFromJson(json);

  factory AppUser.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return AppUser.fromJson({...data, 'uid': doc.id});
  }

  Map<String, dynamic> toFirestore() {
    final json = toJson();
    json.remove('uid');
    return json;
  }

  bool get isMerchant => ownedShopId != null;

  /// Compte maître : campagnes de notifications (superadmin inclus).
  bool get isAdmin =>
      role == AppUserRole.admin || role == AppUserRole.superadmin;

  /// Super admin : maintenance du site et blocage des magasins.
  bool get isSuperAdmin => role == AppUserRole.superadmin;

  /// Nom complet reconstitué : "Prénom Nom" si renseignés, sinon [displayName].
  String? get fullName {
    final parts = [firstName, lastName]
        .where((s) => s != null && s.trim().isNotEmpty)
        .join(' ')
        .trim();
    return parts.isNotEmpty ? parts : displayName;
  }
}
