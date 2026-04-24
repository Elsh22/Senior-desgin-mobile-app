// lib/widgets/ground_station_rail.dart

import 'package:flutter/material.dart';
import '../models/camera_tab.dart';
import '../models/camera_config.dart';
import '../services/thermal_session_service.dart';
import '../theme/app_theme.dart';
import '../utils/ip_validator.dart';
import 'alert_log_sheet.dart';

class GroundStationRail extends StatelessWidget {
  const GroundStationRail({
    super.key,
    required this.selectedTab,
    required this.onTabSelected,
    required this.sessionService,
    required this.config,
    required this.onConfigSave,
  });

  final CameraTab selectedTab;
  final ValueChanged<CameraTab> onTabSelected;
  final ThermalSessionService sessionService;
  final CameraConfig config;
  final ValueChanged<CameraConfig> onConfigSave;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 76,
      decoration: const BoxDecoration(
        color: AppTheme.backgroundDark,
        border: Border(left: BorderSide(color: AppTheme.borderSubtle, width: 1)),
      ),
      // Use a Column with top scrollable section + fixed bottom section
      child: Column(
        children: [
          // ── Scrollable top section ───────────────────────────────────
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(top: 10, bottom: 8),
              child: Column(
                children: [
                  // Logo
                  const _LogoMark(),
                  const SizedBox(height: 12),
                  const _RailDivider(),
                  const SizedBox(height: 10),

                  // Camera tabs
                  _CamTab(
                    icon: Icons.videocam_rounded,
                    label: 'RGB',
                    selected: selectedTab == CameraTab.rgb,
                    onTap: () => onTabSelected(CameraTab.rgb),
                  ),
                  const SizedBox(height: 6),
                  _CamTab(
                    icon: Icons.thermostat_rounded,
                    label: 'IR',
                    selected: selectedTab == CameraTab.thermal,
                    onTap: () => onTabSelected(CameraTab.thermal),
                  ),
                  const SizedBox(height: 10),
                  const _RailDivider(),
                  const SizedBox(height: 10),

                  // Session controls + temps
                  ListenableBuilder(
                    listenable: sessionService,
                    builder: (_, __) {
                      final onThermal = selectedTab == CameraTab.thermal;
                      final s = sessionService.session;
                      final active = s.active;

                      return Opacity(
                        opacity: onThermal ? 1.0 : 0.35,
                        child: Column(children: [
                          _RailButton(
                            icon: active
                                ? Icons.stop_rounded
                                : Icons.play_arrow_rounded,
                            label: active ? 'STOP' : 'START',
                            color: active
                                ? AppTheme.errorRed
                                : AppTheme.primary,
                            onTap: onThermal
                                ? (active
                                    ? sessionService.stopSession
                                    : sessionService.startSession)
                                : null,
                          ),
                          const SizedBox(height: 6),
                          _RailButton(
                            icon: Icons.flag_rounded,
                            label: 'FLAG',
                            color: const Color(0xFF4FC3F7),
                            onTap: onThermal ? sessionService.flagClip : null,
                          ),
                          const SizedBox(height: 10),
                          if (onThermal) ...[
                            _TempReadout(
                              label: 'MAX',
                              value: s.latestMaxC,
                              color: const Color(0xFFFF6B35),
                            ),
                            const SizedBox(height: 4),
                            _TempReadout(
                              label: 'CTR',
                              value: s.latestCenterC,
                              color: AppTheme.textSecondary,
                            ),
                            const SizedBox(height: 4),
                            _TempReadout(
                              label: 'MIN',
                              value: s.latestMinC,
                              color: const Color(0xFF4FC3F7),
                            ),
                            const SizedBox(height: 10),
                          ],
                          _AlertBadgeButton(service: sessionService),
                        ]),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          // ── Fixed bottom section ─────────────────────────────────────
          const _RailDivider(),
          const SizedBox(height: 8),
          ListenableBuilder(
            listenable: sessionService,
            builder: (_, __) => _ConnectionIndicator(
              connected: sessionService.connected,
            ),
          ),
          const SizedBox(height: 8),
          _RailButton(
            icon: Icons.tune_rounded,
            label: 'SET',
            color: AppTheme.textMuted,
            onTap: () => _SettingsSheet.show(
              context,
              config: config,
              onSave: onConfigSave,
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Sub-widgets
// ─────────────────────────────────────────────────────────────────────────────

class _LogoMark extends StatelessWidget {
  const _LogoMark();

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      const Icon(Icons.device_hub_rounded, color: AppTheme.primary, size: 20),
      const SizedBox(height: 3),
      Text(
        'GCS',
        style: AppTheme.labelMicro
            .copyWith(color: AppTheme.primary, fontSize: 8, letterSpacing: 2.0),
      ),
    ]);
  }
}

class _RailDivider extends StatelessWidget {
  const _RailDivider();

  @override
  Widget build(BuildContext context) {
    return Container(width: 42, height: 1, color: AppTheme.borderSubtle);
  }
}

class _CamTab extends StatelessWidget {
  const _CamTab({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppTheme.primary : AppTheme.textMuted;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 54,
        padding: const EdgeInsets.symmetric(vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primary.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected
                ? AppTheme.primary.withOpacity(0.4)
                : Colors.transparent,
          ),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(height: 3),
          Text(label,
              style: AppTheme.labelMicro.copyWith(color: color, fontSize: 8)),
        ]),
      ),
    );
  }
}

class _RailButton extends StatelessWidget {
  const _RailButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 54,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: color.withOpacity(0.35)),
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(height: 3),
          Text(label,
              style: AppTheme.labelMicro
                  .copyWith(color: color.withOpacity(0.8), fontSize: 8)),
        ]),
      ),
    );
  }
}

