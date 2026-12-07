# Drone Ground Station (Flutter)

A landscape Flutter app for watching a power-line inspection drone's RGB and thermal camera feeds and controlling its thermal inspection sessions from a phone or tablet.

<!-- TODO photo: app screenshot (RGB view) -->
<!-- TODO photo: app screenshot (thermal view with alert banner) -->
<!-- TODO photo: drone in flight -->
<!-- TODO photo: poster -->

## Project overview

This repository is part of a VCU Electrical and Computer Engineering senior design capstone (2025-2026).

**Problem.** Power-line faults such as overheating connectors and failing insulators often show up as hot spots before they fail. Inspecting lines by hand or from a helicopter is slow, costly, and risky.

**Approach.** A multirotor UAV carries a thermal camera (HTI HT-301) and a USB RGB camera on a Raspberry Pi companion computer, with a Pixhawk flight controller. The Pi runs a ROS 2 camera stack ([BrianH653/ECE408Capstone](https://github.com/BrianH653/ECE408Capstone)) that publishes both feeds through `web_video_server` and exposes topics over `rosbridge`. This app is the handheld ground station: it shows the feeds and lets the operator start, stop, and flag thermal inspection sessions. A browser-based ground station lives in [Elsh22/Senior-desgin](https://github.com/Elsh22/Senior-desgin).

**Team.** Hussein Elshowaya, Kevin Nguyen, Tyler Hughes, Brian Holland
**Advisor.** Dr. Robert Klenke
**Poster.** Presented March 2026.

## What this repo contains

A single Flutter project in `flutter_app/` (app title "Drone Ground Station"), locked to landscape and full-screen immersive mode.

**Camera feeds.** Two tabs on the side rail, **RGB** and **IR**, each showing a live MJPEG stream (via `flutter_mjpeg`) from the drone's ROS 2 `web_video_server` on port 8080:

| Feed | ROS topic | URL |
| --- | --- | --- |
| RGB | `/webcam/image_raw` | `http://<drone-ip>:8080/stream?topic=/webcam/image_raw&quality=<q>` |
| Thermal | `/usbcam/image_raw` | `http://<drone-ip>:8080/stream?topic=/usbcam/image_raw&quality=<q>` |

The feeds show a reticle overlay, a connecting placeholder, and an error state with the URL that failed.

**Thermal session control.** `ThermalSessionService` connects to `rosbridge` at `ws://<drone-ip>:9090` (reconnecting every 5 s if the link drops) and:

- Subscribes to `/usbcam/session/status` (`std_msgs/String` with a JSON payload): session state, duration, alert and clip counts, threshold, and latest max / center / min temperatures, shown on the side rail.
- Subscribes to `/usbcam/thermal_alert` (`std_msgs/String` with a JSON payload): each alert slides in as a banner over the thermal feed and is added to an alert log sheet with an unread badge.
- Calls the services `/usbcam/session/start`, `/usbcam/session/stop`, and `/usbcam/session/flag_clip` from the **START / STOP** and **FLAG** buttons.

These session topics and services must be provided by the onboard ROS 2 nodes. The camera topics and `rosbridge` come from `camera_launch.py` in ECE408Capstone; the session node itself is not in that repository's `src/` at the time of writing.

**Settings.** The **SET** button opens a sheet to change the drone's IP address (validated as IPv4) and the MJPEG stream quality. The default IP is `192.168.1.198` and the default quality is 50. Settings are held in memory only and reset when the app restarts.

## How to run

Requirements: Flutter with a Dart SDK that satisfies `sdk: ^3.11.1` (see `flutter_app/pubspec.yaml`), and a device or emulator on the same network as the drone.

1. Start the onboard ROS 2 stack on the Pi (from [BrianH653/ECE408Capstone](https://github.com/BrianH653/ECE408Capstone)):
   ```bash
   ros2 launch ht301_thermal_ros camera_launch.py
   ```
2. Run the app:
   ```bash
   cd flutter_app
   flutter pub get
   flutter run
   ```
3. Tap **SET**, enter the Pi's IP address, and save.

To regenerate the launcher icons from `assets/icon/icon.png`:

```bash
dart run flutter_launcher_icons
```

### Platform notes

The streams use plain `http://` and `ws://`. As the project is checked in:

- **Android:** the `INTERNET` permission is only in the debug manifest, so use debug builds (`flutter run`). A release build needs `INTERNET` and cleartext traffic allowed in `android/app/src/main/AndroidManifest.xml`.
- **iOS:** `Info.plist` has no App Transport Security exception, so iOS will block the `http://` streams until one is added.
- **macOS:** the entitlements include `network.server` but not `network.client`, which outgoing connections need.

`test/widget_test.dart` is empty, so there are no tests yet.

## Layout

```
Senior-desgin-mobile-app/
└── flutter_app/
    ├── pubspec.yaml
    ├── assets/icon/icon.png                 # launcher icon source
    ├── lib/
    │   ├── main.dart                        # app entry, landscape + immersive mode
    │   ├── models/
    │   │   ├── camera_config.dart           # IP, quality, web_video_server URLs and topics
    │   │   ├── camera_tab.dart              # RGB / Thermal tabs
    │   │   └── thermal_session_state.dart   # session status and alert models (JSON parsing)
    │   ├── screens/
    │   │   ├── home_screen.dart             # feed on the left, side rail on the right
    │   │   ├── rgb_camera_screen.dart       # RGB MJPEG feed
    │   │   └── thermal_camera_screen.dart   # thermal MJPEG feed, legend, alert banner
    │   ├── services/
    │   │   └── thermal_session_service.dart # rosbridge WebSocket client
    │   ├── theme/app_theme.dart             # dark theme and text styles
    │   ├── utils/ip_validator.dart          # IPv4 validation
    │   └── widgets/
    │       ├── alert_log_sheet.dart         # alert history sheet
    │       ├── camera_reticle.dart          # crosshair overlay
    │       ├── ground_station_rail.dart     # tabs, session controls, temps, settings
    │       └── thermal_alert_banner.dart    # animated alert banner
    ├── android/  ios/  linux/  macos/  web/  windows/   # Flutter platform folders
    └── test/widget_test.dart                # empty
```

## Related repositories

- [Elsh22/Senior-desgin](https://github.com/Elsh22/Senior-desgin): browser ground station (HTML) and Raspberry Pi camera and Pixhawk scripts.
- [BrianH653/ECE408Capstone](https://github.com/BrianH653/ECE408Capstone): ROS 2 workspace for the onboard cameras (`ht301_thermal_ros`, `web_video_server`, `rosbridge`).

## License

MIT. See [LICENSE](LICENSE).
