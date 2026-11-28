import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/pickup_ticket.dart';
import '../../../data/repositories/order_repository.dart';

// ── Constantes partagées ───────────────────────────────────────────────────

/// Nombre maximum de clients pouvant réserver le même créneau de retrait.
/// Dupliqué dans firebase/firestore.rules (slotHasRoom) : changer les deux.
const int kMaxBookingsPerSlot = 2;

const _kDayLabels = {
  'lun': 'Lun', 'mar': 'Mar', 'mer': 'Mer', 'jeu': 'Jeu',
  'ven': 'Ven', 'sam': 'Sam', 'dim': 'Dim',
};

/// Numéro ISO weekday → clé jour
const _kWeekdayToKey = {
  1: 'lun', 2: 'mar', 3: 'mer', 4: 'jeu',
  5: 'ven', 6: 'sam', 7: 'dim',
};

// ── Calcul des créneaux (partagé avec l'accueil) ───────────────────────────

/// « Mer 22/04 »
String slotDateLabel(DateTime date) {
  final d = date.day.toString().padLeft(2, '0');
  final m = date.month.toString().padLeft(2, '0');
  return '${_kDayLabels[_kWeekdayToKey[date.weekday]]} $d/$m';
}

List<String> _buildSlots(String dateLabel, String? start, String? end) {
  if (start == null || end == null) return [];
  final sp = start.split(':');
  final ep = end.split(':');
  if (sp.length < 2 || ep.length < 2) return [];
  final startMins =
      (int.tryParse(sp[0]) ?? 0) * 60 + (int.tryParse(sp[1]) ?? 0);
  final endMins = (int.tryParse(ep[0]) ?? 0) * 60 + (int.tryParse(ep[1]) ?? 0);
  return [
    for (int m = startMins; m < endMins; m += 30)
      '$dateLabel ${(m ~/ 60).toString().padLeft(2, '0')}h${(m % 60).toString().padLeft(2, '0')}',
  ];
}

/// Créneaux de 30 min du jour, matin et après-midi séparés. Aujourd'hui,
/// seuls ceux à au moins 30 min de maintenant sont proposés.
({List<String> morning, List<String> afternoon}) slotsForDate(
    Map<String, dynamic> schedule, DateTime date) {
  final raw = schedule[_kWeekdayToKey[date.weekday]];
  if (raw is! Map || raw['enabled'] != true) {
    return (morning: const [], afternoon: const []);
  }
  final label = slotDateLabel(date);
  var morning = _buildSlots(label, raw['ms'] as String?, raw['me'] as String?);
  var afternoon =
      _buildSlots(label, raw['as'] as String?, raw['ae'] as String?);

  final now = DateTime.now();
  if (date.year == now.year && date.month == now.month && date.day == now.day) {
    final cutoff = now.hour * 60 + now.minute + 30;
    bool keep(String s) {
      final hp = s.split(' ').last.split('h');
      return (int.tryParse(hp[0]) ?? 0) * 60 + (int.tryParse(hp[1]) ?? 0) >=
          cutoff;
    }

    morning = morning.where(keep).toList();
    afternoon = afternoon.where(keep).toList();
  }
  return (morning: morning, afternoon: afternoon);
}

bool _isFull(String slot, Map<String, int> bookings) =>
    (bookings[slot] ?? 0) >= kMaxBookingsPerSlot;

/// 7 prochains jours ayant au moins un créneau libre.
List<DateTime> availableDates(
    Map<String, dynamic> schedule, Map<String, int> bookings) {
  final now = DateTime.now();
  final result = <DateTime>[];
  for (var i = 0; i < 7; i++) {
    // DateTime(a, m, j + i) et non add(Duration) : juste au changement d'heure.
    final date = DateTime(now.year, now.month, now.day + i);
    final s = slotsForDate(schedule, date);
    if ([...s.morning, ...s.afternoon].any((slot) => !_isFull(slot, bookings))) {
      result.add(date);
    }
  }
  return result;
}

/// Premier créneau libre des 7 prochains jours (carte magasin de l'accueil).
String? firstAvailableSlot(
    Map<String, dynamic> schedule, Map<String, int> bookings) {
  for (final date in availableDates(schedule, bookings)) {
    final s = slotsForDate(schedule, date);
    for (final slot in [...s.morning, ...s.afternoon]) {
      if (!_isFull(slot, bookings)) return slot;
    }
  }
  return null;
}

// ── Fenêtre de choix du créneau ────────────────────────────────────────────

class WeeklySlotPickerSheet extends ConsumerStatefulWidget {
  const WeeklySlotPickerSheet({
    super.key,
    required this.shopId,
    required this.schedule,
    required this.onSelected,
    this.initialSlot,
  });
  final String shopId;
  final Map<String, dynamic> schedule;
  final ValueChanged<String> onSelected;
  final String? initialSlot;

  @override
  ConsumerState<WeeklySlotPickerSheet> createState() =>
      _WeeklySlotPickerSheetState();
}

