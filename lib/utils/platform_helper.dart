import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io' show Platform;

String getDeviceType() {
  if (kIsWeb) {
    return 'Web';
  } else if (Platform.isAndroid) {
    return 'Android';
  } else if (Platform.isIOS) {
    return 'iOS';
  } else {
    return 'Desktop';
  }
}