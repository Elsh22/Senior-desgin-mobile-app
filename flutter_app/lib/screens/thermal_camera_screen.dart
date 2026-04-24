// lib/screens/thermal_camera_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_mjpeg/flutter_mjpeg.dart';

import '../models/camera_config.dart';
import '../services/thermal_session_service.dart' show ThermalSessionService;
import '../theme/app_theme.dart';
import '../widgets/camera_reticle.dart';
import '../widgets/thermal_alert_banner.dart';

/// Full-screen thermal feed with alert banner overlay.
/// Session panel has moved to the side rail — no fake HUD data.
class ThermalCameraScreen extends StatelessWidget {
  const ThermalCameraScreen({
    super.key,
    required this.config,
    required this.sessionService,
  });

  final CameraConfig config;
  final ThermalSessionService sessionService;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        _MjpegFeed(streamUrl: config.thermalStreamUrl),

        // Vignette
        IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 1.2,
                colors: [Colors.transparent, Colors.black.withOpacity(0.4)],
              ),
            ),
            child: const SizedBox.expand(),
          ),
        ),

        const CameraReticle(),

        // Compact thermal colour scale — bottom-left corner pill
        const Positioned(
          left: 12,
          bottom: 12,
          child: _ThermalLegendPill(),
        ),

        // Session status micro-bar at top edge
        Positioned(
          top: 0, left: 0, right: 0,
          child: _ThermalStatusLine(service: sessionService),
        ),

        // Alert banner slides down on new alerts
        ThermalAlertBanner(service: sessionService),
      ],
    );
  }
}

// ── MJPEG feed ────────────────────────────────────────────────────────────────

class _MjpegFeed extends StatelessWidget {
  const _MjpegFeed({required this.streamUrl});
  final String streamUrl;

  @override
  Widget build(BuildContext context) {
    return Mjpeg(
      stream: streamUrl,
      isLive: true,
      fit: BoxFit.cover,
      loading: (context) => const _ThermalPlaceholder(),
      error: (context, error, stack) =>
          _ThermalError(streamUrl: streamUrl),
    );
  }
}

// ── Loading / error ───────────────────────────────────────────────────────────

class _ThermalPlaceholder extends StatelessWidget {
  const _ThermalPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF050510),
      child: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(
            width: 32, height: 32,
            child: CircularProgressIndicator(
              strokeWidth: 1.0,
              color: AppTheme.primary.withOpacity(0.5),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'CONNECTING  IR',
            style: AppTheme.labelMicro.copyWith(
              color: AppTheme.textMuted,
              letterSpacing: 3.0,
            ),
          ),
        ]),
      ),
    );
  }
}

class _ThermalError extends StatelessWidget {
  const _ThermalError({required this.streamUrl});
  final String streamUrl;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF050510),
      child: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.thermostat_rounded,
              color: AppTheme.errorRed.withOpacity(0.5), size: 32),
          const SizedBox(height: 12),
          Text(
            'IR  UNAVAILABLE',
            style: AppTheme.labelMicro.copyWith(
              color: AppTheme.errorRed,
              letterSpacing: 3.0,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            streamUrl,
            style: AppTheme.labelMicro.copyWith(
              color: AppTheme.textMuted.withOpacity(0.5),
              fontWeight: FontWeight.w400,
              fontSize: 8,
            ),
          ),
        ]),
      ),
    );
  }
}

// ── Compact thermal legend pill ───────────────────────────────────────────────

class _ThermalLegendPill extends StatelessWidget {
  const _ThermalLegendPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.55),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppTheme.borderSubtle),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        // Gradient bar
        Container(
          width: 6,
          height: 48,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(3),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFFFFFFF),
                Color(0xFFFFAA00),
                Color(0xFFFF2200),
                Color(0xFF0000CC),
              ],
            ),
          ),
        ),
        const SizedBox(width: 5),
        Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('H', style: AppTheme.labelMicro.copyWith(
              color: AppTheme.textMuted, fontSize: 7)),
            const SizedBox(height: 28),
            Text('L', style: AppTheme.labelMicro.copyWith(
              color: AppTheme.textMuted, fontSize: 7)),
          ],
        ),
      ]),
    );
  }
}

// ── Thermal status line at top of feed ───────────────────────────────────────

class _ThermalStatusLine extends StatelessWidget {
  const _ThermalStatusLine({required this.service});

  final ThermalSessionService service;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: service,
      builder: (_, __) {
        final s = service.session;
        final active = s.active;
        final color = active ? AppTheme.primary : AppTheme.textMuted;

        return Container(
          height: 20,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withOpacity(0.65),
                Colors.transparent,
              ],
            ),
          ),
          child: Row(children: [
            Text(
              'IR',
              style: AppTheme.labelMicro.copyWith(
                color: AppTheme.textMuted,
                fontSize: 8,
                letterSpacing: 2.0,
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 5, height: 5,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                boxShadow: active
                    ? [BoxShadow(color: color.withOpacity(0.7), blurRadius: 4)]
                    : null,
              ),
            ),
            const SizedBox(width: 5),
            Text(
              active ? 'REC  ${s.durationLabel}' : 'STANDBY',
              style: AppTheme.labelMicro.copyWith(
                color: color,
                fontSize: 8,
                letterSpacing: 1.5,
              ),
            ),
            if (active && s.alertCount > 0) ...[
              const SizedBox(width: 8),
              Text(
                '${s.alertCount} ALERTS',
                style: AppTheme.labelMicro.copyWith(
                  color: const Color(0xFFFF6B35),
                  fontSize: 8,
                ),
              ),
            ],
          ]),
        );
      },
    );
  }
}