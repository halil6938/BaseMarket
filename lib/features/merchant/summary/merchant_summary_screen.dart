import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/models.dart';
import '../../../data/repositories/order_repository.dart';
import '../orders_inbox/order_detail_screen.dart';
import '../../../core/utils/money.dart';
import '../../../core/theme/app_theme.dart';

/// Découpage temporel de l'historique.
enum _Period { day, week, month }

/// Historique des commandes reçues par le commerçant, avec le total
/// regroupé par jour, par semaine ou par mois (12 derniers mois).
/// Chaque période se déplie pour voir les clients et ouvrir le détail de
/// leur commande. Les commandes annulées sont exclues des totaux.
class MerchantSummaryScreen extends ConsumerStatefulWidget {
  const MerchantSummaryScreen({super.key, required this.shopId});
  final String shopId;

  @override
  ConsumerState<MerchantSummaryScreen> createState() =>
      _MerchantSummaryScreenState();
}

class _MerchantSummaryScreenState extends ConsumerState<MerchantSummaryScreen> {
  _Period _period = _Period.day;

  // ── Regroupement ──────────────────────────────────────────────────────────

  /// Date de référence du groupe auquel appartient [d] :
  /// début du jour, du lundi de la semaine, ou du mois.
  DateTime _bucketOf(DateTime d) => switch (_period) {
    _Period.day => DateTime(d.year, d.month, d.day),
    _Period.week => DateTime(
      d.year,
      d.month,
      d.day,
    ).subtract(Duration(days: d.weekday - 1)),
    _Period.month => DateTime(d.year, d.month),
  };

  String _labelOf(DateTime d) {
    const jours = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];
    const mois = [
      'janvier',
      'février',
      'mars',
      'avril',
      'mai',
      'juin',
      'juillet',
      'août',
      'septembre',
      'octobre',
      'novembre',
      'décembre',
    ];
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');

    switch (_period) {
      case _Period.day:
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        if (d == today) return 'Aujourd\'hui';
        if (d == today.subtract(const Duration(days: 1))) return 'Hier';
        return '${jours[d.weekday - 1]} $dd/$mm';
      case _Period.week:
        final end = d.add(const Duration(days: 6));
        final ed = end.day.toString().padLeft(2, '0');
        final em = end.month.toString().padLeft(2, '0');
        return 'Semaine du $dd/$mm au $ed/$em';
      case _Period.month:
        return '${mois[d.month - 1]} ${d.year}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final ordersAsync = ref.watch(shopOrdersHistoryProvider(widget.shopId));

    return ordersAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Impossible de charger l\'historique.\n$e',
            textAlign: TextAlign.center,
            style: TextStyle(color: cs.error, fontSize: 13),
          ),
        ),
      ),
      data: (allOrders) {
        // Les commandes annulées ne comptent pas dans le chiffre d'affaires.
        final orders = allOrders
            .where((o) => o.status != OrderStatus.cancelled)
            .toList();

        // Regroupement par période.
        final buckets = <DateTime, List<Order>>{};
        for (final o in orders) {
          buckets.putIfAbsent(_bucketOf(o.createdAt), () => []).add(o);
        }
        final keys = buckets.keys.toList()..sort((a, b) => b.compareTo(a));

        final grandTotal = orders.fold<double>(0, (s, o) => s + o.displayTotal);

        return Column(
          children: [
            // ── Sélecteur de période ──
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: SegmentedButton<_Period>(
                segments: const [
                  ButtonSegment(value: _Period.day, label: Text('Jour')),
                  ButtonSegment(value: _Period.week, label: Text('Semaine')),
                  ButtonSegment(value: _Period.month, label: Text('Mois')),
                ],
                selected: {_period},
                onSelectionChanged: (s) => setState(() => _period = s.first),
              ),
            ),

            // ── Total global ──
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cs.primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total sur 12 mois',
                        style: TextStyle(
                          fontSize: 12,
                          color: cs.onPrimaryContainer.withValues(alpha: 0.75),
                        ),
                      ),
                      Text(
                        '${orders.length} commande'
                        '${orders.length > 1 ? 's' : ''}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: cs.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '${eur(grandTotal)}',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w500,
                      color: cs.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // ── Détail par période ──
            Expanded(
              child: keys.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            LucideIcons300.receipt,
                            size: 56,
                            color: cs.onSurface.withValues(alpha: 0.3),
                          ),
                          const SizedBox(height: 12),
                          const Text('Aucune commande sur la période.'),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      itemCount: keys.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, i) {
                        final key = keys[i];
                        final list = buckets[key]!;
                        final total = list.fold<double>(
                          0,
                          (s, o) => s + o.displayTotal,
                        );
                        final articles = list.fold<int>(
                          0,
                          (s, o) => s + o.totalItemCount,
                        );

                        return Card(
                          margin: EdgeInsets.zero,
                          clipBehavior: Clip.antiAlias,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Theme(
                            // Supprime les traits de séparation par défaut
                            data: Theme.of(
                              context,
                            ).copyWith(dividerColor: Colors.transparent),
                            child: ExpansionTile(
                              // La période du haut est ouverte d'emblée.
                              initiallyExpanded: i == 0,
                              tilePadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 6,
                              ),
                              title: Text(
                                _labelOf(key),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              subtitle: Text(
                                '${list.length} commande'
                                '${list.length > 1 ? 's' : ''} · '
                                '$articles article${articles > 1 ? 's' : ''}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: cs.onSurface.withValues(alpha: 0.6),
                                ),
                              ),
                              trailing: Text(
                                '${eur(total)}',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: cs.primary,
                                ),
                              ),
                              children: [
                                const Divider(height: 1),
                                ...list.map((o) => _OrderRow(order: o)),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Ligne « client » dans une période dépliée
// ---------------------------------------------------------------------------

class _OrderRow extends StatelessWidget {
  const _OrderRow({required this.order});
  final Order order;

  (String, Color) _statusInfo(BuildContext ctx, OrderStatus s) => switch (s) {
    OrderStatus.pending => ('Nouvelle', AppTheme.text),
    OrderStatus.preparing => ('En préparation', AppTheme.text2),
    OrderStatus.ready => ('Prête', AppTheme.accent),
    OrderStatus.completed => ('Retirée', Colors.grey.shade600),
    OrderStatus.cancelled => ('Annulée', Colors.red.shade700),
  };

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final (label, color) = _statusInfo(context, order.status);
    final d = order.createdAt;
    final hh = d.hour.toString().padLeft(2, '0');
    final mn = d.minute.toString().padLeft(2, '0');
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    final name = (order.customerName?.trim().isNotEmpty ?? false)
        ? order.customerName!.trim()
        : 'Client';

    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      leading: CircleAvatar(
        radius: 16,
        backgroundColor: cs.secondaryContainer,
        child: Text(
          name.characters.first.toUpperCase(),
          style: TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 13,
            color: cs.onSecondaryContainer,
          ),
        ),
      ),
      title: Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
      ),
      subtitle: Text(
        '$dd/$mm à ${hh}h$mn · ${order.totalItemCount} article'
        '${order.totalItemCount > 1 ? 's' : ''} · $label',
        style: TextStyle(fontSize: 11.5, color: color),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${eur(order.displayTotal)}',
            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
          ),
          const SizedBox(width: 4),
          Icon(
            LucideIcons300.chevronRight,
            size: 18,
            color: cs.onSurface.withValues(alpha: 0.4),
          ),
        ],
      ),
      // Ouvre le détail complet de la commande (articles, code de retrait…).
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => OrderDetailScreen(order: order)),
      ),
    );
  }
}
