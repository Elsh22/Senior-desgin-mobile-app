// lib/widgets/ground_station_nav_bar.dart

import 'package:flutter/material.dart';
import '../models/camera_tab.dart';
import '../theme/app_theme.dart';

/// Custom bottom navigation bar for portrait mode.
/// Uses a glowing green indicator bar above the active tab.
class GroundStationNavBar extends StatelessWidget {
  const GroundStationNavBar({
    super.key,
    required this.selectedTab,
    required this.onTabSelected,
  });

  final CameraTab selectedTab;
  final ValueChanged<CameraTab> onTabSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        8,
        16,
        8 + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: const BoxDecoration(
        color: AppTheme.backgroundDark,
        border: Border(top: BorderSide(color: AppTheme.borderSubtle)),
      ),
      child: Row(
        children: CameraTab.values
            .map((tab) => _NavBarItem(
                  tab: tab,
                  isSelected: tab == selectedTab,
                  onTap: () => onTabSelected(tab),
                  isLandscape: false,
                ))
            .toList(),
      ),
    );
  }
}

/// Vertical side rail for landscape mode — same tabs, rotated layout.
class GroundStationSideRail extends StatelessWidget {
  const GroundStationSideRail({
    super.key,
    required this.selectedTab,
    required this.onTabSelected,
  });

  final CameraTab selectedTab;
  final ValueChanged<CameraTab> onTabSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      padding: EdgeInsets.fromLTRB(
        0,
        8,
        0,
        8 + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: const BoxDecoration(
        color: AppTheme.backgroundDark,
        border: Border(left: BorderSide(color: AppTheme.borderSubtle)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: CameraTab.values
            .map((tab) => _NavBarItem(
                  tab: tab,
                  isSelected: tab == selectedTab,
                  onTap: () => onTabSelected(tab),
                  isLandscape: true,
                ))
            .toList(),
      ),
    );
  }
}

// ── Shared nav item ───────────────────────────────────────────────────────────

class _NavBarItem extends StatelessWidget {
  const _NavBarItem({
    required this.tab,
    required this.isSelected,
    required this.onTap,
    required this.isLandscape,
  });

  final CameraTab tab;
  final bool isSelected;
  final VoidCallback onTap;

  /// When true, renders a vertical rail item (indicator bar on the left).
  final bool isLandscape;

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? AppTheme.primary : AppTheme.textMuted;

    final indicator = AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: AppTheme.primary,
        borderRadius: BorderRadius.circular(2),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: AppTheme.primary.withOpacity(0.7),
                  blurRadius: 8,
                  spreadRadius: 1,
                )
              ]
            : null,
      ),
      // Portrait → horizontal bar above icon; Landscape → vertical bar left of icon
      width: isLandscape ? 3 : (isSelected ? 40 : 0),
      height: isLandscape ? (isSelected ? 40 : 0) : 3,
      margin: isLandscape
          ? const EdgeInsets.only(right: 6)
          : const EdgeInsets.only(bottom: 6),
    );

    final content = isLandscape
        ? Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              indicator,
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(_iconFor(tab), color: color, size: 24),
                  const SizedBox(height: 4),
                  Text(
                    tab.label.toUpperCase(),
                    style: AppTheme.labelMicro.copyWith(
                      color: color,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                      fontSize: 8,
                    ),
                  ),
                ],
              ),
            ],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              indicator,
              Icon(_iconFor(tab), color: color, size: 26),
              const SizedBox(height: 4),
              Text(
                tab.label.toUpperCase(),
                style: AppTheme.labelMicro.copyWith(
                  color: color,
                  fontWeight:
                      isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          );

    return isLandscape
        ? Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: GestureDetector(
              onTap: onTap,
              behavior: HitTestBehavior.opaque,
              child: SizedBox(width: 64, child: content),
            ),
          )
        : Expanded(
            child: GestureDetector(
              onTap: onTap,
              behavior: HitTestBehavior.opaque,
              child: content,
            ),
          );
  }

  IconData _iconFor(CameraTab tab) {
    return switch (tab) {
      CameraTab.rgb => Icons.videocam_rounded,
      CameraTab.thermal => Icons.thermostat_rounded,
    };
  }
}