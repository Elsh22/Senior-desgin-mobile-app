// lib/widgets/ground_station_nav_bar.dart

import 'package:flutter/material.dart';
import '../models/camera_tab.dart';
import '../theme/app_theme.dart';

/// Custom bottom navigation bar that mirrors the tactical UI design.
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
                ))
            .toList(),
      ),
    );
  }
}

class _NavBarItem extends StatelessWidget {
  const _NavBarItem({
    required this.tab,
    required this.isSelected,
    required this.onTap,
  });

  final CameraTab tab;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? AppTheme.primary : AppTheme.textMuted;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Active tab indicator bar
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 3,
              width: isSelected ? 40 : 0,
              margin: const EdgeInsets.only(bottom: 6),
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
            ),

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
        ),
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
