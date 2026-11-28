import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/models.dart';
import '../../../data/repositories/order_repository.dart';
import 'order_detail_screen.dart';
import '../../../core/utils/money.dart';
import '../../../core/theme/app_theme.dart';

/// Onglet commandes du commerçant : liste en temps réel, groupée par statut.
class MerchantOrdersScreen extends ConsumerWidget {
  const MerchantOrdersScreen({super.key, required this.shopId});
  final String shopId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(activeOrdersProvider(shopId));

    return ordersAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => _ErrorView(message: e.toString()),
      data: (orders) {
        if (orders.isEmpty) return const _EmptyView();

        // Grouper par statut
        final pending =
            orders.where((o) => o.status == OrderStatus.pending).toList();
        final preparing =
            orders.where((o) => o.status == OrderStatus.preparing).toList();
        final ready =
            orders.where((o) => o.status == OrderStatus.ready).toList();

        return ListView(
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: [
            if (pending.isNotEmpty) ...[
              _SectionHeader(
                label: 'Nouvelles (${pending.length})',
                color: AppTheme.text,
                icon: LucideIcons300.bellDot,
              ),
              ...pending.map((o) => _OrderTile(order: o)),
              const SizedBox(height: 8),
            ],
            if (preparing.isNotEmpty) ...[
              _SectionHeader(
                label: 'En préparation (${preparing.length})',
                color: AppTheme.text2,
                icon: LucideIcons300.package,
              ),
              ...preparing.map((o) => _OrderTile(order: o)),
              const SizedBox(height: 8),
            ],
            if (ready.isNotEmpty) ...[
              _SectionHeader(
                label: 'Prêtes au retrait (${ready.length})',
                color: AppTheme.accent,
                icon: LucideIcons300.circleCheck,
              ),
              ...ready.map((o) => _OrderTile(order: o)),
            ],
          ],
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Tuile d'une commande
// ---------------------------------------------------------------------------

class _OrderTile extends StatelessWidget {
  const _OrderTile({required this.order});
  final Order order;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final statusColor = _statusColor(order.status);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => OrderDetailScreen(order: order),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Indicateur couleur
              Container(
                width: 4,
                height: 56,
                decoration: BoxDecoration(
                  color: statusColor,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 12),

              // Infos principales
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.customerName ?? 'Client',
                      style: const TextStyle(
                          fontWeight: FontWeight.w500, fontSize: 15),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      order.customerPhone,
                      style: TextStyle(
                          fontSize: 12,
                          color: cs.onSurface.withValues(alpha: 0.6)),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(LucideIcons300.shoppingBag,
                            size: 13,
                            color: cs.onSurface.withValues(alpha: 0.5)),
                        const SizedBox(width: 4),
                        Text(
                          '${order.totalItemCount} article'
                          '${order.totalItemCount > 1 ? 's' : ''}',
                          style: TextStyle(
                              fontSize: 12,
                              color: cs.onSurface.withValues(alpha: 0.6)),
                        ),
                        const SizedBox(width: 12),
                        Icon(LucideIcons300.clock,
                            size: 13,
                            color: cs.onSurface.withValues(alpha: 0.5)),
                        const SizedBox(width: 4),
                        Text(
                          _formatAge(order.createdAt),
                          style: TextStyle(
                              fontSize: 12,
                              color: cs.onSurface.withValues(alpha: 0.6)),
                        ),
                      ],
                    ),
                    if (order.pickupSlot != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Row(children: [
                          Icon(LucideIcons300.clock,
                              size: 13, color: AppTheme.accent),
                          const SizedBox(width: 4),
                          Text(
                            'Retrait ${order.pickupSlot}',
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppTheme.accent),
                          ),
                        ]),
                      ),
                  ],
                ),
              ),

              // Total + chevron
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${eur(order.displayTotal)}',
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                      color: cs.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Icon(LucideIcons300.chevronRight,
                      color: cs.onSurface.withValues(alpha: 0.4)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _statusColor(OrderStatus s) => switch (s) {
        OrderStatus.pending => AppTheme.text,
        OrderStatus.preparing => AppTheme.text2,
        OrderStatus.ready => AppTheme.accent,
        _ => Colors.grey,
      };

  String _formatAge(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return "À l'instant";
    if (diff.inMinutes < 60) return '${diff.inMinutes} min';
    return '${diff.inHours} h ${diff.inMinutes % 60} min';
  }
}

// ---------------------------------------------------------------------------
// En-tête de section
// ---------------------------------------------------------------------------

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.label,
    required this.color,
    required this.icon,
  });
  final String label;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 13,
              color: color,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Vues utilitaires
// ---------------------------------------------------------------------------

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(LucideIcons300.inbox,
                size: 72,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.25)),
            const SizedBox(height: 16),
            const Text(
              'Aucune commande en cours',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            const Text(
              'Les nouvelles commandes apparaîtront ici en temps réel.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(LucideIcons300.wifiOff,
                size: 48, color: Theme.of(context).colorScheme.error),
            const SizedBox(height: 12),
            const Text('Impossible de charger les commandes.',
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.w500)),
            const SizedBox(height: 8),
            Text(message,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.error)),
          ],
        ),
      ),
    );
  }
}
