import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/shrinkable_title.dart';
import '../../../data/repositories/shop_repository.dart';
import '../../../core/theme/app_theme.dart';

// ── Jours de la semaine ───────────────────────────────────────────────────────

const _kDays = [
  ('lun', 'Lundi'),
  ('mar', 'Mardi'),
  ('mer', 'Mercredi'),
  ('jeu', 'Jeudi'),
  ('ven', 'Vendredi'),
  ('sam', 'Samedi'),
  ('dim', 'Dimanche'),
];

/// Écran de configuration des horaires hebdomadaires de la boutique.
///
/// Permet de définir, pour chaque jour, un créneau matin et/ou après-midi.
/// Les clients pourront ensuite choisir un créneau de 30 min dans ces plages.
class ShopSettingsScreen extends ConsumerStatefulWidget {
  const ShopSettingsScreen({super.key, required this.shopId});
  final String shopId;

  @override
  ConsumerState<ShopSettingsScreen> createState() =>
      _ShopSettingsScreenState();
}

class _ShopSettingsScreenState extends ConsumerState<ShopSettingsScreen> {
  final Map<String, _DayConfig> _schedule = {};
  bool _initialized = false;
  bool _saving = false;

  // ── Initialisation depuis Firestore ───────────────────────────────────────

  void _initFromData(Map<String, dynamic> data) {
    for (final (key, _) in _kDays) {
      final raw = data[key];
      _schedule[key] = _DayConfig.fromRaw(raw);
    }
    _initialized = true;
  }

  // ── Sauvegarde ────────────────────────────────────────────────────────────

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final payload = <String, dynamic>{};
      for (final (key, _) in _kDays) {
        payload[key] = _schedule[key]!.toMap();
      }
      await ref
          .read(shopRepositoryProvider)
          .setWeeklySchedule(widget.shopId, payload);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Horaires sauvegardés'),
            duration: Duration(seconds: 2),
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Erreur : $e'),
              backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final scheduleAsync =
        ref.watch(shopWeeklyScheduleProvider(widget.shopId));

    return scheduleAsync.when(
      loading: () => const Scaffold(
          body: Center(child: CircularProgressIndicator())),
      error: (e, _) =>
          Scaffold(body: Center(child: Text('Erreur : $e'))),
      data: (data) {
        if (!_initialized) _initFromData(data);
        return _buildScaffold();
      },
    );
  }

  Widget _buildScaffold() {
    return Scaffold(
      appBar: AppBar(title: const ShrinkableTitle('Horaires d\'ouverture')),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        itemCount: _kDays.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (ctx, i) {
          final (key, label) = _kDays[i];
          return _DayCard(
            label: label,
            config: _schedule[key]!,
            onChanged: (updated) =>
                setState(() => _schedule[key] = updated),
          );
        },
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.fromLTRB(
            16, 8, 16, MediaQuery.of(context).padding.bottom + 16),
        child: FilledButton.icon(
          onPressed: _saving ? null : _save,
          icon: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(LucideIcons300.save),
          label: Text(_saving ? 'Enregistrement…' : 'Sauvegarder les horaires'),
          style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52)),
        ),
      ),
    );
  }
}

// ── Configuration d'un jour ───────────────────────────────────────────────────

class _DayConfig {
  bool enabled;
  TimeOfDay? morningStart;
  TimeOfDay? morningEnd;
  TimeOfDay? afternoonStart;
  TimeOfDay? afternoonEnd;

  _DayConfig({
    this.enabled = false,
    this.morningStart,
    this.morningEnd,
    this.afternoonStart,
    this.afternoonEnd,
  });

  _DayConfig copyWith({
    bool? enabled,
    TimeOfDay? morningStart,
    TimeOfDay? morningEnd,
    TimeOfDay? afternoonStart,
    TimeOfDay? afternoonEnd,
  }) =>
      _DayConfig(
        enabled: enabled ?? this.enabled,
        morningStart: morningStart ?? this.morningStart,
        morningEnd: morningEnd ?? this.morningEnd,
        afternoonStart: afternoonStart ?? this.afternoonStart,
        afternoonEnd: afternoonEnd ?? this.afternoonEnd,
      );

  Map<String, dynamic> toMap() {
    if (!enabled) return {'enabled': false};
    return {
      'enabled': true,
      if (morningStart != null) 'ms': _fmtTime(morningStart!),
      if (morningEnd != null) 'me': _fmtTime(morningEnd!),
      if (afternoonStart != null) 'as': _fmtTime(afternoonStart!),
      if (afternoonEnd != null) 'ae': _fmtTime(afternoonEnd!),
    };
  }

