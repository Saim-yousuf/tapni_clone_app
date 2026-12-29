import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:tapni_app/utils/camera_helper.dart';
import 'package:tapni_app/repository/auth_repo.dart';
import 'package:tapni_app/services/account_storage.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';
import 'package:tapni_app/widgets/alert.dart';
import 'package:tapni_app/widgets/barqody_chrome.dart';

import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/widgets/sheet_scaffold.dart';
class LinkDeviceScanScreen extends StatefulWidget {
  const LinkDeviceScanScreen({super.key});

  @override
  State<LinkDeviceScanScreen> createState() => _LinkDeviceScanScreenState();
}

class _LinkDeviceScanScreenState extends State<LinkDeviceScanScreen> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    facing: CameraFacing.back,
  );
  final AuthRepo _repo = AuthRepo();
  bool _handling = false;
  bool _cameraGranted = false;
  bool _permissionChecked = false;
  final _manualController = TextEditingController();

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
  void dispose() {
    _controller.dispose();
    _manualController.dispose();
    super.dispose();
  }

  String? _extractCode(String raw) {
    final value = raw.trim();
    if (value.isEmpty) return null;

    final uri = Uri.tryParse(value);
    if (uri != null) {
      final code = uri.queryParameters['code'];
      if (code != null && code.isNotEmpty) {
        return code.toUpperCase();
      }
    }

    final match = RegExp(r'code=([A-Fa-f0-9]+)').firstMatch(value);
    if (match != null) return match.group(1)!.toUpperCase();

    if (RegExp(r'^[A-Fa-f0-9]{6,12}$').hasMatch(value)) {
      return value.toUpperCase();
    }
    return null;
  }

  Future<void> _handleRaw(String raw) async {
    if (_handling) return;
    final code = _extractCode(raw);
    if (code == null) {
      if (mounted) {
        ShowAlert.error(
          message: context.l10n.invalidQRCodeUseABarqodyLinkQR,
          context: context,
        );
      }
      return;
    }

    setState(() => _handling = true);
    await _controller.stop();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(WaUi.radiusLg),
        ),
        title: Text(context.l10n.linkThisDevice, style: WaUi.title),
        content: Text(
          context.l10n.allowThisDeviceToAccessYourBarqodyAccountYouCanRemoveItAnytimeFromLinkedDevices,
          style: WaUi.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.l10n.cancel, style: WaUi.bodyMedium),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              context.l10n.link,
              style: WaUi.bodyMedium.copyWith(color: WaUi.accent),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) {
      setState(() => _handling = false);
      await _controller.start();
      return;
    }

    final res = await _repo.approveDevicePairing(
      code: code,
      deviceName: 'Linked ${AccountStorage.devicePlatformLabel()}',
      platform: AccountStorage.devicePlatformLabel(),
      deviceKey: await AccountStorage.deviceKey(),
    );

    if (!mounted) return;

    if (res.success) {
      ShowAlert.success(message: context.l10n.deviceLinked, context: context);
      Navigator.of(context).pop(true);
    } else {
      ShowAlert.error(
        message: res.message ?? context.l10n.couldNotLinkDevice,
        context: context,
      );
      setState(() => _handling = false);
      await _controller.start();
    }
  }

  void _showManualEntry() {
    showAppModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: WaUi.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SheetHeader(
                title: ctx.l10n.enterCodeInstead,
                onBack: () => Navigator.pop(ctx),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      ctx.l10n.typeThe8CharacterCodeShownUnderTheQR,
                      style: WaUi.caption,
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _manualController,
                      textCapitalization: TextCapitalization.characters,
                      decoration: WaUi.fieldDecoration(
                        hintText: ctx.l10n.aabbccdd,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: WaUi.buttonDark,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(WaUi.radiusMd),
                        ),
                      ),
                      onPressed: () {
                        final code = _manualController.text.trim();
                        Navigator.pop(ctx);
                        _handleRaw(code);
                      },
                      child: Text(
                        context.l10n.continueLabel,
                        style: WaUi.bodyMedium.copyWith(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(context.l10n.linkADevice),
        leading: Center(
          child: CircleBackButton(
            color: const Color(0xFF2A2A2A),
            iconColor: Colors.white,
            onTap: () => Navigator.of(context).maybePop(),
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.keyboard_alt_outlined),
            onPressed: _showManualEntry,
            tooltip: context.l10n.enterCode),
        ],
      ),
      body: Stack(
        children: [
          if (_cameraGranted)
            MobileScanner(
              controller: _controller,
              onDetect: (capture) {
                if (capture.barcodes.isEmpty) return;
                final raw = capture.barcodes.first.rawValue;
                if (raw != null) _handleRaw(raw);
              },
            )
          else if (_permissionChecked)
            Container(
              color: Colors.black,
              alignment: Alignment.center,
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.videocam_off_rounded,
                    color: Colors.white54,
                    size: 48,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    context.l10n.cameraPermissionIsRequiredToScan,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _requestCamera,
                    child: Text(context.l10n.allowCamera),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: openAppSettings,
                    child: Text(
                      context.l10n.openSettings,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            )
          else
            const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
          if (_cameraGranted)
          Align(
            alignment: Alignment.center,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                border: Border.all(color: WaUi.accent, width: 2.5),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: 48,
            child: Text(
              context.l10n.pointYourCameraAtTheQRCodeOnTheOtherDevice,
              textAlign: TextAlign.center,
              style: WaUi.body.copyWith(color: Colors.white),
            ),
          ),
          if (_handling)
            Container(
              color: Colors.black54,
              child: Center(
                child: CircularProgressIndicator(color: WaUi.accent),
              ),
            ),
        ],
      ),
    );
  }
}
