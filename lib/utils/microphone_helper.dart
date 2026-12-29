import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

class MicrophoneHelper {
  static Future<bool> ensurePermission({bool openSettings = true}) async {
    if (kIsWeb) return false;

    var status = await Permission.microphone.status;
    if (status.isGranted) return true;

    if (status.isDenied) {
      status = await Permission.microphone.request();
    }

    if (status.isGranted) return true;

    if (status.isPermanentlyDenied || status.isRestricted) {
      if (openSettings) await openAppSettings();
      return false;
    }

    return false;
  }
}