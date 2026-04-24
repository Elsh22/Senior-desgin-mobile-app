// lib/screens/rgb_camera_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_mjpeg/flutter_mjpeg.dart';
import '../models/camera_config.dart';
import '../theme/app_theme.dart';
import '../widgets/camera_reticle.dart';

/// Full-screen RGB feed — no fake HUD data.
class RgbCameraScreen extends StatelessWidget {
  const RgbCameraScreen({super.key, required this.config});

  final CameraConfig config;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        _MjpegFeed(streamUrl: config.rgbStreamUrl),
        const _Vignette(),
        const CameraReticle(),
        // Thin status line at top edge
        const Positioned(
          top: 0, left: 0, right: 0,
          child: _StatusLine(label: 'RGB'),
        ),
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
      loading: (context) => const _FeedPlaceholder(label: 'RGB'),
      error: (context, error, stack) =>
          _FeedError(label: 'RGB', url: streamUrl),
    );
  }
}

// ── Shared feed states ────────────────────────────────────────────────────────

class _FeedPlaceholder extends StatelessWidget {
  const _FeedPlaceholder({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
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
            'CONNECTING  $label',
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

class _FeedError extends StatelessWidget {
  const _FeedError({required this.label, required this.url});
  final String label;
  final String url;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      child: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.videocam_off_rounded,
              color: AppTheme.errorRed.withOpacity(0.5), size: 32),
          const SizedBox(height: 12),
          Text(
            '$label  UNAVAILABLE',
            style: AppTheme.labelMicro.copyWith(
              color: AppTheme.errorRed,
              letterSpacing: 3.0,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            url,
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

// ── Subtle vignette overlay ───────────────────────────────────────────────────

class _Vignette extends StatelessWidget {
  const _Vignette();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.2,
            colors: [
              Colors.transparent,
              Colors.black.withOpacity(0.45),
            ],
          ),
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

// ── Thin top status line ──────────────────────────────────────────────────────

class _StatusLine extends StatelessWidget {
  const _StatusLine({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 20,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withOpacity(0.6),
            Colors.transparent,
          ],
        ),
      ),
      child: Row(children: [
        Text(
          label,
          style: AppTheme.labelMicro.copyWith(
            color: AppTheme.textMuted,
            fontSize: 8,
            letterSpacing: 2.0,
          ),
        ),
      ]),
    );
  }
}