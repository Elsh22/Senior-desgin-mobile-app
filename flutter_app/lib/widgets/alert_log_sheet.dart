// lib/widgets/alert_log_sheet.dart

import 'package:flutter/material.dart';
import '../models/thermal_session_state.dart';
import '../services/thermal_session_service.dart';
import '../theme/app_theme.dart';

/// Bottom sheet listing all alerts received since app launch.
/// Opens via [show] — also clears the unread badge on the session panel.
class AlertLogSheet extends StatelessWidget {
  const AlertLogSheet._({required this.service});

  final ThermalSessionService service;

  static Future<void> show(
    BuildContext context,
    ThermalSessionService service,
  ) {
    service.markAlertsRead();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AlertLogSheet._(service: service),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.65,
      decoration: const BoxDecoration(
        color: AppTheme.surfaceDark,
        border: Border(top: BorderSide(color: AppTheme.borderSubtle)),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // ── Handle bar + header ─────────────────────────────────────────
          Center(
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.borderMedium,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Row(
              children: [
                const Icon(Icons.local_fire_department_rounded,
                    color: AppTheme.primary, size: 20),
                const SizedBox(width: 10),
                Text('Thermal Alerts', style: AppTheme.sectionTitle),
                const Spacer(),
                ListenableBuilder(
                  listenable: service,
                  builder: (_, __) => Text(
                    '${service.alerts.length} total',
                    style: AppTheme.labelMicro.copyWith(
                      color: AppTheme.textMuted,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: AppTheme.borderSubtle, height: 1),

          // ── Alert list ──────────────────────────────────────────────────
          Expanded(
            child: ListenableBuilder(
              listenable: service,
              builder: (_, __) {
                final alerts = service.alerts;
                if (alerts.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.thermostat_rounded,
                            color: AppTheme.textMuted.withOpacity(0.4),
                            size: 40),
                        const SizedBox(height: 12),
                        Text(
                          'NO ALERTS YET',
                          style: AppTheme.labelMicro.copyWith(
                            color: AppTheme.textMuted,
                            letterSpacing: 2.0,
                          ),
                        ),
                      ],
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: alerts.length,
                  separatorBuilder: (_, __) => const Divider(
                    color: AppTheme.borderSubtle,
                    height: 1,
                    indent: 56,
                  ),
                  itemBuilder: (ctx, i) => _AlertTile(alert: alerts[i]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _AlertTile extends StatelessWidget {
  const _AlertTile({required this.alert});

  final ThermalAlert alert;

  @override
  Widget build(BuildContext context) {
    final isAuto = alert.auto;
    final accentColor =
        isAuto ? const Color(0xFFFF6B35) : const Color(0xFF4FC3F7);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: accentColor.withOpacity(0.4)),
            ),
            child: Icon(
              isAuto
                  ? Icons.local_fire_department_rounded
                  : Icons.flag_rounded,
              color: accentColor,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),

          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: accentColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        alert.typeLabel,
                        style: AppTheme.labelMicro.copyWith(
                          color: accentColor,
                          fontSize: 9,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      alert.timeLabel,
                      style: AppTheme.labelMicro.copyWith(
                        color: AppTheme.textMuted,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                // Temperatures
                Row(
                  children: [
                    _TempBadge(
                        label: 'MAX',
                        value: alert.maxC,
                        color: const Color(0xFFFF6B35)),
                    if (alert.centerC != null) ...[
                      const SizedBox(width: 6),
                      _TempBadge(
                          label: 'CTR',
                          value: alert.centerC!,
                          color: AppTheme.textSecondary),
                    ],
                    if (alert.minC != null) ...[
                      const SizedBox(width: 6),
                      _TempBadge(
                          label: 'MIN',
                          value: alert.minC!,
                          color: AppTheme.textMuted),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  alert.clipId,
                  style: AppTheme.labelMicro.copyWith(
                    color: AppTheme.textMuted,
                    fontWeight: FontWeight.w400,
                    fontSize: 9,
                    letterSpacing: 0.5,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TempBadge extends StatelessWidget {
  const _TempBadge(
      {required this.label, required this.value, required this.color});

  final String label;
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Text(
        '$label ',
        style: AppTheme.labelMicro.copyWith(color: color.withOpacity(0.7), fontSize: 9),
      ),
      Text(
        '${value.toStringAsFixed(1)}°C',
        style: AppTheme.labelMicro.copyWith(
            color: color, fontWeight: FontWeight.w700, fontSize: 11),
      ),
    ]);
  }
}