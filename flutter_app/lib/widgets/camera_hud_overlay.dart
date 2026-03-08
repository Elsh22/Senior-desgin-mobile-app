// lib/widgets/camera_hud_overlay.dart

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Transparent HUD overlay that sits above the camera feed.
/// Displays flight telemetry at the corners of the viewport.
class CameraHudOverlay extends StatelessWidget {
  const CameraHudOverlay({
    super.key,
    required this.altitude,
    required this.speed,
    required this.batteryPercent,
    required this.signalDbm,
  });

  final String altitude;
  final String speed;
  final int batteryPercent;
  final int signalDbm;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          // ── Top row: altitude (left) & speed (right) ──────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _HudMetricCard(label: 'Altitude', value: altitude, unit: 'm'),
              _HudMetricCard(
                label: 'Speed',
                value: speed,
                unit: 'km/h',
                alignRight: true,
              ),
            ],
          ),

          const Spacer(),

          // ── Bottom row: battery & signal ───────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _HudBadge(
                icon: Icons.battery_2_bar_outlined,
                label: '$batteryPercent%',
              ),
              const SizedBox(width: 8),
              _HudBadge(
                icon: Icons.signal_cellular_4_bar,
                label: '$signalDbm dBm',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Private sub-widgets ────────────────────────────────────────────────────────

class _HudMetricCard extends StatelessWidget {
  const _HudMetricCard({
    required this.label,
    required this.value,
    required this.unit,
    this.alignRight = false,
  });

  final String label;
  final String value;
  final String unit;
  final bool alignRight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.surfaceOverlay,
        border: Border(
          left: alignRight
              ? BorderSide.none
              : const BorderSide(color: AppTheme.borderMedium, width: 2),
          right: alignRight
              ? const BorderSide(color: AppTheme.borderMedium, width: 2)
              : BorderSide.none,
        ),
      ),
      child: Column(
        crossAxisAlignment:
            alignRight ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: AppTheme.labelMicro.copyWith(color: AppTheme.textMuted),
          ),
          const SizedBox(height: 2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(value, style: AppTheme.hudValue),
              const SizedBox(width: 3),
              Text(unit, style: AppTheme.hudUnit),
            ],
          ),
        ],
      ),
    );
  }
}

class _HudBadge extends StatelessWidget {
  const _HudBadge({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.surfaceOverlay,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppTheme.primary, size: 16),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppTheme.labelSmall.copyWith(color: AppTheme.textPrimary),
          ),
        ],
      ),
    );
  }
}
