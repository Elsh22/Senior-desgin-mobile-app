// lib/screens/rgb_camera_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_mjpeg/flutter_mjpeg.dart';
import '../models/camera_config.dart';
import '../theme/app_theme.dart';
import '../widgets/camera_hud_overlay.dart';
import '../widgets/camera_reticle.dart';

/// Full-screen RGB camera feed via ROS web_video_server MJPEG stream.
///
/// Stream URL format:
///   http://<ip>:8080/stream?topic=/usbcam/image_raw&quality=<q>
class RgbCameraScreen extends StatelessWidget {
  const RgbCameraScreen({super.key, required this.config});

  final CameraConfig config;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        _MjpegFeed(streamUrl: config.rgbStreamUrl),
        const CameraReticle(),
        const CameraHudOverlay(
          altitude: '124',
          speed: '42',
          batteryPercent: 84,
          signalDbm: -64,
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
      // Shown while waiting for the first frame
      loading: (context) => const _FeedLoadingState(label: 'RGB'),
      // Shown when the stream errors or is unreachable
      error: (context, error, stack) => _FeedErrorState(
        label: 'RGB',
        streamUrl: streamUrl,
      ),
    );
  }
}

// ── Shared loading / error states ─────────────────────────────────────────────

class _FeedLoadingState extends StatelessWidget {
  const _FeedLoadingState({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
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
              'CONNECTING TO $label STREAM…',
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

class _FeedErrorState extends StatelessWidget {
  const _FeedErrorState({required this.label, required this.streamUrl});

  final String label;
  final String streamUrl;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      padding: const EdgeInsets.all(32),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.videocam_off_rounded,
              color: AppTheme.errorRed.withOpacity(0.7),
              size: 40,
            ),
            const SizedBox(height: 16),
            Text(
              '$label STREAM UNAVAILABLE',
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
