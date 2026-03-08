// lib/widgets/settings_bottom_sheet.dart

import 'package:flutter/material.dart';
import '../models/camera_config.dart';
import '../theme/app_theme.dart';
import '../utils/ip_validator.dart';

/// Bottom sheet for configuring the camera system IP and stream quality.
class SettingsBottomSheet extends StatefulWidget {
  const SettingsBottomSheet({
    super.key,
    required this.config,
    required this.onSave,
  });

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
      builder: (_) => SettingsBottomSheet(config: config, onSave: onSave),
    );
  }

  @override
  State<SettingsBottomSheet> createState() => _SettingsBottomSheetState();
}

class _SettingsBottomSheetState extends State<SettingsBottomSheet> {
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

  void _handleSave() {
    if (_formKey.currentState?.validate() ?? false) {
      widget.onSave(
        CameraConfig(ip: _ipController.text.trim(), quality: _quality),
      );
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Configuration saved',
            style: AppTheme.labelSmall.copyWith(color: AppTheme.backgroundDark),
          ),
          backgroundColor: AppTheme.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.viewInsetsOf(context).bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + bottomPadding),
      decoration: const BoxDecoration(
        color: AppTheme.surfaceDark,
        border: Border(top: BorderSide(color: AppTheme.borderSubtle)),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
          Row(
            children: [
              const Icon(Icons.sensors, color: AppTheme.primary, size: 22),
              const SizedBox(width: 10),
              Text('Camera Settings', style: AppTheme.sectionTitle),
            ],
          ),
          const SizedBox(height: 28),
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _fieldLabel('Camera System IP Address'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _ipController,
                  validator: IpValidator.validate,
                  keyboardType: TextInputType.number,
                  style: AppTheme.labelSmall.copyWith(
                    color: AppTheme.textPrimary,
                    fontSize: 15,
                    letterSpacing: 0.8,
                  ),
                  decoration: const InputDecoration(
                    hintText: '192.168.1.198',
                    suffixIcon: Icon(Icons.dns_outlined, color: AppTheme.textMuted, size: 18),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _fieldLabel('Stream Quality  ($_quality%)'),
          const SizedBox(height: 4),
          Row(
            children: [
              Text('Fast', style: AppTheme.labelMicro.copyWith(color: AppTheme.textMuted)),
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
                    onChanged: (v) => setState(() => _quality = v.round()),
                  ),
                ),
              ),
              Text('Best', style: AppTheme.labelMicro.copyWith(color: AppTheme.textMuted)),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Text(
              'Lower quality = lower latency in the field.',
              style: AppTheme.labelMicro.copyWith(
                color: AppTheme.textMuted,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          const SizedBox(height: 28),
          ElevatedButton.icon(
            onPressed: _handleSave,
            icon: const Icon(Icons.save_rounded, size: 18),
            label: const Text('Save Configuration'),
          ),
        ],
      ),
    );
  }

  Widget _fieldLabel(String text) => Text(
        text.toUpperCase(),
        style: AppTheme.labelMicro.copyWith(color: AppTheme.textMuted, letterSpacing: 1.6),
      );
}
