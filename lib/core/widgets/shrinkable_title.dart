import 'package:flutter/material.dart';

/// Titre de barre d'app qui rétrécit plutôt que de se faire couper.
///
/// Un simple `Text` dans un `AppBar` se tronque (« … ») dès que le réglage
/// d'affichage du téléphone (taille de police OU zoom/échelle d'écran)
/// laisse moins de place que prévu. Ce widget réduit la taille du texte pour
/// qu'il tienne toujours sur une ligne, quel que soit le réglage.
class ShrinkableTitle extends StatelessWidget {
  const ShrinkableTitle(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text(text, style: style, maxLines: 1),
    );
  }
}
