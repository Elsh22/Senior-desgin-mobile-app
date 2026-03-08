// lib/models/camera_config.dart

/// Holds the ground station camera connection settings.
///
/// [streamUrl] builds the full ROS web_video_server MJPEG URL for a given
/// ROS topic, e.g.:
///   http://192.168.1.198:8080/stream?topic=/usbcam/image_raw&quality=50
class CameraConfig {
  const CameraConfig({
    required this.ip,
    this.quality = 50,
  });

  final String ip;

  /// MJPEG quality: 1 (fastest/smallest) → 100 (best/largest).
  /// Passed directly to ROS web_video_server's `quality` query param.
  final int quality;

  static const int defaultPort = 8080;

  /// ROS topic for the RGB (USB) camera.
  static const String rgbTopic = '/usbcam/image_raw';

  /// ROS topic for the thermal (webcam) camera.
  static const String thermalTopic = '/webcam/image_raw';

  /// Builds the MJPEG stream URL for [topic].
  String streamUrl(String topic) =>
      'http://$ip:$defaultPort/stream'
      '?topic=$topic'
      '&quality=$quality';

  String get rgbStreamUrl => streamUrl(rgbTopic);
  String get thermalStreamUrl => streamUrl(thermalTopic);

  CameraConfig copyWith({String? ip, int? quality}) => CameraConfig(
        ip: ip ?? this.ip,
        quality: quality ?? this.quality,
      );
}
