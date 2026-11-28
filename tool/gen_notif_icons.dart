// Génère les icônes de notification à partir de assets/images/notif_source.png
// (PNG transparent fourni par le client, non inclus dans l'appli) :
//  - web/icons/notification-192.png : le visuel sur fond transparent
//  - web/icons/notification-badge.png : silhouette blanche (badge Android)
//
// Lancement : dart run tool/gen_notif_icons.dart
import 'dart:io';
import 'package:image/image.dart' as img;

void main() {
  final bytes = File('assets/images/notif_source.png').readAsBytesSync();
  final decoded = img.decodePng(bytes);
  if (decoded == null) {
    stderr.writeln('Décodage notif_source.png impossible');
    exit(1);
  }

  // Déjà en RGBA (fond transparent) : pas de détourage nécessaire.
  var im = decoded.convert(numChannels: 4);

  // Recadre sur le visuel, puis prépare un canvas carré avec marge.
  im = img.trim(im, mode: img.TrimMode.transparent);
  final side = (im.width > im.height ? im.width : im.height);
  final pad = (side * 0.10).round();
  final canvasSize = side + pad * 2;
  final dstX = (canvasSize - im.width) ~/ 2;
  final dstY = (canvasSize - im.height) ~/ 2;

  // Canvas carré transparent (le visuel en couleur sur fond transparent).
  final canvas =
      img.Image(width: canvasSize, height: canvasSize, numChannels: 4);
  img.compositeImage(canvas, im, dstX: dstX, dstY: dstY);

  // (1) Grande icône couleur, fond transparent.
  final icon = img.copyResize(canvas,
      width: 192, height: 192, interpolation: img.Interpolation.cubic);
  File('web/icons/notification-192.png').writeAsBytesSync(img.encodePng(icon));

  // (2) Badge barre d'état : silhouette blanche sur transparent (Android force
  //     le monochrome).
  final badge = img.copyResize(canvas, width: 96, height: 96);
  for (final p in badge) {
    if (p.a > 40) {
      p
        ..r = 255
        ..g = 255
        ..b = 255
        ..a = 255;
    } else {
      p
        ..r = 0
        ..g = 0
        ..b = 0
        ..a = 0;
    }
  }
  File('web/icons/notification-badge.png').writeAsBytesSync(img.encodePng(badge));

  stdout.writeln('OK : notification-192.png (couleur/fond transparent) '
      '+ notification-badge.png (silhouette)');
}
