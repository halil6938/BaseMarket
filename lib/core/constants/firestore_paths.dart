/// Chemins des collections Firestore centralis�s ici pour �viter les typos.
///
/// Les repositories doivent utiliser ces constantes, jamais de string brut.
class FirestorePaths {
  FirestorePaths._();

  static const String shops = 'shops';
  static const String products = 'products';
  static const String orders = 'orders';
  static const String users = 'users';
  static const String slotCounts = 'slotCounts';
}