  static _DayConfig fromRaw(dynamic raw) {
    if (raw == null) return _DayConfig();
    final data = Map<String, dynamic>.from(raw as Map);
    return _DayConfig(
      enabled: data['enabled'] as bool? ?? false,
      morningStart: _parseTime(data['ms'] as String?),
      morningEnd: _parseTime(data['me'] as String?),
      afternoonStart: _parseTime(data['as'] as String?),
      afternoonEnd: _parseTime(data['ae'] as String?),
    );
  }

  static String _fmtTime(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  static TimeOfDay? _parseTime(String? s) {
    if (s == null) return null;
    final parts = s.split(':');
    if (parts.length != 2) return null;
    return TimeOfDay(
      hour: int.tryParse(parts[0]) ?? 0,
      minute: int.tryParse(parts[1]) ?? 0,
    );
  }
}

// ── Carte d'un jour ───────────────────────────────────────────────────────────

class _DayCard extends StatelessWidget {
  const _DayCard({
    required this.label,
    required this.config,
    required this.onChanged,
  });

  final String label;
  final _DayConfig config;
  final ValueChanged<_DayConfig> onChanged;

  Future<void> _pickTime(
    BuildContext context,
    TimeOfDay? current,
    ValueChanged<TimeOfDay> onPicked,
  ) async {
    final result = await showTimePicker(
      context: context,
      initialTime: current ?? const TimeOfDay(hour: 9, minute: 0),
      builder: (ctx, child) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (result != null) onPicked(result);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── En-tête jour + toggle ──
          SwitchListTile(
            value: config.enabled,
            onChanged: (v) => onChanged(config.copyWith(enabled: v)),
            title: Text(
              label,
              style: const TextStyle(
                  fontWeight: FontWeight.w500, fontSize: 16),
            ),
            subtitle: config.enabled
                ? null
                : Text('Fermé',
                    style: TextStyle(
                        color: cs.onSurface.withValues(alpha: 0.4),
                        fontSize: 13)),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
          ),

          if (config.enabled) ...[
            const Divider(height: 1, indent: 16, endIndent: 16),
            Padding(
              padding:
                  const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Matin ──
                  _SlotSection(
                    icon: LucideIcons300.sun,
                    iconColor: AppTheme.text,
                    title: 'Matin',
                    startTime: config.morningStart,
                    endTime: config.morningEnd,
                    onStartTap: () => _pickTime(
                      context,
                      config.morningStart,
                      (t) => onChanged(config.copyWith(morningStart: t)),
                    ),
                    onEndTap: () => _pickTime(
                      context,
                      config.morningEnd,
                      (t) => onChanged(config.copyWith(morningEnd: t)),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ── Après-midi ──
                  _SlotSection(
                    icon: LucideIcons300.sunset,
                    iconColor: AppTheme.text,
                    title: 'Après-midi',
                    startTime: config.afternoonStart,
                    endTime: config.afternoonEnd,
                    onStartTap: () => _pickTime(
                      context,
                      config.afternoonStart,
                      (t) => onChanged(config.copyWith(afternoonStart: t)),
                    ),
                    onEndTap: () => _pickTime(
                      context,
                      config.afternoonEnd,
                      (t) => onChanged(config.copyWith(afternoonEnd: t)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Section matin / après-midi ────────────────────────────────────────────────

class _SlotSection extends StatelessWidget {
  const _SlotSection({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.startTime,
    required this.endTime,
    required this.onStartTap,
    required this.onEndTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final TimeOfDay? startTime;
  final TimeOfDay? endTime;
  final VoidCallback onStartTap;
  final VoidCallback onEndTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Icon(icon, size: 16, color: iconColor),
          const SizedBox(width: 6),
          Text(title,
              style: const TextStyle(
                  fontWeight: FontWeight.w500, fontSize: 13)),
        ]),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _TimeTile(
                label: 'Ouverture',
                time: startTime,
                onTap: onStartTap,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text('–',
                  style: TextStyle(
                      fontSize: 18,
                      color:
                          Theme.of(context).colorScheme.onSurface)),
            ),
            Expanded(
              child: _TimeTile(
                label: 'Fermeture',
                time: endTime,
                onTap: onEndTap,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ── Tuile heure ───────────────────────────────────────────────────────────────

class _TimeTile extends StatelessWidget {
  const _TimeTile(
      {required this.label, required this.time, required this.onTap});

  final String label;
  final TimeOfDay? time;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final hasTime = time != null;
    final display = hasTime
        ? '${time!.hour.toString().padLeft(2, '0')}h${time!.minute.toString().padLeft(2, '0')}'
        : '--h--';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: hasTime
              ? cs.primaryContainer
              : cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hasTime
                ? cs.primary.withValues(alpha: 0.35)
                : cs.outline.withValues(alpha: 0.25),
          ),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                  fontSize: 10,
                  color: cs.onSurface.withValues(alpha: 0.5)),
            ),
            const SizedBox(height: 4),
            Text(
              display,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 17,
                color: hasTime
                    ? cs.onPrimaryContainer
                    : cs.onSurface.withValues(alpha: 0.35),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
