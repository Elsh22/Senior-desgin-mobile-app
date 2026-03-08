// lib/widgets/camera_app_bar.dart

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Sticky top header that shows the active camera name, a live-pulse
/// connection indicator, and a settings action button.
class CameraAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CameraAppBar({
    super.key,
    required this.cameraLabel,
    required this.isConnected,
    required this.onSettingsTap,
  });

  final String cameraLabel;
  final bool isConnected;
  final VoidCallback onSettingsTap;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppTheme.backgroundDark.withOpacity(0.85),
      title: Row(
        children: [
          _ConnectionPulse(isConnected: isConnected),
          const SizedBox(width: 10),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: cameraLabel,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                    letterSpacing: 0.2,
                  ),
                ),
                TextSpan(
                  text: isConnected ? '  — Active' : '  — Offline',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: isConnected
                        ? AppTheme.primary.withOpacity(0.8)
                        : AppTheme.errorRed,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          onPressed: onSettingsTap,
          icon: const Icon(Icons.settings_rounded),
          color: AppTheme.textSecondary,
          tooltip: 'Camera settings',
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}

/// Animated pulsing dot that communicates live connection status.
class _ConnectionPulse extends StatefulWidget {
  const _ConnectionPulse({required this.isConnected});

  final bool isConnected;

  @override
  State<_ConnectionPulse> createState() => _ConnectionPulseState();
}

class _ConnectionPulseState extends State<_ConnectionPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();

    _scale = Tween<double>(begin: 1.0, end: 2.2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _opacity = Tween<double>(begin: 0.7, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color =
        widget.isConnected ? AppTheme.primary : AppTheme.errorRed;

    return SizedBox(
      width: 16,
      height: 16,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Pulse ring
          if (widget.isConnected)
            AnimatedBuilder(
              animation: _controller,
              builder: (_, __) => Transform.scale(
                scale: _scale.value,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: color.withOpacity(_opacity.value),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          // Solid core
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ],
      ),
    );
  }
}
