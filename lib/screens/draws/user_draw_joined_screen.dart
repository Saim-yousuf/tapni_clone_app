import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/l10n/draw_localizations_ext.dart';
import 'package:tapni_app/repository/draw_repo.dart';
import 'package:tapni_app/screens/draws/my_draws_screen.dart';
import 'package:tapni_app/utils/app_page_transitions.dart';
import 'package:tapni_app/utils/draw_deep_link.dart';
import 'package:tapni_app/widgets/barqody_chrome.dart';
import 'package:tapni_app/widgets/draw_ui_kit.dart';

/// PDF: "You're in!" after successful join.
class UserDrawJoinedScreen extends StatefulWidget {
  const UserDrawJoinedScreen({
    super.key,
    required this.drawId,
    required this.title,
    this.initialEntryNumber,
    this.initialTicketCount,
    this.endsAt,
  });

  final String drawId;
  final String title;
  final int? initialEntryNumber;
  final int? initialTicketCount;
  final DateTime? endsAt;

  @override
  State<UserDrawJoinedScreen> createState() => _UserDrawJoinedScreenState();
}

class _UserDrawJoinedScreenState extends State<UserDrawJoinedScreen> {
  final _repo = DrawRepo();
  bool _loading = true;
  String? _error;
  int _entryNumber = 0;
  int _ticketCount = 1;
  DateTime? _endsAt;
  bool _drawEnded = false;

  @override
  void initState() {
    super.initState();
    _entryNumber = widget.initialEntryNumber ?? 0;
    _ticketCount = widget.initialTicketCount ?? 1;
    _endsAt = widget.endsAt;
    _refresh();
  }

  Future<void> _refresh() async {
    final showFullScreenLoader =
        _entryNumber <= 0 && widget.initialEntryNumber == null;
    setState(() {
      if (showFullScreenLoader) _loading = true;
      _error = null;
    });
    try {
      final res = await _repo.fetchPublicDraw(widget.drawId);
      if (!mounted) return;
      if (res.draw == null) {
        setState(() {
          _loading = false;
          _error = context.l10n.drawsNotFound;
        });
        return;
      }
      final part = res.participation;
      setState(() {
        _loading = false;
        _endsAt = res.draw!.endsAt ?? _endsAt;
        _drawEnded = res.draw!.status == 'ended' ||
            (_endsAt != null && _endsAt!.isBefore(DateTime.now()));
        if (part != null && part.entryNumber > 0) {
          _entryNumber = part.entryNumber;
          _ticketCount = part.ticketCount;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  String _resultDate(DateTime? dt) {
    if (dt == null) return context.l10n.drawsTba;
    return drawRefShortDate(dt);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final entryLabel =
        '#${_entryNumber > 0 ? _entryNumber.toString().padLeft(4, '0') : '----'}';

    return Scaffold(
      backgroundColor: DrawRef.page,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(DrawRef.padH, 8, DrawRef.padH, 8),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: CircleBackButton(
                  onTap: () => Navigator.maybePop(context),
                ),
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: DrawRef.padH),
                      child: Column(
                        children: [
                          if (_error != null)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: Text(
                                _error!,
                                textAlign: TextAlign.center,
                                style: TextStyle(color: DrawRef.muted),
                              ),
                            ),
                          Container(
                            width: 88,
                            height: 88,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.black,
                              border: Border.all(
                                color: Colors.black12,
                                width: 6,
                              ),
                            ),
                            child: const Icon(
                              Icons.check_rounded,
                              color: Colors.white,
                              size: 44,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            l10n.drawsYoureIn,
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.title,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              color: DrawRef.muted,
                            ),
                          ),
                          const SizedBox(height: 28),
                          CustomPaint(
                            painter: _DashedBorderPainter(
                              color: Colors.black26,
                              radius: 16,
                            ),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 24,
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    l10n.drawsYourEntryNumberLabel,
                                    style: TextStyle(
                                      color: DrawRef.muted,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    entryLabel,
                                    style: const TextStyle(
                                      fontSize: 40,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _drawEnded
                                        ? l10n.drawsHasEnded
                                        : l10n.drawsEntriesResultOn(
                                            _ticketCount,
                                            _resultDate(_endsAt),
                                          ),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: DrawRef.muted),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 28),
                          Text(
                            'Share this draw with your friends',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: DrawRef.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
            Padding(
              padding: DrawRef.footerPadding,
              child: Column(
                children: [
                  DrawRefPrimaryButton(
                    label: l10n.drawsInviteFriends,
                    onPressed: () => Share.share(
                      l10n.drawsJoinShareMessage(
                        widget.title,
                        DrawDeepLink.webUrl(widget.drawId),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  DrawRefOutlineButton(
                    label: l10n.drawsGoToMyDraws,
                    onPressed: () {
                      Navigator.of(context).pushAndRemoveUntil(
                        AppPageRoute(builder: (_) => const MyDrawsScreen()),
                        (r) => r.isFirst,
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  _DashedBorderPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final metric in path.computeMetrics()) {
      double dist = 0;
      while (dist < metric.length) {
        final len = 6.0;
        final extract = metric.extractPath(dist, dist + len);
        canvas.drawPath(extract, paint);
        dist += len + 5;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}