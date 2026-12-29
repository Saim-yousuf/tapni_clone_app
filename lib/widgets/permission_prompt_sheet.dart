import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';

Future<bool> showAppPermissionSheet(
  BuildContext context, {
  required String title,
  required String message,
  required IconData icon,
  required String allowLabel,
  required Future<bool> Function() requestAccess,
}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      return Container(
        decoration: const BoxDecoration(
          color: WaUi.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: WaUi.fieldOutline,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              const SizedBox(height: 16),
              Icon(icon, size: 40),
              const SizedBox(height: 12),
              Text(
                title,
                style: WaUi.body.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 17,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: WaUi.body.copyWith(
                  color: WaUi.secondaryText,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () async {
                    final ok = await requestAccess();
                    if (!ctx.mounted) return;
                    Navigator.of(ctx).pop(ok);
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: WaUi.buttonDark,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(allowLabel),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () {
                  Navigator.of(ctx).pop(false);
                  openAppSettings();
                },
                child: Text(
                  ctx.l10n.openSettings,
                  style: WaUi.body.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
  return result == true;
}