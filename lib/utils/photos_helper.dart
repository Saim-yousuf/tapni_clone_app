import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:gal/gal.dart';
import 'package:permission_handler/permission_handler.dart';

class PhotosHelper {
  static Future<bool> ensureGallerySave({bool openSettings = true}) async {
    if (kIsWeb) return false;

    var hasAccess = await Gal.hasAccess(toAlbum: true);
    if (!hasAccess) {
      hasAccess = await Gal.requestAccess(toAlbum: true);
    }
    if (hasAccess) return true;

    final extra = await _requestLegacyStorage();
    if (extra) return true;

    if (openSettings) await openAppSettings();
    return false;
  }

  static Future<bool> ensurePickFromGallery({bool openSettings = true}) async {
    if (kIsWeb) return true;

    final perm = Platform.isIOS ? Permission.photos : Permission.photos;
    var status = await perm.status;
    if (status.isGranted || status.isLimited) return true;

    if (status.isDenied) {
      status = await perm.request();
    }

    if (status.isGranted || status.isLimited) return true;

    if (Platform.isAndroid) {
      final legacy = await Permission.storage.request();
      if (legacy.isGranted) return true;
    }

    if (status.isPermanentlyDenied || status.isRestricted) {
      if (openSettings) await openAppSettings();
      return false;
    }

    return false;
  }

  static Future<bool> _requestLegacyStorage() async {
    if (!Platform.isAndroid) return false;
    final status = await Permission.storage.status;
    if (status.isGranted) return true;
    if (status.isDenied) {
      final next = await Permission.storage.request();
      return next.isGranted;
    }
    return false;
  }
}