class _TempReadout extends StatelessWidget {
  const _TempReadout({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final double? value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 62,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: AppTheme.labelMicro
                  .copyWith(color: color.withOpacity(0.6), fontSize: 8)),
          Text(
            value != null ? '${value!.toStringAsFixed(1)}°' : '--',
            style: TextStyle(
              fontFamily: 'Courier',
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _AlertBadgeButton extends StatelessWidget {
  const _AlertBadgeButton({required this.service});

  final ThermalSessionService service;

  @override
  Widget build(BuildContext context) {
    final unread = service.unreadCount;
    return GestureDetector(
      onTap: () => AlertLogSheet.show(context, service),
      child: SizedBox(
        width: 54,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Stack(clipBehavior: Clip.none, children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppTheme.borderSubtle),
              ),
              child: const Icon(Icons.list_alt_rounded,
                  color: AppTheme.textSecondary, size: 16),
            ),
            if (unread > 0)
              Positioned(
                top: -4,
                right: -4,
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                      color: Color(0xFFFF6B35), shape: BoxShape.circle),
                  constraints:
                      const BoxConstraints(minWidth: 15, minHeight: 15),
                  child: Text(
                    unread > 9 ? '9+' : '$unread',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 8,
                        fontWeight: FontWeight.w700,
                        height: 1),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ]),
          const SizedBox(height: 3),
          Text('ALERTS',
              style: AppTheme.labelMicro
                  .copyWith(color: AppTheme.textMuted, fontSize: 8)),
        ]),
      ),
    );
  }
}

class _ConnectionIndicator extends StatelessWidget {
  const _ConnectionIndicator({required this.connected});

  final bool connected;

  @override
  Widget build(BuildContext context) {
    final color = connected ? AppTheme.primary : AppTheme.errorRed;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Container(
        width: 7,
        height: 7,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          boxShadow: connected
              ? [BoxShadow(color: color.withOpacity(0.6), blurRadius: 5)]
              : null,
        ),
      ),
      const SizedBox(height: 3),
      Text(connected ? 'LIVE' : 'OFF',
          style: AppTheme.labelMicro.copyWith(color: color, fontSize: 8)),
    ]);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Settings sheet
// ─────────────────────────────────────────────────────────────────────────────

class _SettingsSheet extends StatefulWidget {
  const _SettingsSheet({required this.config, required this.onSave});

  final CameraConfig config;
  final ValueChanged<CameraConfig> onSave;

  static Future<void> show(
    BuildContext context, {
    required CameraConfig config,
    required ValueChanged<CameraConfig> onSave,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _SettingsSheet(config: config, onSave: onSave),
    );
  }

  @override
  State<_SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends State<_SettingsSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _ipController;
  late int _quality;

  @override
  void initState() {
    super.initState();
    _ipController = TextEditingController(text: widget.config.ip);
    _quality = widget.config.quality;
  }

  @override
  void dispose() {
    _ipController.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState?.validate() ?? false) {
      widget.onSave(CameraConfig(
        ip: _ipController.text.trim(),
        quality: _quality,
      ));
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Saved',
            style: AppTheme.labelSmall
                .copyWith(color: AppTheme.backgroundDark)),
        backgroundColor: AppTheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        duration: const Duration(seconds: 2),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    // Use a fraction of screen height so it doesn't overflow in landscape
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      constraints: BoxConstraints(maxHeight: screenHeight * 0.85),
      padding: EdgeInsets.fromLTRB(
          24, 0, 24, 16 + MediaQuery.viewInsetsOf(context).bottom),
      decoration: const BoxDecoration(
        color: AppTheme.surfaceDark,
        border: Border(top: BorderSide(color: AppTheme.borderSubtle)),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 10),
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.borderMedium,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Row(children: [
              const Icon(Icons.tune_rounded, color: AppTheme.primary, size: 18),
              const SizedBox(width: 8),
              Text('Settings', style: AppTheme.sectionTitle),
            ]),
            const SizedBox(height: 20),

            // IP field
            Text('RASPBERRY PI IP',
                style: AppTheme.labelMicro
                    .copyWith(color: AppTheme.textMuted, letterSpacing: 1.6)),
            const SizedBox(height: 8),
            Form(
              key: _formKey,
              child: TextFormField(
                controller: _ipController,
                validator: IpValidator.validate,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                style: AppTheme.labelSmall.copyWith(
                  color: AppTheme.textPrimary,
                  fontSize: 15,
                  letterSpacing: 0.8,
                ),
                decoration: const InputDecoration(
                  hintText: '192.168.1.198',
                  suffixIcon: Icon(Icons.dns_outlined,
                      color: AppTheme.textMuted, size: 18),
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Quality slider
            Text('STREAM QUALITY  ($_quality%)',
                style: AppTheme.labelMicro
                    .copyWith(color: AppTheme.textMuted, letterSpacing: 1.6)),
            Row(children: [
              Text('Fast',
                  style: AppTheme.labelMicro
                      .copyWith(color: AppTheme.textMuted)),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: AppTheme.primary,
                    inactiveTrackColor: AppTheme.borderSubtle,
                    thumbColor: AppTheme.primary,
                    overlayColor: AppTheme.primary.withOpacity(0.15),
                    trackHeight: 2,
                  ),
                  child: Slider(
                    value: _quality.toDouble(),
                    min: 10,
                    max: 100,
                    divisions: 9,
                    onChanged: (v) =>
                        setState(() => _quality = v.round()),
                  ),
                ),
              ),
              Text('Best',
                  style: AppTheme.labelMicro
                      .copyWith(color: AppTheme.textMuted)),
            ]),
            const SizedBox(height: 18),

            ElevatedButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save_rounded, size: 16),
              label: const Text('Save'),
            ),
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }
}