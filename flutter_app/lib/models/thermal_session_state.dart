// lib/models/thermal_session_state.dart

/// Parsed from /usbcam/session/status heartbeat (1 Hz).
class ThermalSessionData {
  final bool active;
  final String? sessionId;
  final double durationS;
  final int alertCount;
  final int clipCount;
  final double thresholdC;
  final bool clipping;
  final double? latestMaxC;
  final double? latestMinC;
  final double? latestCenterC;

  const ThermalSessionData({
    required this.active,
    this.sessionId,
    required this.durationS,
    required this.alertCount,
    required this.clipCount,
    required this.thresholdC,
    required this.clipping,
    this.latestMaxC,
    this.latestMinC,
    this.latestCenterC,
  });

  factory ThermalSessionData.idle() => const ThermalSessionData(
        active: false,
        durationS: 0,
        alertCount: 0,
        clipCount: 0,
        thresholdC: 60.0,
        clipping: false,
      );

  factory ThermalSessionData.fromJson(Map<String, dynamic> j) =>
      ThermalSessionData(
        active:         (j['active']     as bool?   ) ?? false,
        sessionId:       j['session_id'] as String?,
        durationS:      (j['duration_s'] as num?    )?.toDouble() ?? 0,
        alertCount:     (j['alert_count'] as num?   )?.toInt()    ?? 0,
        clipCount:      (j['clip_count'] as num?    )?.toInt()    ?? 0,
        thresholdC:     (j['threshold_c'] as num?   )?.toDouble() ?? 60.0,
        clipping:       (j['clipping']  as bool?    ) ?? false,
        latestMaxC:     (j['latest_max_c']    as num?)?.toDouble(),
        latestMinC:     (j['latest_min_c']    as num?)?.toDouble(),
        latestCenterC:  (j['latest_center_c'] as num?)?.toDouble(),
      );

  /// Human-readable mm:ss duration string.
  String get durationLabel {
    final total = durationS.round();
    final m = total ~/ 60;
    final s = total % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
}

/// Parsed from /usbcam/thermal_alert (fires on every flag event).
class ThermalAlert {
  final bool auto;
  final DateTime timestamp;
  final double maxC;
  final double? minC;
  final double? centerC;
  final double thresholdC;
  final String clipId;
  final String? sessionId;
  final int alertIndex;

  const ThermalAlert({
    required this.auto,
    required this.timestamp,
    required this.maxC,
    this.minC,
    this.centerC,
    required this.thresholdC,
    required this.clipId,
    this.sessionId,
    required this.alertIndex,
  });

  factory ThermalAlert.fromJson(Map<String, dynamic> j) => ThermalAlert(
        auto:       (j['auto']        as bool?)  ?? true,
        timestamp:  DateTime.fromMillisecondsSinceEpoch(
          (((j['timestamp_s'] as num?)?.toDouble() ?? 0) * 1000).round(),
        ),
        maxC:       (j['max_c']       as num?)?.toDouble() ?? 0,
        minC:       (j['min_c']       as num?)?.toDouble(),
        centerC:    (j['center_c']    as num?)?.toDouble(),
        thresholdC: (j['threshold_c'] as num?)?.toDouble() ?? 60.0,
        clipId:      j['clip_id']     as String? ?? '',
        sessionId:   j['session_id']  as String?,
        alertIndex: (j['alert_index'] as num?)?.toInt() ?? 0,
      );

  String get timeLabel {
    final h = timestamp.hour.toString().padLeft(2, '0');
    final m = timestamp.minute.toString().padLeft(2, '0');
    final s = timestamp.second.toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  String get typeLabel => auto ? 'AUTO' : 'MANUAL';
}