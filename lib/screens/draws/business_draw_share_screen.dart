import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/l10n/draw_localizations_ext.dart';
import 'package:tapni_app/models/draw_models.dart';
import 'package:tapni_app/repository/draw_repo.dart';
import 'package:tapni_app/screens/draws/draw_poster_sheet.dart';
import 'package:tapni_app/utils/draw_deep_link.dart';
import 'package:tapni_app/widgets/app_toast.dart';
import 'package:tapni_app/widgets/draw_ui_kit.dart';

/// PDF: Share draw — black QR card + Share link / Download poster.
class BusinessDrawShareScreen extends StatefulWidget {
  const BusinessDrawShareScreen({super.key, required this.draw});

  final BusinessDraw draw;

  @override
  State<BusinessDrawShareScreen> createState() => _BusinessDrawShareScreenState();
}

class _BusinessDrawShareScreenState extends State<BusinessDrawShareScreen> {
  late BusinessDraw _draw;
  bool _refreshing = false;

  @override
  void initState() {
    super.initState();
    _draw = widget.draw;
    _ensureSignedQr();
  }

  bool get _needsSignedQr =>
      _draw.status == 'active' && !_draw.qrPayload.contains('?qr=');

  Future<void> _ensureSignedQr() async {
    if (_draw.status != 'active') return;
    if (!_needsSignedQr && _draw.qrPayload.isNotEmpty) return;
    setState(() => _refreshing = true);
    final updated = await DrawRepo().refreshDrawQr(_draw.id);
    if (!mounted) return;
    if (updated != null) {
      setState(() => _draw = updated);
    }
    setState(() => _refreshing = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ends = _draw.endsAt != null
        ? drawRefShortDate(_draw.endsAt!.toLocal(), withTime: true)
        : l10n.drawsTba;
    final qr = _draw.qrPayload.isNotEmpty
        ? _draw.qrPayload
        : 'barqody://draw/${_draw.id}';
    final business =
        _draw.businessName?.trim().isNotEmpty == true
            ? _draw.businessName!
            : l10n.drawsBusinessFallback;

    return Scaffold(
      backgroundColor: DrawRef.page,
      appBar: DrawRefAppBar(
        title: l10n.drawsShareDraw,
        onBack: () => Navigator.pop(context),
      ),
      body: Padding(
        padding: DrawRef.listPadding,
        child: Column(
          children: [
            if (_refreshing)
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: LinearProgressIndicator(minHeight: 2),
              ),
            DrawShareBlackCard(
              title: l10n.drawsScanToJoin,
              subtitle: _draw.title,
              footer: '$business · ends $ends',
              qrData: qr,
            ),
            const Spacer(),
            DrawRefPrimaryButton(
              label: l10n.drawsShareLink,
              onPressed: () => Share.share(
                l10n.drawsJoinShareMessage(
                  _draw.title,
                  DrawDeepLink.webUrl(_draw.id),
                ),
              ),
            ),
            const SizedBox(height: 10),
            DrawRefOutlineButton(
              label: l10n.drawsDownloadPoster,
              onPressed: () => showDrawPosterSheet(
                context,
                drawId: _draw.id,
                title: _draw.title,
                businessName: business,
                endsAt: _draw.endsAt,
                qrData: qr,
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () {
                Clipboard.setData(
                  ClipboardData(text: DrawDeepLink.webUrl(_draw.id)),
                );
                showAppToast(
                  context,
                  l10n.drawsLinkCopied,
                  kind: AppToastKind.success,
                );
              },
              child: Text(l10n.drawsCopyLink),
            ),
          ],
        ),
      ),
    );
  }
}