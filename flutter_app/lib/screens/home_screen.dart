// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import '../models/camera_config.dart';
import '../models/camera_tab.dart';
import '../screens/rgb_camera_screen.dart';
import '../screens/thermal_camera_screen.dart';
import '../widgets/camera_app_bar.dart';
import '../widgets/ground_station_nav_bar.dart';
import '../widgets/settings_bottom_sheet.dart';

/// Root scaffold. Owns active tab state and camera configuration.
/// Adapts layout for portrait (bottom nav) and landscape (side nav).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  CameraTab _activeTab = CameraTab.rgb;

  // Default IP matches the ROS web_video_server on the drone's Raspberry Pi
  CameraConfig _config = const CameraConfig(
    ip: '192.168.1.198',
    quality: 50,
  );

  void _onTabSelected(CameraTab tab) {
    if (tab == _activeTab) return;
    setState(() => _activeTab = tab);
  }

  void _openSettings() {
    SettingsBottomSheet.show(
      context,
      config: _config,
      onSave: (updated) => setState(() => _config = updated),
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
      // ── Landscape: feed fills the screen, side rail on the right ──────────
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

    // ── Portrait: original bottom-nav layout ─────────────────────────────────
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