import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';

class DrawQrScanPage extends StatelessWidget {
  const DrawQrScanPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.drawsScanShopQr)),
      body: MobileScanner(
        onDetect: (capture) {
          final code = capture.barcodes.firstOrNull?.rawValue;
          if (code != null && code.isNotEmpty) {
            Navigator.pop(context, code);
          }
        },
      ),
    );
  }
}