// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import '../models/camera_config.dart';
import '../models/camera_tab.dart';
import '../screens/rgb_camera_screen.dart';
import '../screens/thermal_camera_screen.dart';
import '../services/thermal_session_service.dart';
import '../widgets/camera_app_bar.dart';
import '../widgets/ground_station_nav_bar.dart';
import '../widgets/settings_bottom_sheet.dart';

/// Root scaffold. Owns [CameraConfig] and [ThermalSessionService] state.
///
/// [ThermalSessionService] is created here because it needs the IP address
/// from [CameraConfig]. When the operator changes the IP in settings the old
/// service is disposed and a new one is created for the new address.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  CameraTab    _activeTab = CameraTab.rgb;
  CameraConfig _config    = const CameraConfig(ip: '192.168.1.198', quality: 50);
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

  void _openSettings() {
    SettingsBottomSheet.show(
      context,
      config: _config,
      onSave: (updated) {
        setState(() {
          // If IP changed, rebuild the rosbridge connection
          if (updated.ip != _config.ip) {
            _sessionService.dispose();
            _sessionService = ThermalSessionService(ip: updated.ip);
          }
          _config = updated;
        });
      },
    );
  }

  Widget _buildFeed(CameraTab tab) {
    return switch (tab) {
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
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;

    final feed = AnimatedSwitcher(
      duration: const Duration(milliseconds: 280),
      switchInCurve: Curves.easeIn,
      switchOutCurve: Curves.easeOut,
      child: _buildFeed(_activeTab),
    );

    if (isLandscape) {
      return Scaffold(
        extendBodyBehindAppBar: true,
        appBar: CameraAppBar(
          cameraLabel: _activeTab.feedLabel,
          isConnected: true,
          onSettingsTap: _openSettings,
        ),
        body: Row(
          children: [
            Expanded(child: feed),
            GroundStationSideRail(
              selectedTab: _activeTab,
              onTabSelected: _onTabSelected,
            ),
          ],
        ),
      );
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: CameraAppBar(
        cameraLabel: _activeTab.feedLabel,
        isConnected: true,
        onSettingsTap: _openSettings,
      ),
      body: feed,
      bottomNavigationBar: GroundStationNavBar(
        selectedTab: _activeTab,
        onTabSelected: _onTabSelected,
      ),
    );
  }
}