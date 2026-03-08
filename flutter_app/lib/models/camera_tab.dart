// lib/models/camera_tab.dart

/// Represents the two available camera feeds in the ground station.
enum CameraTab {
  rgb(
    label: 'RGB',
    feedLabel: 'RGB Camera',
    icon: 'videocam',
  ),
  thermal(
    label: 'Thermal',
    feedLabel: 'Thermal Camera',
    icon: 'thermostat',
  );

  const CameraTab({
    required this.label,
    required this.feedLabel,
    required this.icon,
  });

  /// Short nav-bar label.
  final String label;

  /// Full label shown in the header.
  final String feedLabel;

  /// Material icon name (reference only; actual icons are hardcoded in
  /// widgets to leverage the typed [Icons] API).
  final String icon;
}
