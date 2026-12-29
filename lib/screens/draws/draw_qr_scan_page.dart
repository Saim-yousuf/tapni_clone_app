import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/utils/camera_helper.dart';

class DrawQrScanPage extends StatefulWidget {
  const DrawQrScanPage({super.key});

  @override
  State<DrawQrScanPage> createState() => _DrawQrScanPageState();
}

class _DrawQrScanPageState extends State<DrawQrScanPage> {
  bool _cameraGranted = false;
  bool _permissionChecked = false;

  @override
  void initState() {
    super.initState();
    _requestCamera();
  }

  Future<void> _requestCamera() async {
    if (kIsWeb) {
      if (!mounted) return;
      setState(() {
        _cameraGranted = true;
        _permissionChecked = true;
      });
      return;
    }
    final granted = await CameraHelper.ensurePermission(openSettings: false);
    if (!mounted) return;
    setState(() {
      _cameraGranted = granted;
      _permissionChecked = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.drawsScanShopQr)),
      body: _cameraGranted
          ? MobileScanner(
              onDetect: (capture) {
                final code = capture.barcodes.firstOrNull?.rawValue;
                if (code != null && code.isNotEmpty) {
                  Navigator.pop(context, code);
                }
              },
            )
          : !_permissionChecked
              ? const Center(child: CircularProgressIndicator())
              : Center(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                      const Icon(Icons.videocam_off_rounded, size: 48),
                      const SizedBox(height: 16),
                      Text(
                        context.l10n.cameraPermissionIsRequiredToScan,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: _requestCamera,
                        child: Text(context.l10n.allowCamera),
                      ),
                      const SizedBox(height: 8),
                        TextButton(
                          onPressed: openAppSettings,
                          child: Text(context.l10n.openSettings),
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }
}