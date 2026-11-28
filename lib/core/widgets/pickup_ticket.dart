import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';

import '../theme/app_theme.dart';

/// Créneau de retrait présenté comme un ticket (encoches sur les côtés),
/// repris en haut du magasin, de la liste produits et du panier.
class PickupTicket extends StatelessWidget {
  const PickupTicket({
    super.key,
    required this.slot,
    required this.onTap,
    this.color = AppTheme.card,
  });

  /// « Lun 23/11 10h00 », ou null tant qu'aucun créneau n'est choisi.
  final String? slot;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final s = slot;
    return Material(
      color: color,
      shape: const _TicketShape(),
      child: InkWell(
        onTap: onTap,
        customBorder: const _TicketShape(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              const Icon(LucideIcons300.clock, size: 20, color: AppTheme.accent),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Votre retrait',
                        style: TextStyle(fontSize: 12, color: AppTheme.muted)),
                    s == null
                        ? const Text('À choisir',
                            style: TextStyle(fontSize: 15, color: AppTheme.text2))
                        : Text(formatSlot(s), style: AppTheme.mono()),
                  ],
                ),
              ),
              const SizedBox(
                height: 36,
                child: DashedLine(axis: Axis.vertical),
              ),
              const SizedBox(width: 12),
              Text(
                s == null ? 'Choisir' : 'Modifier',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.accent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// « Lun 23/11 10h00 » → « Lun 23/11 · 10h00 ».
String formatSlot(String slot) {
  final i = slot.lastIndexOf(' ');
  return i < 0 ? slot : '${slot.substring(0, i)} · ${slot.substring(i + 1)}';
}

/// Trait pointillé fin (séparateur du ticket et de la carte magasin).
class DashedLine extends StatelessWidget {
  const DashedLine({super.key, this.axis = Axis.horizontal});
  final Axis axis;

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: _DashPainter(axis),
        size: axis == Axis.horizontal
            ? const Size(double.infinity, 1)
            : const Size(1, double.infinity),
      );
}

class _DashPainter extends CustomPainter {
  const _DashPainter(this.axis);
  final Axis axis;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.lineStrong
      ..strokeWidth = 1;
    final length = axis == Axis.horizontal ? size.width : size.height;
    for (var d = 0.0; d < length; d += 7) {
      final end = (d + 4).clamp(0, length).toDouble();
      if (axis == Axis.horizontal) {
        canvas.drawLine(Offset(d, 0.5), Offset(end, 0.5), paint);
      } else {
        canvas.drawLine(Offset(0.5, d), Offset(0.5, end), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.axis != axis;
}

/// Rectangle arrondi avec une encoche demi-cercle de chaque côté.
class _TicketShape extends ShapeBorder {
  const _TicketShape();

  static const _radius = Radius.circular(12);
  static const _notch = 8.0;

  Path _path(Rect rect) => Path.combine(
        PathOperation.difference,
        Path()..addRRect(RRect.fromRectAndRadius(rect, _radius)),
        Path()
          ..addOval(Rect.fromCircle(center: rect.centerLeft, radius: _notch))
          ..addOval(Rect.fromCircle(center: rect.centerRight, radius: _notch)),
      );

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => _path(rect);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => _path(rect);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    canvas.drawPath(
      _path(rect.deflate(0.5)),
      Paint()
        ..style = PaintingStyle.stroke
        ..color = AppTheme.line,
    );
  }

  @override
  ShapeBorder scale(double t) => this;
}

/// Léger rétrécissement (0,98) à l'appui.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child});
  final Widget child;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) => Listener(
        onPointerDown: (_) => _set(true),
        onPointerUp: (_) => _set(false),
        onPointerCancel: (_) => _set(false),
        child: AnimatedScale(
          scale: _down ? 0.98 : 1,
          duration: AppTheme.fast,
          child: widget.child,
        ),
      );
}
