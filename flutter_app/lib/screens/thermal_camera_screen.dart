// lib/screens/thermal_camera_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_mjpeg/flutter_mjpeg.dart';

import '../models/camera_config.dart';
import '../services/thermal_session_service.dart' show ThermalSessionService;
import '../theme/app_theme.dart';
import '../widgets/camera_hud_overlay.dart';
import '../widgets/camera_reticle.dart';
import '../widgets/thermal_alert_banner.dart';
import '../widgets/thermal_session_panel.dart';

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
        const CameraReticle(),
        const CameraHudOverlay(
          altitude: '150',
          speed: '45',
          batteryPercent: 84,
          signalDbm: -64,
        ),
        const Positioned(
          right: 16,
          top: 80,
          bottom: 80,
          child: _ThermalLegend(),
        ),
        ThermalSessionPanel(service: sessionService),
        ThermalAlertBanner(service: sessionService),
      ],
    );
  }
}

class _MjpegFeed extends StatelessWidget {
  const _MjpegFeed({required this.streamUrl});
  final String streamUrl;

  @override
  Widget build(BuildContext context) {
    return Mjpeg(
      stream: streamUrl,
      isLive: true,
      fit: BoxFit.cover,
      loading: (context) => const _ThermalLoadingState(),
      error: (context, error, stack) => _ThermalErrorState(streamUrl: streamUrl),
    );
  }
}

class _ThermalLoadingState extends StatelessWidget {
  const _ThermalLoadingState();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF0A0A1A),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 40,
              height: 40,
              child: CircularProgressIndicator(
                strokeWidth: 1.5,
                color: AppTheme.primary.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'CONNECTING TO THERMAL STREAM…',
              style: AppTheme.labelMicro.copyWith(
                color: AppTheme.textMuted,
                letterSpacing: 2.0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThermalErrorState extends StatelessWidget {
  const _ThermalErrorState({required this.streamUrl});
  final String streamUrl;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF0A0A1A),
      padding: const EdgeInsets.all(32),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.thermostat_rounded,
                color: AppTheme.errorRed.withOpacity(0.7), size: 40),
            const SizedBox(height: 16),
            Text(
              'THERMAL STREAM UNAVAILABLE',
              style: AppTheme.labelMicro.copyWith(
                color: AppTheme.errorRed,
                letterSpacing: 2.0,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              streamUrl,
              textAlign: TextAlign.center,
              style: AppTheme.labelMicro.copyWith(
                color: AppTheme.textMuted,
                fontWeight: FontWeight.w400,
                fontSize: 9,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Check IP in settings ↗',
              style: AppTheme.labelMicro.copyWith(
                color: AppTheme.textMuted,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThermalLegend extends StatelessWidget {
  const _ThermalLegend();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _label('HOT'),
        Container(
          width: 12,
          height: 120,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFFFFFFF),
                Color(0xFFFFFF00),
                Color(0xFFFF0000),
                Color(0xFF0000FF),
              ],
            ),
            border: Border.all(color: AppTheme.borderSubtle),
          ),
        ),
        _label('COLD'),
      ],
    );
  }

  Widget _label(String text) => Text(
        text,
        style: AppTheme.labelMicro.copyWith(color: AppTheme.textMuted, fontSize: 8),
      );
}