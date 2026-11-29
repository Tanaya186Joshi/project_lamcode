import 'package:flutter/foundation.dart';

/// Central place for the backend address.
/// - Android emulator reaches your PC through 10.0.2.2
/// - Web / desktop / iOS simulator use localhost
/// For a real phone, replace this with your PC's LAN IP, e.g. http://192.168.1.5:5000
class ApiConfig {
  static String get baseUrl {
    if (kIsWeb) return 'http://localhost:5000';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5000';
    }
    return 'http://127.0.0.1:5000';
  }
}
