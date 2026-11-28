import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_info.dart';

/// Rideau de maintenance affiché à la place de toute l'application quand le
/// super admin a activé le mode maintenance. Seul le super admin y échappe.
class MaintenanceScreen extends StatelessWidget {
  const MaintenanceScreen({super.key, required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: cs.surface,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  AppInfo.logoAsset,
                  width: 220,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 32),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.raised,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.lineStrong),
                  ),
                  child: Column(
                    children: [
                      Icon(LucideIcons300.wrench,
                          size: 48, color: AppTheme.text),
                      const SizedBox(height: 12),
                      Text(
                        'Maintenance en cours',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.text,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        message,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.4,
                          color: AppTheme.text
                              .withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Cette page se mettra à jour automatiquement '
                  'dès la réouverture.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: cs.onSurface.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