class _WeeklySlotPickerSheetState
    extends ConsumerState<WeeklySlotPickerSheet> {
  DateTime? _selectedDate;
  late String? _pendingSlot = widget.initialSlot;

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.of(context).padding.bottom;
    final bookings =
        ref.watch(slotBookingsProvider(widget.shopId)).valueOrNull ?? {};
    final dates = availableDates(widget.schedule, bookings);

    // Jour affiché : celui du créneau déjà choisi, sinon le premier dispo.
    if (_selectedDate == null || !dates.any((d) => _sameDay(d, _selectedDate!))) {
      final pending = _pendingSlot;
      _selectedDate = dates.isEmpty
          ? null
          : dates.firstWhere(
              (d) => pending != null && pending.startsWith(slotDateLabel(d)),
              orElse: () => dates.first,
            );
    }

    final groups = _selectedDate == null
        ? (morning: const <String>[], afternoon: const <String>[])
        : slotsForDate(widget.schedule, _selectedDate!);

    // Le créneau pré-sélectionné est invalidé s'il disparaît ou devient complet.
    if (_pendingSlot != null &&
        (![...groups.morning, ...groups.afternoon].contains(_pendingSlot) ||
            _isFull(_pendingSlot!, bookings))) {
      _pendingSlot = null;
    }

    return ConstrainedBox(
      constraints:
          BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.88),
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 8, 20, bottomPad + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppTheme.lineStrong,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const Text('Créneau de retrait',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500)),
            const SizedBox(height: 4),
            const Text('Quand passez-vous chercher vos courses',
                style: TextStyle(fontSize: 14, color: AppTheme.text2)),
            if (dates.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Column(
                  children: [
                    Icon(LucideIcons300.clock, color: AppTheme.muted),
                    SizedBox(height: 12),
                    Text('Aucun créneau disponible, revenez plus tard',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppTheme.text2)),
                  ],
                ),
              )
            else ...[
              const SizedBox(height: 16),
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: dates.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, i) => _DayChip(
                    label: slotDateLabel(dates[i]),
                    selected: _sameDay(dates[i], _selectedDate!),
                    onTap: () => setState(() {
                      _selectedDate = dates[i];
                      _pendingSlot = null;
                    }),
                  ),
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (title, slots) in [
                        ('Matin', groups.morning),
                        ('Après-midi', groups.afternoon),
                      ])
                        if (slots.isNotEmpty)
                          _SlotGroup(
                            title: title,
                            slots: slots,
                            bookings: bookings,
                            selected: _pendingSlot,
                            onTap: (s) => setState(() => _pendingSlot = s),
                          ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Pressable(
                child: FilledButton.icon(
                  onPressed: _pendingSlot == null
                      ? null
                      : () => widget.onSelected(_pendingSlot!),
                  icon: const Icon(LucideIcons300.check, size: 16),
                  label: _pendingSlot == null
                      ? const Text('Choisissez un créneau')
                      : Text.rich(TextSpan(children: [
                          TextSpan(
                              text: 'Retrait ${_lowerDay(_pendingSlot!)} à '),
                          TextSpan(
                            text: _pendingSlot!.split(' ').last,
                            style: AppTheme.mono(color: Colors.white),
                          ),
                        ])),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// « Lun 23/11 10h00 » → « lun 23/11 ».
  String _lowerDay(String slot) {
    final parts = slot.split(' ');
    return '${parts[0].toLowerCase()} ${parts[1]}';
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip(
      {required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppTheme.fast,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppTheme.text : AppTheme.card,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
                color: selected ? AppTheme.text : AppTheme.lineStrong),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: selected ? AppTheme.card : AppTheme.text,
            ),
          ),
        ),
      );
}

class _SlotGroup extends StatelessWidget {
  const _SlotGroup({
    required this.title,
    required this.slots,
    required this.bookings,
    required this.selected,
    required this.onTap,
  });
  final String title;
  final List<String> slots;
  final Map<String, int> bookings;
  final String? selected;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(title,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.muted)),
              ),
              Text(
                '${slots.length} créneau${slots.length > 1 ? 'x' : ''}',
                style: AppTheme.mono(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: AppTheme.muted),
              ),
            ],
          ),
          const SizedBox(height: 8),
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1.7,
            children: [
              for (final slot in slots)
                _SlotTile(
                  time: slot.split(' ').last,
                  full: _isFull(slot, bookings),
                  selected: slot == selected,
                  onTap: () => onTap(slot),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SlotTile extends StatelessWidget {
  const _SlotTile({
    required this.time,
    required this.full,
    required this.selected,
    required this.onTap,
  });
  final String time;
  final bool full;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Créneau complet : grisé et barré, non sélectionnable.
    return Semantics(
      button: !full,
      selected: selected,
      label: full ? '$time, complet' : time,
      child: GestureDetector(
        onTap: full ? null : onTap,
        child: AnimatedContainer(
          duration: AppTheme.fast,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? AppTheme.accent
                : full
                    ? AppTheme.raised
                    : AppTheme.card,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
                color: selected ? AppTheme.accent : AppTheme.lineStrong),
          ),
          child: Text(
            time,
            style: AppTheme.mono(
              fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
              color: selected
                  ? Colors.white
                  : full
                      ? AppTheme.muted
                      : AppTheme.text,
            ).copyWith(
                decoration: full ? TextDecoration.lineThrough : null),
          ),
        ),
      ),
    );
  }
}
