// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import '../models/camera_config.dart';
import '../models/camera_tab.dart';
import '../screens/rgb_camera_screen.dart';
import '../screens/thermal_camera_screen.dart';
import '../services/thermal_session_service.dart';
import '../widgets/ground_station_rail.dart';

/// Root scaffold — landscape only, no top/bottom bars.
/// Feed fills the left, rail sits on the right.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  CameraTab _activeTab = CameraTab.rgb;
  CameraConfig _config = const CameraConfig(ip: '192.168.1.198', quality: 50);
  late ThermalSessionService _sessionService;

  @override
  void initState() {
    super.initState();
    _sessionService = ThermalSessionService(ip: _config.ip);
  }

  @override
  void dispose() {
    _sessionService.dispose();
    super.dispose();
  }

  void _onTabSelected(CameraTab tab) {
    if (tab == _activeTab) return;
    setState(() => _activeTab = tab);
  }

  void _onConfigSave(CameraConfig updated) {
    setState(() {
      if (updated.ip != _config.ip) {
        _sessionService.dispose();
        _sessionService = ThermalSessionService(ip: updated.ip);
      }
      _config = updated;
    });
  }

  Widget _buildFeed() {
    return switch (_activeTab) {
      CameraTab.rgb => RgbCameraScreen(
          key: const ValueKey('rgb'),
          config: _config,
        ),
      CameraTab.thermal => ThermalCameraScreen(
          key: const ValueKey('thermal'),
          config: _config,
          sessionService: _sessionService,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Row(
        children: [
          // Feed takes all remaining space
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: _buildFeed(),
            ),
          ),
          // Side rail — fixed width
          GroundStationRail(
            selectedTab: _activeTab,
            onTabSelected: _onTabSelected,
            sessionService: _sessionService,
            config: _config,
            onConfigSave: _onConfigSave,
          ),
        ],
      ),
    );
  }
}