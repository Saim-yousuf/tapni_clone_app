import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:tapni_app/l10n/app_localizations.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/l10n/draw_localizations_ext.dart';
import 'package:tapni_app/models/draw_models.dart';
import 'package:tapni_app/widgets/app_toast.dart';
import 'package:tapni_app/widgets/draw_ui_kit.dart';

String drawWinnerOrdinal(int n) {
  if (n == 1) return '1st';
  if (n == 2) return '2nd';
  if (n == 3) return '3rd';
  return '${n}th';
}

String drawWinnerFormatDate(DateTime dt) => drawRefShortDate(dt);

/// Shared winner / claim UI (sheet + full screen).
class DrawWinnerClaimBody extends StatelessWidget {
  const DrawWinnerClaimBody({
    super.key,
    required this.win,
    required this.drawTitle,
    required this.businessName,
    this.showFullScreenActions = true,
    this.onClaimedLocally,
  });

  final DrawWinner win;
  final String drawTitle;
  final String businessName;
  final bool showFullScreenActions;
  final VoidCallback? onClaimedLocally;

  bool get _expired =>
      win.claimStatus == 'expired' || win.claimStatus == 'replaced';

  bool get _claimed => win.claimStatus == 'claimed';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showFullScreenActions) ...[
          Center(
            child: Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                color: Color(0xFFFFF4D6),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.emoji_events_rounded,
                size: 42,
                color: Color(0xFFB7791F),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
        Text(
          l10n.drawsCongratulations,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.drawsYouWonPrize(drawWinnerOrdinal(win.rank)),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Text(
          drawTitle,
          textAlign: TextAlign.center,
          style: TextStyle(color: DrawRef.muted),
        ),
        const SizedBox(height: 24),
        if (_expired) ...[
          Text(
            l10n.drawsPrizePassedToBackup,
            textAlign: TextAlign.center,
            style: TextStyle(color: DrawRef.muted, fontWeight: FontWeight.w600),
          ),
        ] else if (_claimed) ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(DrawRef.radius),
            ),
            child: Row(
              children: [
                const Icon(Icons.check_circle_rounded, color: Colors.green),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.drawsPrizeClaimedSuccess,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
          if (win.claimCode.isNotEmpty) ...[
            const SizedBox(height: 16),
            _codeBox(l10n, win.claimCode),
          ],
        ] else ...[
          Text(
            l10n.drawsShowCodeAt(businessName),
            textAlign: TextAlign.center,
            style: TextStyle(color: DrawRef.muted),
          ),
          const SizedBox(height: 12),
          _codeBox(l10n, win.claimCode),
          if (win.claimDeadline != null) ...[
            const SizedBox(height: 8),
            Text(
              l10n.drawsClaimBefore(drawWinnerFormatDate(win.claimDeadline!)),
              textAlign: TextAlign.center,
              style: TextStyle(color: DrawRef.muted),
            ),
          ],
        ],
        if (showFullScreenActions && !_expired) ...[
          const SizedBox(height: 24),
          if (!_claimed)
            DrawRefPrimaryButton(
              label: l10n.drawsClaimPrize,
              onPressed: () => _claimAtBusiness(context, l10n),
            ),
          if (!_claimed) const SizedBox(height: 10),
          DrawRefOutlineButton(
            label: l10n.drawsShareMyWin,
            onPressed: () => Share.share(
              l10n.drawsShareWinMessage(drawTitle),
            ),
          ),
        ],
      ],
    );
  }

  Widget _codeBox(AppLocalizations l10n, String code) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: DrawRef.fieldBg,
        border: Border.all(color: DrawRef.fieldBorder),
        borderRadius: BorderRadius.circular(DrawRef.radius),
      ),
      child: Text(
        code,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w900,
          letterSpacing: 2,
        ),
      ),
    );
  }

  void _claimAtBusiness(BuildContext context, AppLocalizations l10n) {
    if (win.claimCode.isEmpty) return;
    Clipboard.setData(ClipboardData(text: win.claimCode));
    showAppToast(
      context,
      l10n.drawsShowCodeAt(businessName),
      kind: AppToastKind.success,
    );
    onClaimedLocally?.call();
  }
}