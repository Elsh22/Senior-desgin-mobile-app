// lib/services/thermal_session_service.dart

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../models/thermal_session_state.dart';

/// Manages the rosbridge WebSocket connection and exposes thermal session
/// state to the UI via [ChangeNotifier].
///
/// Lifecycle: create when [ip] is first known, [dispose] when IP changes or
/// app closes. [HomeScreen] owns this service.
///
/// Topics subscribed automatically on connect:
///   /usbcam/session/status   -> updates [session]
///   /usbcam/thermal_alert    -> appends to [alerts], emits on [alertStream]
///
/// Services callable by the UI:
///   startSession()   -> /usbcam/session/start
///   stopSession()    -> /usbcam/session/stop
///   flagClip()       -> /usbcam/session/flag_clip
class ThermalSessionService extends ChangeNotifier {
  static const int _port = 9090;
  static const Duration _reconnectDelay = Duration(seconds: 5);

  final String ip;

  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _sub;
  Timer? _reconnectTimer;
  bool _disposed = false;

  // ── Public state ────────────────────────────────────────────────────────────
  bool _connected = false;
  bool get connected => _connected;

  ThermalSessionData _session = ThermalSessionData.idle();
  ThermalSessionData get session => _session;

  final List<ThermalAlert> _alerts = [];
  List<ThermalAlert> get alerts => List.unmodifiable(_alerts);

  int _unreadCount = 0;
  int get unreadCount => _unreadCount;

  /// Broadcast stream — subscribe in widgets that need one-shot reactions
  /// (e.g. [ThermalAlertBanner] showing an animation on each new alert).
  final _alertStream = StreamController<ThermalAlert>.broadcast();
  Stream<ThermalAlert> get alertStream => _alertStream.stream;

  ThermalSessionService({required this.ip}) {
    _connect();
  }

  // ── Connection management ───────────────────────────────────────────────────

  void _connect() {
    if (_disposed) return;
    try {
      _channel = WebSocketChannel.connect(Uri.parse('ws://$ip:$_port'));
      _sub = _channel!.stream.listen(
        _onFrame,
        onError: (_) => _onDisconnected(),
        onDone:  ()  => _onDisconnected(),
        cancelOnError: false,
      );
      // Subscribe to the two topics we care about
      _send({'op': 'subscribe', 'topic': '/usbcam/session/status', 'type': 'std_msgs/String'});
      _send({'op': 'subscribe', 'topic': '/usbcam/thermal_alert',  'type': 'std_msgs/String'});
      _connected = true;
      _notify();
    } catch (_) {
      _scheduleReconnect();
    }
  }

  void _onDisconnected() {
    if (_disposed) return;
    _connected = false;
    _sub?.cancel();
    _channel = null;
    _notify();
    _scheduleReconnect();
  }

  void _scheduleReconnect() {
    if (_disposed) return;
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(_reconnectDelay, _connect);
  }

  // ── Message parsing ─────────────────────────────────────────────────────────

  void _onFrame(dynamic raw) {
    if (_disposed) return;
    try {
      final frame   = jsonDecode(raw as String) as Map<String, dynamic>;
      if (frame['op'] != 'publish') return;

      final topic   = frame['topic']        as String?;
      final dataStr = (frame['msg'] as Map?)?['data'] as String?;
      if (dataStr == null) return;

      final payload = jsonDecode(dataStr) as Map<String, dynamic>;

      if (topic == '/usbcam/session/status') {
        _session = ThermalSessionData.fromJson(payload);
        _notify();
      } else if (topic == '/usbcam/thermal_alert') {
        final alert = ThermalAlert.fromJson(payload);
        _alerts.insert(0, alert);
        _unreadCount++;
        if (!_alertStream.isClosed) _alertStream.add(alert);
        _notify();
      }
    } catch (_) {
      // Malformed frame — ignore
    }
  }

  // ── Service calls ───────────────────────────────────────────────────────────

  void startSession() => _callService('/usbcam/session/start');
  void stopSession()  => _callService('/usbcam/session/stop');
  void flagClip()     => _callService('/usbcam/session/flag_clip');

  void _callService(String service) {
    _send({
      'op':      'call_service',
      'service': service,
      'id':      'call_${DateTime.now().millisecondsSinceEpoch}',
      'args':    <String, dynamic>{},
    });
  }

  void _send(Map<String, dynamic> msg) {
    try {
      _channel?.sink.add(jsonEncode(msg));
    } catch (_) {}
  }

  // ── UI helpers ──────────────────────────────────────────────────────────────

  /// Call this when the alerts sheet is opened to clear the badge count.
  void markAlertsRead() {
    if (_unreadCount == 0) return;
    _unreadCount = 0;
    _notify();
  }

  // ── Lifecycle ───────────────────────────────────────────────────────────────

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _reconnectTimer?.cancel();
    _sub?.cancel();
    _channel?.sink.close();
    _alertStream.close();
    super.dispose();
  }
}