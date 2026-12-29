import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

class CameraHelper {
  static Future<bool> ensurePermission({bool openSettings = true}) async {
    if (kIsWeb) return true;

    var status = await Permission.camera.status;
    if (status.isGranted) return true;

    if (status.isDenied) {
      status = await Permission.camera.request();
    }

    if (status.isGranted) return true;

    if (status.isPermanentlyDenied || status.isRestricted) {
      if (openSettings) await openAppSettings();
      return false;
    }

    return false;
  }
}