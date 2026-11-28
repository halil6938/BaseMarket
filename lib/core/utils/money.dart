import 'package:intl/intl.dart';

final _eur = NumberFormat.currency(locale: 'fr_FR', symbol: '€');

/// Prix au format français : 2.9 → « 2,90 € ».
// Espace fine insécable remplacée par une insécable classique : la police
// des tickets PDF ne connaît pas U+202F.
String eur(num amount) => _eur.format(amount).replaceAll('\u202f', '\u00a0');
