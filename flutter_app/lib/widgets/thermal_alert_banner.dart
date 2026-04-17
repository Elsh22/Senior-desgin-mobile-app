// lib/widgets/thermal_alert_banner.dart

import 'dart:async';

import 'package:flutter/material.dart';
import '../models/thermal_session_state.dart';
import '../services/thermal_session_service.dart';
import '../theme/app_theme.dart';

/// Animated banner that slides down from the top of the thermal feed
/// whenever a new [ThermalAlert] arrives on the service's [alertStream].
///
/// Auto-dismisses after [_visibleDuration]. Tap to dismiss early.
/// If a second alert fires while the banner is still visible it replaces
/// the current one and resets the timer.
class ThermalAlertBanner extends StatefulWidget {
  const ThermalAlertBanner({super.key, required this.service});

  final ThermalSessionService service;

  @override
  State<ThermalAlertBanner> createState() => _ThermalAlertBannerState();
}

class _ThermalAlertBannerState extends State<ThermalAlertBanner>
    with SingleTickerProviderStateMixin {
  static const Duration _animDuration   = Duration(milliseconds: 320);
  static const Duration _visibleDuration = Duration(seconds: 4);

  late final AnimationController _controller;
  late final Animation<Offset> _slide;
  late final Animation<double>  _fade;

  StreamSubscription<ThermalAlert>? _sub;
  Timer? _dismissTimer;
  ThermalAlert? _current;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(vsync: this, duration: _animDuration);
    _slide = Tween<Offset>(begin: const Offset(0, -1.2), end: Offset.zero)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _fade = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _sub = widget.service.alertStream.listen(_onAlert);
  }

  void _onAlert(ThermalAlert alert) {
    _dismissTimer?.cancel();
    setState(() => _current = alert);

    // If already visible just reset the timer; otherwise animate in.
    if (_controller.status == AnimationStatus.completed) {
      _scheduleDismiss();
    } else {
      _controller.forward(from: 0).then((_) => _scheduleDismiss());
    }
  }

  void _scheduleDismiss() {
    _dismissTimer = Timer(_visibleDuration, _dismiss);
  }

  void _dismiss() {
    _dismissTimer?.cancel();
    _controller.reverse();
  }

  @override
  void dispose() {
    _dismissTimer?.cancel();
    _sub?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final alert = _current;
    if (alert == null) return const SizedBox.shrink();

    final isAuto    = alert.auto;
    final accent    = isAuto ? const Color(0xFFFF6B35) : const Color(0xFF4FC3F7);
    final iconData  = isAuto
        ? Icons.local_fire_department_rounded
        : Icons.flag_rounded;

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SlideTransition(
        position: _slide,
        child: FadeTransition(
          opacity: _fade,
          child: GestureDetector(
            onTap: _dismiss,
            child: Container(
              margin: const EdgeInsets.fromLTRB(12, 56, 12, 0),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppTheme.surfaceDark.withOpacity(0.97),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: accent.withOpacity(0.6), width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: accent.withOpacity(0.25),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Icon pill
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: accent.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(iconData, color: accent, size: 20),
                  ),
                  const SizedBox(width: 12),

                  // Text content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(children: [
                          Text(
                            isAuto ? 'THERMAL ALERT' : 'MANUAL FLAG',
                            style: AppTheme.labelMicro.copyWith(
                              color: accent,
                              letterSpacing: 1.8,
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
                        ]),
                        const SizedBox(height: 3),
                        Row(children: [
                          Text(
                            'MAX ${alert.maxC.toStringAsFixed(1)}°C',
                            style: AppTheme.labelSmall.copyWith(
                              color: AppTheme.textPrimary,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            '  >  ${alert.thresholdC.toStringAsFixed(1)}°C threshold',
                            style: AppTheme.labelSmall.copyWith(
                              color: AppTheme.textMuted,
                              fontWeight: FontWeight.w400,
                              fontSize: 11,
                            ),
                          ),
                        ]),
                        Text(
                          alert.clipId,
                          style: AppTheme.labelMicro.copyWith(
                            color: AppTheme.textMuted,
                            fontWeight: FontWeight.w400,
                            fontSize: 9,
                            letterSpacing: 0.4,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),

                  // Dismiss X
                  IconButton(
                    onPressed: _dismiss,
                    icon: const Icon(Icons.close_rounded),
                    color: AppTheme.textMuted,
                    iconSize: 18,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}