import 'package:flutter/material.dart';
import 'package:tapni_app/utils/microphone_helper.dart';
import 'package:tapni_app/widgets/permission_prompt_sheet.dart';

Future<bool> showMicrophonePermissionSheet(BuildContext context) {
  return showAppPermissionSheet(
    context,
    title: 'Microphone access',
    message:
        'Voice messages ke liye microphone chahiye. Allow karein ya Settings se on karein.',
    icon: Icons.mic_none_rounded,
    allowLabel: 'Allow microphone',
    requestAccess: () => MicrophoneHelper.ensurePermission(openSettings: false),
  );
}