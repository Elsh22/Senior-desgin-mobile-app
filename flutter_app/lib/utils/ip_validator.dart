// lib/utils/ip_validator.dart

/// Validates IPv4 addresses in the form A.B.C.D where each octet
/// is an integer between 0 and 255.
abstract final class IpValidator {
  static final RegExp _ipRegex = RegExp(
    r'^((25[0-5]|2[0-4]\d|[01]?\d\d?)\.){3}(25[0-5]|2[0-4]\d|[01]?\d\d?)$',
  );

  /// Returns `null` when [value] is a valid IPv4 address,
  /// or an error string suitable for [TextFormField.validator].
  static String? validate(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'IP address is required';
    }
    if (!_ipRegex.hasMatch(value.trim())) {
      return 'Enter a valid IPv4 address (e.g. 192.168.1.100)';
    }
    return null;
  }
}
