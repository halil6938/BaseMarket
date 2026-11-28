import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/shrinkable_title.dart';
import '../../../data/models/models.dart';
import '../../../data/repositories/order_repository.dart';
import '../../../core/utils/money.dart';
import '../../../core/theme/app_theme.dart';

/// Récap d'une commande côté client — telle que réellement préparée par le
/// commerçant (quantités/prix finaux, articles retirés, total préparé, code).
/// Ouvert depuis la notification « commande prête ».
class ClientOrderDetailScreen extends ConsumerWidget {
  const ClientOrderDetailScreen({super.key, required this.orderId});
  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(orderProvider(orderId));

    return Scaffold(
      appBar: AppBar(
        title: const ShrinkableTitle('Ma commande'),
        leading: IconButton(
          icon: const Icon(LucideIcons300.arrowLeft),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/'),
        ),
      ),
      body: orderAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Impossible de charger la commande\n$e',
                textAlign: TextAlign.center),
          ),
        ),
        data: (order) {
          if (order == null) {
            return const Center(
              child: Text('Commande introuvable'),
            );
          }
          return _OrderRecap(order: order);
        },
      ),
    );
  }
}

class _OrderRecap extends StatelessWidget {
  const _OrderRecap({required this.order});
  final Order order;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final (statusLabel, statusColor) = _statusInfo(order.status);
    final preparedTotal =
        order.items.fold<double>(0, (s, i) => s + i.effectiveAmount);
    final isReady = order.status == OrderStatus.ready;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // ── Bandeau statut ──
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: statusColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: statusColor.withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              Icon(
                isReady
                    ? LucideIcons300.circleCheck
                    : order.status == OrderStatus.cancelled
                        ? LucideIcons300.circleX
                        : LucideIcons300.hourglass,
                color: statusColor,
                size: 28,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(statusLabel,
                        style: TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 17,
                            color: statusColor)),
                    Text(order.shopName,
                        style: TextStyle(
                            fontSize: 13,
                            color: cs.onSurface.withValues(alpha: 0.7))),
                  ],
                ),
              ),
            ],
          ),
        ),

        // ── Code de retrait (si prête) ──
        if (isReady && order.pickupCode != null) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 18),
            decoration: BoxDecoration(
              color: AppTheme.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.line),
            ),
            child: Column(
              children: [
                const Text('Code de retrait',
                    style: TextStyle(fontSize: 13, color: AppTheme.muted)),
                const SizedBox(height: 4),
                Text(order.pickupCode!,
                    style: AppTheme.mono(fontSize: 40)
                        .copyWith(letterSpacing: 8)),
              ],
            ),
          ),
        ],

        const SizedBox(height: 20),

        // ── Infos retrait ──
        if (order.pickupSlot != null)
          _infoRow(context, LucideIcons300.clock,
              'Créneau de retrait', order.pickupSlot!),
        _infoRow(context, LucideIcons300.calendar, 'Commandé le',
            _formatDate(order.createdAt)),

        const SizedBox(height: 20),
        Text('Détail préparé',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: cs.onSurface.withValues(alpha: 0.55),
            )),
        const SizedBox(height: 8),

        // ── Articles ──
        Card(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                for (final it in order.items) _ItemRow(item: it),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        // ── Total préparé ──
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.line),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              const Expanded(
                child: Text('Total à payer en magasin',
                    style: TextStyle(fontSize: 14, color: AppTheme.text2)),
              ),
              Text(eur(preparedTotal), style: AppTheme.mono(fontSize: 24)),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Le total peut différer de l\'estimation initiale '
          '(${eur(order.totalEstimated)}) selon les '
          'ajustements faits par le commerçant lors de la préparation.',
          style: TextStyle(
              fontSize: 12, color: cs.onSurface.withValues(alpha: 0.55)),
        ),
      ],
    );
  }

  Widget _infoRow(
      BuildContext context, IconData icon, String label, String value) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: cs.onSurface.withValues(alpha: 0.6)),
          const SizedBox(width: 10),
          Text('$label : ',
              style: TextStyle(
                  fontSize: 13, color: cs.onSurface.withValues(alpha: 0.6))),
          Text(value, style: AppTheme.mono(fontSize: 13)),
        ],
      ),
    );
  }

  (String, Color) _statusInfo(OrderStatus status) => switch (status) {
        OrderStatus.pending => ('Commande reçue', AppTheme.text),
        OrderStatus.preparing =>
          ('En cours de préparation', AppTheme.text2),
        OrderStatus.ready => ('Votre commande est prête !', AppTheme.accent),
        OrderStatus.completed => ('Commande récupérée', Colors.grey.shade600),
        OrderStatus.cancelled => ('Commande annulée', Colors.red.shade700),
      };

  String _formatDate(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    final hh = d.hour.toString().padLeft(2, '0');
    final min = d.minute.toString().padLeft(2, '0');
    return '$dd/$mm/${d.year} à ${hh}h$min';
  }
}

/// Ligne d'article du récap : montre la quantité/prix finaux et signale
/// quand le commerçant a modifié la ligne.
class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.item});
  final OrderItem item;

  @override
  Widget build(BuildContext context) {
    final qty = item.finalQty ?? item.qty;
    final modified = (item.finalQty != null && item.finalQty != item.qty) ||
        (item.finalPrice != null && item.finalPrice != item.price);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$qty ×', style: AppTheme.mono(fontSize: 14)),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name,
                    style: const TextStyle(fontWeight: FontWeight.w500)),
                if (modified)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      'Ajusté à la préparation',
                      style: TextStyle(
                          fontSize: 11,
                          color: AppTheme.muted),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(eur(item.effectiveAmount), style: AppTheme.mono(fontSize: 14)),
        ],
      ),
    );
  }
}
