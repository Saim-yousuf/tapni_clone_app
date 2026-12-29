import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tapni_app/utils/camera_helper.dart';
import 'package:tapni_app/utils/photos_helper.dart';
import 'package:tapni_app/widgets/attendance_ui.dart';
import 'package:tapni_app/widgets/barqody_chrome.dart';
import 'package:tapni_app/widgets/sheet_scaffold.dart';

import 'package:tapni_app/l10n/app_localizations_fallback.dart';

class FaceCaptureSheet extends StatefulWidget {
  final String? title;

  FaceCaptureSheet({super.key, this.title});

  static Future<String?> show(BuildContext context, {String? title}) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      useSafeArea: true,
      builder: (_) => SheetMessengerScope(
        child: FaceCaptureSheet(title: title),
      ),
    );
  }

  @override
  State<FaceCaptureSheet> createState() => _FaceCaptureSheetState();
}

class _FaceCaptureSheetState extends State<FaceCaptureSheet> {
  final _picker = ImagePicker();
  Uint8List? _imageBytes;
  bool _isCapturing = false;

  Future<void> _capture() async {
    setState(() => _isCapturing = true);
    try {
      if (kIsWeb) {
        if (!await PhotosHelper.ensurePickFromGallery()) return;
      } else {
        if (!await CameraHelper.ensurePermission()) return;
      }
      final image = await _picker.pickImage(
        source: kIsWeb ? ImageSource.gallery : ImageSource.camera,
        preferredCameraDevice: CameraDevice.front,
        imageQuality: 70,
        maxWidth: 800,
      );
      if (image != null) {
        final bytes = await image.readAsBytes();
        if (!mounted) return;
        setState(() => _imageBytes = bytes);
      }
    } finally {
      if (mounted) setState(() => _isCapturing = false);
    }
  }

  String? _toBase64() {
    if (_imageBytes == null || _imageBytes!.isEmpty) return null;
    return base64Encode(_imageBytes!);
  }

  @override
  Widget build(BuildContext context) {
    return SheetScaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          border: Border.all(color: Colors.black, width: 3),
        ),
        child: Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetHeader(
            title: widget.title ?? context.l10n.captureFace,
            onBack: () => Navigator.pop(context),
          ),
          const SizedBox(height: 10),
          Text(
            context.l10n.takeAQuickSelfieForAttendanceVerification,
            textAlign: TextAlign.center,
            style: AttendanceUi.bodyMuted,
          ),
          SizedBox(height: 24),
          Container(
            width: 160,
            height: 160,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.black, width: 4),
              image: _imageBytes != null
                  ? DecorationImage(
                      image: MemoryImage(_imageBytes!),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: _imageBytes == null
                ? Icon(
                    Icons.face_retouching_natural,
                    size: 72,
                    color: Colors.black54,
                  )
                : null,
          ),
          SizedBox(height: 24),
          AttendanceUi.secondaryButton(
            label: _imageBytes == null
                ? (kIsWeb ? context.l10n.openCamera : context.l10n.openCamera)
                : context.l10n.retakePhoto,
            icon: Icons.camera_alt_outlined,
            loading: _isCapturing,
            onPressed: _capture,
          ),
          SizedBox(height: 12),
          AttendanceUi.primaryButton(
            label: context.l10n.useThisPhoto,
            icon: Icons.check_rounded,
            onPressed: _imageBytes == null
                ? null
                : () {
                    final base64 = _toBase64();
                    if (context.mounted) Navigator.pop(context, base64);
                  },
          ),
          SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.pop(context, ''),
            child: Text(
              context.l10n.skipForNow,
              style: AttendanceUi.body.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
        ),
      ),
    );
  }
}
